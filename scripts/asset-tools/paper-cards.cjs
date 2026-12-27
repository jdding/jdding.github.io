// Run with Node and playwright-core after building the site. Chrome renders
// committed PNGs locally. GitHub Pages needs no browser or Node dependency.
const fs = require('node:fs');
const path = require('node:path');
const { chromium } = require('playwright-core');
const root = path.resolve(__dirname, '../..');
const papers = JSON.parse(fs.readFileSync(path.resolve(process.argv[2] || '_site', 'api/publications.json')));
const logo = fs.readFileSync(path.join(root,'assets/images/brand-mark.svg')).toString('base64');
const legacy = new Set(['deltagate','sidinspector','sidscope','skillresolve-bench']);
const esc = s => s.replaceAll('&','&amp;').replaceAll('<','&lt;').replaceAll('>','&gt;');
const fields = {'recommender-systems':'Recommender systems','llm-agents':'AI search & agents','data-mining':'Data mining'};
const label = p => p.display_venue || (p.venue_type === 'journal' ? p.venue :
  p.status === 'preprint' ? 'arXiv preprint' : p.venue_short+' '+(p.venue_year || p.year));
const template = p => {
  const name = p.contribution?.label || (p.method_label !== false && p.aliases?.[0]);
  const topic = fields[p.topic] || 'Research';
  const color = p.program === 'auditable-retrieval' ? '#11665f' : '#174ea6';
  const title = esc(p.title);
  const tag = name && !p.title.includes(name) ? name : topic;
  return `<!doctype html><meta charset="utf-8"><style>
    *{box-sizing:border-box}body{margin:0;color:#172126;background:#f6f4ee;font:26px Arial,sans-serif;display:grid;grid-template-rows:94px 1fr 85px;height:630px;padding:32px 58px 22px;border-left:15px solid ${color}}
    header,footer{display:flex;align-items:center;justify-content:space-between;gap:20px}
    header{border-bottom:2px solid #cdd2d0}header strong{margin-right:auto;font-size:32px}
    footer{border-top:2px solid #cdd2d0;color:#43525a;font-size:24px}
    main{display:flex;flex-direction:column;justify-content:center;gap:18px}
    b{font-size:27px;color:${color}}h1{font:700 62px/1.09 Arial,sans-serif;letter-spacing:-1.6px;margin:0;text-wrap:balance}
    footer span:last-child{color:${color}}img{width:66px;height:66px}
  </style><header><img src="data:image/svg+xml;base64,${logo}"><strong>Jiandong Ding</strong><span>Huawei</span></header>
  <main><b>${esc(label(p))}${p.status==='accepted'?' · Accepted':''}</b><h1>${title}</h1></main>
  <footer><span>${esc(tag)}</span><span>jdding.github.io${esc(p.digest_url)}</span></footer>`;
};
(async()=>{
  const browser = await chromium.launch({channel:'chrome',headless:true});
  try {
    const page = await browser.newPage({viewport:{width:1200,height:630}});
    for(const p of papers.filter(p=>!legacy.has(p.id))){
      await page.setContent(template(p));
      await page.evaluate(()=>{
        const h=document.querySelector('h1');
        for(let s=60;h.offsetHeight>308 && s>=42;s-=2) h.style.fontSize=s+'px';
        if(h.offsetHeight>308 || document.body.scrollWidth>1200 || document.body.scrollHeight>630)
          throw Error(h.textContent);
      });
      await page.screenshot({path:path.join(root,'assets/images/social',p.id+'-og.png')});
    }
  } finally { await browser.close(); }
})().catch(e=>{console.error(e);process.exitCode=1});
