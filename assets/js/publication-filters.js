const filters = document.querySelector('.publication-filters');
const { query, line, topic, code } = filters.elements;

function normalizeSearch(value) {
  // Only fold known plurals. Stripping every final "s" would break venue names.
  return value.normalize('NFKC').toLowerCase()
    .replace(/(?:https?:\/\/)?(?:dx\.)?doi\.org\//g, '')
    .replace(/\b(skills|agents|ids|sids|semanticids|users|labels|papers|systems|recommendations|recommenders)\b/g,
      word => word.slice(0, -1))
    .replace(/[-‐‑–—/]/g, '').trim();
}

const years = [...document.querySelectorAll('.year-block')].map(section => ({
  section,
  link: document.querySelector(`.year-navigation a[href="#${section.id}"]`),
  papers: [...section.querySelectorAll('.record-item')].map(row => {
    const venue = row.querySelector('[itemprop="isPartOf"]');
    const fields = [
      row.querySelector('h3').textContent,
      row.querySelector('[itemprop="creditText"]').textContent,
      venue.textContent, venue.dataset.venueName, section.id,
      row.dataset.method, row.dataset.aliases, row.dataset.keywords, row.dataset.doi,
      row.querySelector('.sole-author')?.textContent,
      row.querySelector('.publication-status')?.textContent,
      row.querySelector('.record-authors strong') && filters.dataset.owner,
      row.querySelector('.record-program-link')?.textContent,
      row.querySelector('.meta-topic')?.textContent
    ];
    // Keep word boundaries and a compact form for names such as Semantic-ID and P/D-Serve.
    const words = fields.filter(Boolean).map(normalizeSearch);
    const compact = words.map(field => field.replace(/\s+/g, ''));
    // Use the primary CAS tier only. A journal can have a different subject-specific tier.
    const ranks = [row.dataset.ccfRank, row.dataset.casTier].filter(Boolean)
      .map(rank => normalizeSearch(rank).replace(/\s+/g, ''));
    return { row, ranks, text: [...words, ...compact].join(' ') };
  })
}));

function filterPublications() {
  const terms = normalizeSearch(query.value)
    .replace(/\bccf\s+([abc])\b/g, 'ccf$1')
    .replace(/\bcas\s*q\s*([1-4])\b/g, 'casq$1')
    .replace(/\bcasq([1-4])\s+top\b/g, 'casq$1top')
    .split(/\s+/);
  let matches = 0;
  years.forEach(({ section, link, papers }) => {
    papers.forEach(({ row, ranks, text }) => {
      row.hidden = !terms.every(term => /^(?:ccf[a-c]?|cas(?:q[1-4](?:top)?)?)$/.test(term)
        ? ranks.some(rank => rank.startsWith(term)) : text.includes(term)) ||
        Boolean(line.value && row.dataset.program !== line.value) ||
        Boolean(topic.value && row.dataset.topic !== topic.value) ||
        (code.checked && !row.hasAttribute('data-with-code'));
      if (!row.hidden) matches++;
    });
    link.hidden = section.hidden = papers.every(({ row }) => row.hidden);
  });
  filters.querySelector('[role="status"]').textContent = matches === 0
    ? 'No publications match. Try changing or clearing the filters.'
    : `${matches} ${matches === 1 ? 'publication' : 'publications'}`;
}

function updateFilterLink() {
  const url = new URL(location.href);
  const values = { q: query.value.trim(), line: line.value, topic: topic.value, code: code.checked ? '1' : '' };
  for (const [key, value] of Object.entries(values)) {
    if (value) url.searchParams.set(key, value);
    else url.searchParams.delete(key);
  }
  if (document.getElementById(url.hash.slice(1))?.closest('[hidden]')) url.hash = '';
  if (url.href !== location.href) history.replaceState(history.state, '', url);
}

function applyFilters() {
  filterPublications();
  updateFilterLink();
}

filters.addEventListener('input', applyFilters);
filters.addEventListener('submit', event => event.preventDefault());
filters.addEventListener('reset', () => requestAnimationFrame(applyFilters));

function revealLinkedPaper() {
  const target = document.getElementById(location.hash.slice(1));
  if (target?.closest('[hidden]')) {
    filters.reset();
    applyFilters();
    target.scrollIntoView();
  }
}

function restoreFilters() {
  const params = new URLSearchParams(location.search);
  query.value = params.get('q') || '';
  for (const select of [line, topic]) {
    select.value = params.get(select.name) || '';
    if (select.selectedIndex < 0) select.selectedIndex = 0;
  }
  code.checked = params.get('code') === '1';
  filterPublications();
  revealLinkedPaper();
}

window.addEventListener('hashchange', revealLinkedPaper);
window.addEventListener('popstate', restoreFilters);
filters.hidden = false;
restoreFilters();
