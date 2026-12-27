# Publication Data & Digest Module — Maintenance Guide

Updated 2026-12-27

## Data ownership

- `_data/publications.yml` owns paper facts, status, version dates, ordered author text, contribution summaries, resources, Digest bodies, sources, and explicit connected-work links.
- `_data/research_programs.yml` owns the two research questions and representative paper IDs. The homepage reads each representative's mechanism and scoped evidence from the paper record; full explanations and limits remain in the Digest.
- `_data/research_trajectory.yml` connects public work into research strands and remains in `/api/research.json`. It is an editorial interpretation, not a claim that every paper is a descendant of one algorithm. The homepage uses a short narrative instead of repeating the paper lists.
- `_data/news.yml` owns dated events, with a paper ID and type or a project title and URL. Events remain in `/api/research.json`; joint acceptance announcements appear with the corresponding Full publications entry. Paper status today must not rewrite a historical event.
- `_data/open_source.yml` owns resource-specific descriptions and quickstarts. The validator checks its program against the associated publication. RecArch has a separate link on `/resources/`, without being forced into a paper quickstart record.

The homepage order is identity → research questions/contributions → six selected papers → recruitment/contact. More papers and examples are reached through Full publications and Resources. `/#updates` and `/#recent-publications` reach Selected papers and its Full publications link; `/#trajectory` reaches the short research-history paragraph. Keep both research-program anchors stable.

Per-paper route shells live in `papers/<slug>.md`. Each shell binds a `publication_id` to an explicit `permalink`; keep existing permalinks stable when moving or renaming source files.

## Status and date contract

| Field | Meaning |
|---|---|
| status | preprint, accepted, or published; requires evidence |
| year | Bibliographic grouping year; not evidence of an exact publication date |
| venue_year | Conference year when different from the proceedings citation year |
| preprint_date | First public preprint date |
| acceptance_date | Verified acceptance date; independent of public availability |
| published_date | Verified formal/first-online publication date |
| issue_date | Journal issue month (YYYY-MM); not a first-online date or evidence of publication on its own |
| news.type + news.date | A specific event matching the corresponding date field |

Do not use the former ambiguous `publication_date` field. An accepted paper may have a preprint date without a formal publication date.

`published_date` preserves source precision: use `YYYY-MM-DD` when the publisher gives a day, or `YYYY-MM` when only a month is supplied. Never invent the first day of a month. DOI registration dates are not publication dates. Once a formal reading URL is verified, prefer it over arXiv for `paper_url`.

`publication-date.html` supplies one policy to citation tags, Digest JSON-LD, list microdata, and the graph API:

- Published: published_date, then the verified issue_date, then the bibliographic year.
- Preprint: preprint_date, falling back to its year.
- Accepted: omit datePublished/citation_publication_date, even when a preprint exists. The human page and raw JSON still expose its explicitly labeled preprint/acceptance dates.

Journal venue labels use full name (abbreviation), with no appended year. Conferences use abbreviation + venue_year/year. `publication-status.html` adds Accepted or Preprint separately. Do not encode state in selected_label or a venue name.

BIS appears under its conference year 2024. Its first online publication date is 2024-12-07. Springer cites the proceedings in 2025, stored separately in `citation_year`.

## Search and repository links

The route shell provides a short search title and description. Keep the full formal title in the publication record for the H1, citation tags and article metadata. Give each published or accepted paper an explicit `venue_type`. The publication list displays a method name from `contribution.label` or the first alias when the formal title omits it. Keep aliases specific to the paper.

A Digest block can carry a `reference` with a label and a versioned URL including the page fragment. State the comparison, sample and metric next to the link. Use `assigned_doi` for an allocated identifier pending publication. Use `doi_url` after verifying the resolver and record.

The website, Resources and graph reuse `_includes/software.json`. Each repository links to its paper via `citation`. Only projects in `open_source.yml` receive a local quickstart. The repository URL alone does not establish authorship or maintenance. An optional `recarch_system` names a related architecture card. Check the bilingual card and the paper link together when changing it.

## Research content

