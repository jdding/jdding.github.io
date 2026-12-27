// Run against a locally served Jekyll build. See README for Playwright setup.
const assert = require('node:assert/strict');
const { chromium } = require('playwright-core');
const origin = new URL(process.argv[2] || 'http://127.0.0.1:4000').origin;
assert.ok(['localhost', '127.0.0.1', '[::1]'].includes(new URL(origin).hostname));

async function verify(browser) {
  const context = await browser.newContext({ baseURL: origin });
  // Don't send analytics events or overwrite the user's clipboard.
  const localOnly = route => new URL(route.request().url()).origin === origin
    ? route.continue() : route.abort();
  await context.route('**/*', localOnly);
  await context.addInitScript(() => {
    Object.defineProperty(navigator, 'clipboard', { value: {
      async writeText(text) {
        if (window.denyCopy) throw new Error('Clipboard permission denied');
        window.copied = text;
      }
    } });
  });
  const page = await context.newPage();
  const errors = [];
  page.on('pageerror', e => errors.push(e.message));
  page.setDefaultTimeout(5000);
  const find = selector => page.locator(selector);
  async function go(path) {
    const response = await page.goto(path);
    assert.equal(response.status(), 200, path);
    assert.ok(await page.evaluate(() => document.documentElement.scrollWidth <= innerWidth),
      'Horizontal overflow on ' + path + ' at ' + page.viewportSize().width);
  }
  const api = async path => (await context.request.get(path)).json();
  const { openSource } = await api('/api/research.json');
  const papers = await api('/api/publications.json');
  const visible = () => find('.record-item:not([hidden])').evaluateAll(rows =>
    rows.map(row => row.id.slice('publication-'.length)).sort());
  const query = find('input[name=query]');
  const line = find('select[name=line]');
  const topic = find('select[name=topic]');
  const code = find('input[name=code]');
  const cases = {
    DeltaGate: ['deltagate'],
    FocalSwap: ['focalswap'],
    HPGR: ['hpgr'],
    IGPO: ['igpo-ai-search'],
    ONHC: ['onhc'],
    'sole author': ['focalswap', 'onhc', 'onsetcheck'],
    LCD4TS: ['lcd4ts'],
    'GridBD-Rec': ['gridbd-rec'],
    OnsetCheck: ['onsetcheck'],
    'agent skills': ['skillcontrast', 'skillresolve-bench'],
    'agent skill': ['skillcontrast', 'skillresolve-bench'],
    'Semantic IDs': ['gridbd-rec', 'sidscope', 'sidinspector'],
    'semantic-id': ['gridbd-rec', 'sidscope', 'sidinspector'],
    'SID': ['gridbd-rec', 'sidscope', 'sidinspector'],
    'ranking bias': ['tois-popularity-bias'],
    'WSDM 2027 Main Track': ['focalswap', 'gridbd-rec'],
    'WSDM 2027 Short Paper': ['onhc', 'onsetcheck'],
    '10.1145/3856798': ['tois-popularity-bias'],
    'https://doi.org/10.1145/3862322.3877446': ['onsetcheck'],
    'NoSuchPaper987': []
  };
  for (const word of ['accepted', 'published', 'preprint', 'CCF-A', 'CCF-B', '丁建栋']) {
    cases[word] = papers.filter(p => word === '丁建栋' ? p.authors.includes('Jiandong Ding')
      : p.status === word || p.ccf_rank === word).map(p => p.id);
  }
  const ranked = predicate => papers.filter(predicate).map(p => p.id).sort();
  Object.assign(cases, {
    CCF: ranked(p => p.ccf_rank),
    'ccf a': cases['CCF-A'],
    'CCF B': cases['CCF-B'],
    'CCF-C': ranked(p => p.ccf_rank === 'CCF-C'),
    CAS: ranked(p => p.cas_tier),
    'cas-q1': ranked(p => p.cas_tier?.startsWith('CAS Q1')),
    'CAS Q1 Top': ranked(p => p.cas_tier === 'CAS Q1 Top'),
    'CAS Q2': ranked(p => p.cas_tier === 'CAS Q2'),
    'casq4': ranked(p => p.cas_tier === 'CAS Q4'),
    'CCF-A CAS Q2': ranked(p => p.ccf_rank === 'CCF-A' && p.cas_tier === 'CAS Q2'),
    'CCF A 2027': ranked(p => p.ccf_rank === 'CCF-A' && Number(p.year) === 2027)
  });
  await go('/publications/');
  for (const [term, ids] of Object.entries(cases)) {
    await query.fill(term);
    assert.deepEqual(await visible(), ids.sort(), term);
  }
  await go('/publications/?q=CAS+Q2');
  assert.deepEqual(await visible(), cases['CAS Q2']);
  await query.fill('OnsetCheck');
  await line.selectOption('auditable-retrieval');
  await topic.selectOption('recommender-systems');
  await code.check();
  const shared = new URL(page.url());
  assert.deepEqual(Object.fromEntries(shared.searchParams),
    { q: 'OnsetCheck', line: 'auditable-retrieval', topic: 'recommender-systems', code: '1' });
  await page.reload();
  assert.deepEqual(await visible(), ['onsetcheck']);
  await go('/');
  await go(shared.href);
  assert.ok(await code.isChecked());
  assert.equal(await topic.inputValue(), 'recommender-systems');
  assert.equal(await line.inputValue(), 'auditable-retrieval');
  assert.equal(await query.inputValue(), 'OnsetCheck');
  assert.deepEqual(await visible(), ['onsetcheck']);
  await find('button[type=reset]').click();
  await page.waitForURL(origin + '/publications/');
  assert.equal((await visible()).length, papers.length);
  await go('/publications/?line=unknown&topic=unknown&q=' + encodeURIComponent('丁建栋'));
  assert.equal((await visible()).length, cases['丁建栋'].length);
  await go('/publications/?line=adaptive-recommendation#publication-onsetcheck');
  assert.ok((await visible()).includes('onsetcheck'));
  assert.equal(new URL(page.url()).search, '');
  console.log('PASS search, filter sharing, refresh, reset and deep links');

  for (const width of [320, 375, 768, 1360]) {
    await page.setViewportSize({ width, height: 812 });
    await go('/');
    assert.equal(await find('.paper-card h3 a').count(), 6);
    for (const slug of ['recommender-systems', 'llm-agents', 'data-mining']) {
      await go('/topics/' + slug + '/');
      await find('.subject-index .research-hero a').click();
      await page.waitForURL(origin + '/publications/?topic=' + slug);
      assert.deepEqual(await visible(), papers.filter(p => p.topic === slug).map(p => p.id).sort());
    }
    for (const path of ['/research/adaptive-recommendation/', '/research/auditable-retrieval/',
      '/patents/']) {
      await go(path);
      const links = find('.hero-actions a[href^="#"]');
      assert.equal(await links.count(), path.startsWith('/research/') ? 4 : 1);
      for (const link of await links.all()) {
        const hash = await link.getAttribute('href');
        await link.click();
        await page.waitForURL(origin + path + hash);
        const title = find(hash).locator('h2,h3').first();
        await page.waitForFunction(id => {
          const heading = document.getElementById(id).querySelector('h2,h3').getBoundingClientRect();
          return heading.top >= document.querySelector('.research-nav').getBoundingClientRect().bottom &&
            heading.bottom <= innerHeight;
        }, hash.slice(1));
        assert.ok(await title.isVisible(), path + hash);
      }
    }
    await go('/publications/');
    await go('/resources/');
    assert.equal(await find('.quickstart-details[open]').count(), 0);
    assert.equal(await find('.quickstart-details').count(), openSource.length);
    await find('.resource-picker a[href="#samecaprisk"]').click();
    await find('#samecaprisk details[open] pre').waitFor({ state: 'visible' });
    console.log('PASS navigation and layout at ' + width + 'px');
  }

  for (const item of openSource) {
    const paper = papers.find(p => p.id === item.publication_id);
    await go(paper.digest_url);
    await find('a[href="/resources/#' + item.id + '"]').click();
    const block = find('#' + item.id);
    await block.locator('details[open] pre').waitFor();
    assert.equal(await find('.quickstart-details[open]').count(), 1);
    await block.locator('.copy-commands').click();
    assert.equal(await page.evaluate(() => window.copied), item.onboarding.commands);
    await page.evaluate(() => { window.denyCopy = true; });
    await block.locator('.copy-commands').click();
    assert.equal(await page.evaluate(() => getSelection().toString().trim()), item.onboarding.commands.trim());
    await block.locator('summary').click();
    assert.equal(await find('.quickstart-details[open]').count(), 0);
    await find('.resource-picker a[href="#' + item.id + '"]').click();
    await block.locator('details[open] pre').waitFor({ state: 'visible' });
  }
  assert.deepEqual(errors, []);
  console.log('PASS ' + openSource.length + ' Digest links, copy payloads and manual fallback');
  const plain = await browser.newPage({ javaScriptEnabled: false });
  await plain.route('**/*', localOnly);
  await plain.goto(origin + '/publications/');
  assert.equal(await plain.locator('.record-item:visible').count(), papers.length);
  assert.ok(await plain.locator('.publication-filters').isHidden());
  await plain.goto(origin + '/resources/#samecaprisk');
  await plain.locator('#samecaprisk summary').click();
  assert.ok(await plain.locator('#samecaprisk pre').isVisible());
  assert.ok(await plain.locator('#samecaprisk button').isHidden());
  console.log('PASS no-JavaScript fallback');
}

(async () => {
  const browser = await chromium.launch({ channel: 'chrome', headless: true });
  try { await verify(browser); } finally { await browser.close(); }
})().catch(error => { console.error(error); process.exitCode = 1; });
