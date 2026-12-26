const filters = document.querySelector('.publication-filters');
const { query, line, topic, code } = filters.elements;

function normalizeSearch(value) {
  return value.toLowerCase().normalize('NFKC').replace(/[-‐‑–—/]/g, '').trim();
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
      row.dataset.method, row.dataset.aliases, row.dataset.keywords,
      row.querySelector('.record-program-link')?.textContent,
      row.querySelector('.meta-topic')?.textContent
    ];
    // Keep word boundaries and a compact form for names such as Semantic-ID and P/D-Serve.
    const words = fields.filter(Boolean).map(normalizeSearch);
    const compact = words.map(field => field.replace(/\s+/g, ''));
    return { row, text: [...words, ...compact].join(' ') };
  })
}));

function filterPublications() {
  const terms = normalizeSearch(query.value).split(/\s+/);
  let matches = 0;
  years.forEach(({ section, link, papers }) => {
    papers.forEach(({ row, text }) => {
      row.hidden = !terms.every(term => text.includes(term)) ||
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

function updateLineLink() {
  const url = new URL(location.href);
  if (line.value) url.searchParams.set('line', line.value);
  else url.searchParams.delete('line');
  if (document.getElementById(url.hash.slice(1))?.closest('[hidden]')) url.hash = '';
  history.replaceState(null, '', url);
}

filters.addEventListener('input', event => {
  filterPublications();
  if (event.target === line) updateLineLink();
});
filters.addEventListener('submit', event => event.preventDefault());
filters.addEventListener('reset', () => requestAnimationFrame(() => {
  filterPublications();
  updateLineLink();
}));
function revealLinkedPaper() {
  const target = document.getElementById(location.hash.slice(1));
  if (target?.closest('[hidden]')) {
    filters.reset();
    filterPublications();
    target.scrollIntoView();
  }
}
window.addEventListener('hashchange', revealLinkedPaper);
const requestedLine = new URLSearchParams(location.search).get('line');
if ([...line.options].some(option => option.value === requestedLine)) {
  line.value = requestedLine;
}
filterPublications();
revealLinkedPaper();
filters.hidden = false;