- `program`: one current primary research line. Historical foundations and serving systems need not be forced into it.
- `representative_publication_ids`: a small set per program, independent of Selected papers.
- `contribution`: problem, mechanism, evidence, boundary; each is grounded in the public work. These describe the paper, not an inferred personal role.
- `related_work`: publication_id and a short relationship explaining complementarity or extension. Do not substitute arbitrary same-topic neighbors.
- `digest_blocks`: ordered title/text blocks; show the research explanation before bibliographic details.
- `digest_sources`: primary URLs plus version/section labels for new or substantially revised Digests.
- A page without digest_blocks is labeled **Paper record**, not Digest. Keep its existing URL.

Do not infer personal leadership or contribution allocation from author order. No private project, submission status, unpublished method, or internal metric should enter these files.

## Resource links and images

`publication-links.html` keeps action labels consistent and avoids an identical Paper/DOI URL appearing twice. Actual PDF URLs use PDF; arXiv abstract pages use arXiv; publisher pages use Publisher or DOI.

The homepage sorts the six papers with `selected: true` by `selected_order` (1–6). Keep the publication records in chronological order. The approved homepage sequence is FocalSwap, DeltaGate, SIDInspector, SkillContrast, IGPO and Mult-BiW. If the owner changes this selection, update the order in `scripts/verify_site.rb` and check both research lines.

For a substantive change to a paper, update `last_modified_at` in its `papers/*.md` file and any list or research page whose content also changes. Use the date of the edit in quotes, e.g. `"2026-12-26"`. Jekyll uses this value for sitemap `lastmod`. Leave the date alone for a rebuild or a cosmetic change.

Keep the existing chosen graphics. Large images use their WebP variants; Digest figures link to the full-size original. Images supplement text rather than carry the only explanation.

## Update and release

1. Update the canonical paper data and its source/version evidence.
2. Add current-line and connected-work associations where meaningful. Check sources before writing claims.
3. Add a news event only for a verified date and event type.
4. Build from the repository root with `JEKYLL_ENV=production bundle exec jekyll build --baseurl ""`. Keep screenshots and local reports in `output/`. Git and Jekyll exclude that directory.
5. Run `bundle exec ruby scripts/verify_site.rb _site`. It checks paper status and dates, research links, selected papers, content order, JSON, canonical URLs and internal links. It also checks that local artifacts stay out of the build and that the root verification files and shared analytics script match their sources.
6. Inspect desktop plus 320/375/414/768px. Check menu, compact research entries, selected-paper shortcut, contact links, long titles, and a representative Digest. If browser access is unavailable, report that limitation separately from static checks.
7. Review the diff and publish the approved changes. Match the Pages deployment to the pushed commit and check the live pages. When removing assets, check links from the rendered HTML, feeds, social previews and API data. Verify the root search verification files and `/assets/js/research-analytics.js` after changes to build exclusions. RecArch uses that script and deploys separately from its own repository.
8. Search Console indexing is a separate check; a successful build does not prove indexing.

## Retained compatibility and pending material

The old manual `_data/knowledge-graph.json` copy remains pending an external-consumer audit; the live graph is `/api/knowledge-graph.json`. Do not use the manual copy to update website facts.

Eleven historical paper records still lack extended Digest bodies after the four priority additions. They are labeled honestly and can be expanded from primary evidence later. Personal role descriptions remain absent until the author supplies or confirms them.

CIKM DOI availability must be checked against current publisher records before changing status or removing an identifier; an old pending-registration note is not current verification.

## Research guides and social previews

Guide sources live in `research/guides/`. A guide sets its permanent URL, research program, question, short navigation title, answer and ordered paper IDs. The research page and related paper pages link back automatically. Link each example in the guide text to its `/resources/#<id>` section. Keep commands and setup instructions in `_data/open_source.yml` for Resources. Check the evidence links, the guide's rendered copy and the corresponding entry in `/api/research.json` together.

Each paper shell references its own PNG under `assets/images/social/`. Use `header.og_image`, a descriptive `header.og_image_alt` and a matching `image`. The default size is 1200 × 630. Four existing illustrated cards use 627px height and set `header.og_image_height`. Keep those originals.

After a paper's title, venue, or publication status changes, build the site and run `node scripts/asset-tools/paper-cards.cjs _site` with Chrome and playwright-core available. The generator reads the built publication API and skips the four original cards. Rebuild and run the site verifier before release. Check the card text visually as well as the markup.
