# frozen_string_literal: true
# Run after Jekyll: bundle exec ruby scripts/verify_site.rb /path/to/_site
require 'yaml'
require 'json'
require 'date'
require 'uri'
require 'nokogiri'

ROOT = File.expand_path('..', __dir__)
SITE = File.expand_path(ARGV.fetch(0, '_site'))
failures = []
checks = 0
check = lambda do |condition, message|
  checks += 1
  failures << message unless condition
end
data = lambda { |name| YAML.load_file(File.join(ROOT, '_data', "#{name}.yml")) }
papers = data.call('publications').reject { |p| p['hidden'] }
by_id = papers.to_h { |p| [p['id'], p] }
programs = data.call('research_programs')
program_ids = programs.map { |p| p['id'] }
selected = %w[focalswap deltagate sidinspector skillcontrast igpo-ai-search tois-popularity-bias]
expected_date = lambda do |p|
  case p['status']
  when 'published' then (p['published_date'] || p['issue_date'] || p['year']).to_s
  when 'preprint' then (p['preprint_date'] || p['year']).to_s
  end
end
html = lambda { |url| Nokogiri::HTML(File.read(File.join(SITE, url.sub(%r{^/}, ''), 'index.html'))) }
%w[output archive .aris .mimosa .video_agent .playwright-cli .DS_Store].each do |path|
  check.call(!File.exist?(File.join(SITE, path)), "local #{path} must stay out of the published site")
end
google_verification = 'google6eff937026b402e5.html'
google_file = File.join(SITE, google_verification)
check.call(File.file?(google_file) && File.read(google_file).strip == "google-site-verification: #{google_verification}", 'invalid Google verification page')
%w[BingSiteAuth.xml assets/js/research-analytics.js].each do |path|
  target = File.join(SITE, path)
  check.call(File.file?(target) && File.binread(target) == File.binread(File.join(ROOT, path)), "missing or changed #{path}")
end
check.call(papers.map { |p| p['id'] }.uniq.size == papers.size, 'duplicate publication IDs')
featured = papers.select { |p| p['selected'] }.sort_by { |p| p['selected_order'].to_i }
check.call(featured.map { |p| p['id'] } == selected, 'selected membership or order changed')
check.call(featured.map { |p| p['selected_order'] } == (1..6).to_a, 'selected_order must run from 1 to 6')
check.call(program_ids.all? { |id| featured.count { |p| p['program'] == id } == 3 }, 'expected three selected papers per research line')
papers.group_by { |p| p['year'] }.each do |year, group|
  acc_dates = group.map { |p| p['acceptance_date'] || p['acceptance_reported_date'] }.compact
  check.call(acc_dates == acc_dates.sort.reverse, "#{year}: accepted papers are not in reverse acceptance-date order #{acc_dates.inspect}")
  pre_dates = group.select { |p| p['status'] == 'preprint' }.map { |p| p['preprint_date'] }.compact
  check.call(pre_dates == pre_dates.sort.reverse, "#{year}: preprints are not in reverse preprint-date order #{pre_dates.inspect}")
end
tkde = by_id.fetch('dygraph')
check.call(tkde['status'] == 'published' && tkde['issue_date'] == '2026-11', 'TKDE must reflect its released November issue')
papers.each do |p|
  id = p['id']
  check.call(%w[accepted published preprint].include?(p['status']), "#{id}: invalid status")
  check.call(!p.key?('publication_date'), "#{id}: ambiguous legacy date")
  check.call(p['status'] == 'published' || !p['published_date'], "#{id}: unpublished work has a formal date")
  check.call(!p['program'] || program_ids.include?(p['program']), "#{id}: unknown program")
  %w[preprint_date acceptance_date published_date issue_date].each do |key|
    next unless p[key]
    begin
      if %w[published_date issue_date].include?(key) && p[key].match?(/\A\d{4}-\d{2}\z/)
        Date.strptime(p[key], '%Y-%m')
      elsif key == 'issue_date'
        check.call(false, "#{id}: issue_date must use YYYY-MM")
      else
        Date.iso8601(p[key])
      end
    rescue ArgumentError, TypeError
      check.call(false, "#{id}: invalid #{key}")
    end
  end
  (p['related_work'] || []).each do |r|
    check.call(by_id.key?(r['publication_id']) && r['publication_id'] != id && !r['relationship'].to_s.empty?, "#{id}: invalid related work")
  end
  (p['digest_sources'] || []).each do |source|
    check.call(source['url'].start_with?('https://') && !source['label'].to_s.empty?, "#{id}: invalid source")
  end
end
programs_by_id = programs.to_h { |p| [p['id'], p] }
programs.each do |program|
  check.call(program['url'] == "/research/#{program['id']}/", "#{program['id']}: invalid research line url")
  program['representative_publication_ids'].each do |id|
    p = by_id[id]
    check.call(p && p['program'] == program['id'], "#{id}: representative program mismatch")
    check.call(p && %w[problem mechanism finding evidence boundary].all? { |key| !p.dig('contribution', key).to_s.empty? }, "#{id}: incomplete contribution")
  end
  track_ids = (program['subtracks'] || []).flat_map { |t| t['publication_ids'] || [] }
  check.call(track_ids.uniq == track_ids, "#{program['id']}: duplicate subtrack publication IDs")
  track_ids.each do |id|
    p = by_id[id]
    check.call(p && p['program'] == program['id'], "#{id}: subtrack program mismatch")
  end
end
data.call('open_source').each do |resource|
  p = by_id[resource['publication_id']]
  check.call(p && p['program'] == resource['program'], "#{resource['id']}: resource/program mismatch")
end
data.call('research_trajectory').each do |strand|
  check.call(strand['publication_ids'].all? { |id| by_id.key?(id) }, "#{strand['id']}: invalid trajectory references")
end
data.call('news').each do |event|
  if event['type'] == 'project'
    check.call(!event['title'].to_s.empty? && event['url'].to_s.start_with?('https://') && event['date'].to_s.match?(/\A\d{4}-\d{2}-\d{2}\z/), 'invalid project news event')
    next
  end
  p = by_id[event['publication_id']]
  field = { 'accepted' => 'acceptance_date', 'accepted_reported' => 'acceptance_reported_date', 'preprint' => 'preprint_date', 'published' => 'published_date' }[event['type']]
  check.call(p && field && p[field] == event['date'], "#{event['publication_id']}: event/date mismatch")
end

home = html.call('/')
list = html.call('/publications/')
home_meta = YAML.load_file(File.join(ROOT, 'index.md'))
check.call(home.at_css('title').text == home_meta['title'], 'homepage search title differs from source')
check.call(home.at_css('meta[name="description"]')['content'] == home_meta['description'], 'homepage description differs from source')
%w[title description].each do |key|
  check.call(home.at_css("meta[property='og:#{key}']")['content'] == home_meta[key], "Open Graph #{key} differs from homepage")
  check.call(home.at_css("meta[name='twitter:#{key}']")['content'] == home_meta[key], "Twitter #{key} differs from homepage")
end
check.call(home.at_css('link[rel="icon"][href="/favicon.ico"]') && File.file?(File.join(SITE, 'favicon.ico')), 'missing root favicon')
%w[/faq/ /summary/].each do |path|
  redirect = html.call(path)
  destination = 'https://jdding.github.io/'
  check.call(redirect.at_css('link[rel="canonical"]')&.[]('href') == destination &&
             redirect.at_css('meta[http-equiv="refresh"]')&.[]('content') == "0; url=#{destination}" &&
             redirect.at_css('a')&.[]('href') == destination, "#{path}: missing homepage redirect or fallback")
  check.call(redirect.at_css('meta[name="robots"]')&.[]('content')&.include?('noindex'), "#{path}: redirect must not be indexed")
end

paths = %w[/ /publications/ /resources/ /collaborations/ /patents/]
paths += programs.map { |p| p['url'] } + data.call('topics').map { |t| "/topics/#{t['slug']}/" }
paths += papers.map { |p| p['digest_url'] }
guides = Dir.glob(File.join(ROOT, 'research/guides/*.md')).map { |file| YAML.load_file(file) }
check.call(guides.size == 7, 'expected seven research guides')
guide_api = JSON.parse(File.read(File.join(SITE, 'api/research.json'))).fetch('researchGuides')
guides.each do |g|
  url = g['permalink']
  paths << url
  guide = html.call(url)
  line = programs_by_id.fetch(g['program_id'])
  examples = data.call('open_source').select { |r| g['studies'].include?(r['publication_id']) }
  expected_examples = examples.map { |r| "/resources/##{r['id']}" }.sort
  check.call(guide.css('a[href^="/resources/#"]').map { |a| a['href'] }.sort == expected_examples, "#{url}: missing or repeated example links")
  check.call(guide.css('pre, .guide-demo').empty?, "#{url}: installation commands belong in Resources")
  check.call(guide_api.any? { |entry| entry['url'] == "https://jdding.github.io#{url}" && entry['publicationIds'] == g['studies'] && entry['answer'] == g['answer'] }, "#{url}: stale research API")
  check.call(html.call(line['url']).at_css("a[href='#{url}']"), "#{url}: missing research line link")
  check.call(guide.at_css('h1').text == g['title'] && guide.css('.guide-copy h2').length >= 3, "#{url}: incomplete guide")
  check.call(guide.at_css('link[rel="canonical"]')['href'] == "https://jdding.github.io#{url}", "#{url}: canonical mismatch")
  check.call(File.read(File.join(SITE, 'llms.txt')).include?("https://jdding.github.io#{url}"), "#{url}: missing guide in text index")
  g['studies'].each do |id|
    digest = by_id.fetch(id)['digest_url']
    check.call(guide.at_css("a[href='#{digest}']") && html.call(digest).at_css("a[href='#{url}']"), "#{id}: guide should link both ways")
  end
end
sitemap = Nokogiri::XML(File.read(File.join(SITE, 'sitemap.xml'))) { |cfg| cfg.strict.nonet }
entries = sitemap.remove_namespaces!.xpath('/urlset/url')
check.call(entries.map { |e| e.at_xpath('loc').text }.sort == paths.map { |p| "https://jdding.github.io#{p}" }.sort, 'sitemap URLs differ from public pages')
entries.each do |entry|
  stamps = entry.xpath('lastmod')
  date = begin
    DateTime.iso8601(stamps.text).to_date
  rescue ArgumentError
    nil
  end
  check.call(stamps.size == 1 && date && date <= Date.today, "#{entry.at_xpath('loc').text}: missing, invalid or future lastmod")
end
graph = JSON.parse(File.read(File.join(SITE, 'api/knowledge-graph.json')))['@graph']
abstracts = JSON.parse(File.read(File.join(ROOT, '_data/author_abstracts.json')))
check.call(abstracts.keys.sort == %w[deltagate focalswap sidinspector sidscope skillcontrast skillresolve-bench], 'unexpected abstract set')
guides.each do |g|
  page = html.call(g['permalink'])
  node = page.css('script[type="application/ld+json"]').map { |s| JSON.parse(s.text) }.find { |n| n['@type'] == 'TechArticle' }
  citations = g['studies'].map { |id| "https://jdding.github.io#{by_id.fetch(id)['digest_url']}#paper" }
  check.call(node && page.at_css('#guide') && graph.include?(node) && node['citation'].map { |c| c['@id'] } == citations, "#{g['permalink']}: missing or inconsistent guide graph")
end
feed = Nokogiri::XML(File.read(File.join(SITE, 'feed.xml'))) { |config| config.strict.nonet }
entries = feed.remove_namespaces!.xpath('/feed/entry')
check.call(entries.size == data.call('news').size + guides.size, 'feed entries missing')
check.call(entries.map { |e| e.at_xpath('id').text }.uniq.size == entries.size, 'duplicate feed IDs')
dates = entries.map { |e| DateTime.iso8601(e.at_xpath('updated').text) }
check.call(dates == dates.sort.reverse, 'feed dates out of order')
entries.each do |entry|
  check.call(%w[title summary].all? { |tag| !entry.at_xpath(tag).text.strip.empty? } && entry.at_xpath('link')['href'].start_with?('https://jdding.github.io/'), 'invalid feed item')
end
maps = File.readlines(File.join(SITE, 'robots.txt')).grep(/^Sitemap:/).map { |line| line.split.last }
check.call(maps.sort == %w[https://jdding.github.io/sitemap.xml https://jdding.github.io/recarch/sitemap.xml].sort, 'missing or duplicate sitemap declarations')
software = graph.select { |node| node['@type'] == 'SoftwareSourceCode' }
check.call(software.map { |n| n['codeRepository'] }.sort == papers.map { |p| p['code_url'] }.compact.sort, 'software nodes differ from paper repositories')
tools = data.call('open_source').to_h { |r| [r['publication_id'], r] }
atlas = graph.find { |n| n['@id'] == 'https://jdding.github.io/recarch/#atlas' }
check.call(atlas && atlas.dig('maintainer', '@id') == 'https://jdding.github.io/#person', 'RecArch maintainer missing')
api_papers = JSON.parse(File.read(File.join(SITE, 'api/publications.json')))
check.call(api_papers == papers, 'publication API differs from source')
check.call(home.css('main').size == 1, 'homepage needs one main landmark')
check.call(home.at_css('.skip-links a')['href'] == '#research-navigation', 'skip link targets hidden navigation')
check.call(home.css('.research-nav a[href="/#research"], .research-nav a[href="#research"]').empty?, 'duplicate Research shortcut in primary navigation')
check.call(home.at_css('.research-menu-panel a[href="/"][aria-current="page"]'), 'mobile Home link missing')
check.call(home.at_css('.hero-actions a[href="#research"]')['data-scroll-ignore'] != nil, 'research link must respect sticky-navigation offset')
shortcut = home.at_css('.hero-copy a.mobile-selected-link[href="#selected"]')
check.call(shortcut && shortcut['data-scroll-ignore'] != nil, 'mobile selected-papers shortcut missing')
check.call(home.css('.paper-card').size == 6, 'rendered selected cards changed')
check.call(home.css('.news-list, .research-trajectory, .contribution-list').empty?, 'removed homepage lists returned')
check.call(home.css('.paper-card h3 a').map { |a| a['href'] } == selected.map { |id| by_id.fetch(id)['digest_url'] }, 'rendered selected order changed')
check.call(home.css('.paper-card .paper-description p:first-child').map(&:text) == featured.map { |p| p['selected_summary'] }, 'selected summaries differ from source')
check.call(home.css('.paper-card .paper-evidence').map(&:text) == selected.map { |id| by_id.fetch(id)['selected_evidence'] }.compact, 'selected evidence differs from source')
check.call(home.css('.paper-card .paper-context, .identity-facts, .hero-actions a[href="/publications/"]').empty?, 'redundant homepage information')
data.call('topics').each do |topic|
  slug = topic['slug']
  archive = html.call("/topics/#{slug}/")
  shown = papers.select { |p| p['topic'] == slug && p['topic_page'] != false }
  check.call(archive.css('ul.subject-list').first.css('a').map { |a| a['href'] } == shown.map { |p| p['digest_url'] }, "#{slug}: archive records changed")
  check.call(archive.at_css("a[href='/publications/?topic=#{slug}']"), "#{slug}: filtered topic link missing")
end
check.call(home.css('.paper-card img').empty?, 'selected papers should not load digest illustrations')
check.call(home.css('.hero-copy .profile-links a').size == 4, 'homepage profile links missing')
check.call(list.at_css('.research-nav a[href="/publications/"][aria-current="page"]'), 'publications navigation current state missing')
check.call(list.at_css('.publication-filters[hidden]') && list.at_css('script[src^="/assets/js/publication-filters.js"][defer]'), 'publication filters must progressively enhance the full list')
check.call(list.css('.publication-filters select[name="line"] option').map { |o| o['value'] } == [''] + program_ids, 'research line filter options out of sync')
check.call(home.css('.record-item').empty?, 'duplicated recent publication list returned')
section_ids = home.css('.homepage > section').map { |s| s['id'] }.compact
check.call(section_ids == %w[research selected connect], 'homepage reading order changed')
%w[recent-publications updates trajectory].each do |id|
  check.call(home.at_css("##{id}"), "legacy #{id} anchor missing")
end
programs.each do |program|
  block = home.at_css("#program-#{program['id']}")
  check.call(block && block.at_css("a[href='#{program['url']}']"), "#{program['id']}: homepage missing link to research line page")
  check.call(block && block.at_css("h3 a[href='#{program['url']}']"), 'homepage research line link missing')
  check.call(block && block.at_css("a[href='/publications/?line=#{program['id']}']"), 'homepage filtered publications link missing')
  check.call(block && block.css('[data-publication-id]').empty?, 'homepage repeats representative paper cards')
  page_doc = html.call(program['url'])
  check.call(page_doc.css('.research-nav a[aria-current="page"]').empty?, "#{program['id']}: unrelated navigation item marked current")
  check.call(page_doc.at_css('link[rel="canonical"]')['href'] == "https://jdding.github.io#{program['url']}", "#{program['id']}: research line canonical mismatch")
  expected_ids = papers.select { |p| p['program'] == program['id'] }.map { |p| p['id'] }.sort
  rendered_ids = page_doc.css('[data-program-paper-id]').map { |el| el['data-program-paper-id'] }.sort
  check.call(rendered_ids == expected_ids, "#{program['id']}: research line page paper set mismatch")
  page_doc.css('[data-program-paper-id]').each do |entry|
    id = entry['data-program-paper-id']
    check.call(entry.css('a').map { |a| a['href'] } == [by_id.fetch(id)['digest_url']], "#{id}: wrong paper link in research line")
  end
  check.call(page_doc.at_css("a[href='/publications/?line=#{program['id']}']"), "#{program['id']}: filtered full list missing")
  program['recarch_links'].each do |item|
    check.call(page_doc.at_css("#artifacts a[href='#{item['url']}']"), "#{item['title']}: RecArch link missing")
  end
  program['representative_publication_ids'].each do |id|
    paper = by_id.fetch(id)
    card = page_doc.at_css(".program-evidence-card[data-publication-id='#{id}']")
    check.call(card && card.at_css('details')&.text&.include?(paper['contribution']['boundary']), "#{id}: representative boundary missing from study details")
    check.call(card && card.at_css('dl')&.text&.include?(paper['contribution']['finding']), "#{id}: key finding missing")
    refs = Array(paper['digest_blocks']).map { |block| block.dig('reference', 'url') }.compact
    check.call(card && card.css('details a').map { |a| a['href'] } == refs, "#{id}: research evidence links differ from digest")
  end
  data.call('open_source').select { |r| r['program'] == program['id'] }.each do |resource|
    check.call(page_doc.at_css("a[href='/resources/##{resource['id']}']"), "#{program['id']}: missing quickstart link for #{resource['id']}")
  end
end
data.call('news').select { |event| event['type'] == 'accepted_reported' && event['additional_title'] }.each do |event|
  note = list.at_css("#publication-#{event['publication_id']} .acceptance-note")&.text.to_s
  check.call(note.include?(event['additional_title']) && note.include?(event['date']), 'joint acceptance announcement lost from full list')
end
check.call(list.css('[id^="publication-"]').size == papers.size, 'full list count mismatch')
check.call(list.css('.year-block > h2').size > 0, 'year headings missing')
benchmark_link = list.at_css('#publication-skillresolve-bench[data-with-code] a[href="https://github.com/jdding/SameCapRisk"]')
check.call(benchmark_link&.text == 'Benchmark', 'SameCapRisk benchmark missing from With code results')
papers.each do |p|
  id = p['id']
  doc = html.call(p['digest_url'])
  row = list.at_css("#publication-#{id}")
  check.call(row.css("a[href='#{p['digest_url']}']").size == 1 && row.at_css('h3 a')['href'] == p['digest_url'], "#{id}: title must be the single record link")
  check.call(row['data-ccf-rank'] == p['ccf_rank'] && row['data-cas-tier'] == p['cas_tier'], "#{id}: ranking search data mismatch")
  check.call(row.css('.rank-badge').empty? && !row.text.match?(/\b(?:CCF-[ABC]|CAS Q[1-4])\b/), "#{id}: visible list rating")
  details = doc.css('.digest-record dt').to_h { |dt| [dt.text, dt.next_element.text] }
  check.call(details['CCF rank']&.split&.first == p['ccf_rank'] && details['CAS partition'] == p['cas_detail'], "#{id}: digest rankings changed")
  expected_topics = p['program'] ? [] : ["/topics/#{p['topic']}/"]
  check.call(doc.css('.digest-side a[href^="/topics/"]').map { |a| a['href'] } == expected_topics, "#{id}: duplicate or missing topic")
  check.call(row['data-topic'] == p['topic'] && row.key?('data-with-code') == !!p['code_url'], "#{id}: filter data differs from source")
  check.call(row['data-program'] == p['program'] && row['data-method'] == p.dig('contribution', 'label'), "#{id}: research line or method mismatch")
  %w[aliases keywords].each do |field|
    check.call(row["data-#{field}"].to_s == Array(p[field]).join(' '), "#{id}: missing search #{field}")
  end
  check.call(row.at_css('[itemprop="isPartOf"]')['data-venue-name'] == p['venue'], "#{id}: searchable venue differs from source")
  check.call(row['data-doi'] == (p['doi_url'] || p['assigned_doi']), "#{id}: searchable DOI mismatch")
  solo = p['authors'] == 'Jiandong Ding'
  check.call(row.at_css('[itemprop="creditText"]').text.strip == p['authors'], "#{id}: author metadata altered")
  [row, doc].each do |surface|
    check.call(surface.css('.sole-author').map(&:text) == (solo ? ['Sole author'] : []), "#{id}: incorrect sole author label")
  end
  if p['year'] == 2027 && p['venue_short'] == 'WSDM'
    track = %w[onhc onsetcheck].include?(id) ? 'Short Paper' : 'Main Track'
    check.call(row.at_css('.venue-name').text.strip == "WSDM 2027 #{track}", "#{id}: WSDM track mismatch")
  end
  if p['authors'].split(',').map(&:strip).include?('Jiandong Ding')
    check.call(row.at_css('[itemprop="creditText"] strong')&.text == 'Jiandong Ding', "#{id}: owner not highlighted in author list")
  end
  if p['digest_image'] && p['image']
    illustration = doc.at_css('.digest-visual a img')
    check.call(illustration && illustration['src'] == (p['image_webp'] || p['image']) && illustration['width'].to_i == p['image_width'] && illustration['height'].to_i == p['image_height'], "#{id}: digest illustration missing or incorrectly sized")
  end
  article = doc.css('script[type="application/ld+json"]').map { |el| JSON.parse(el.text) }.find { |o| o['@type'] == 'ScholarlyArticle' }
  graph_paper = graph.find { |n| n['@id'] == "https://jdding.github.io#{p['digest_url']}#paper" }
  authors = p['authors'].split(',').map(&:strip)
  check.call(row.css('[itemprop="author"] [itemprop="name"]').map(&:text) == authors, "#{id}: list author order mismatch")
  check.call(doc.css('meta[name="citation_author"]').map { |e| e['content'] } == authors, "#{id}: citation author order mismatch")
  check.call([article, graph_paper].all? { |rec| rec['author'].map { |a| a['name'] } == authors }, "#{id}: structured author mismatch")
  check.call(doc.at_css('h1').text.strip == p['title'] && doc.at_css('meta[name="citation_title"]')['content'] == p['title'], "#{id}: search title leaked into official title")
  unless p['status'] == 'preprint'
    kind = p['venue_type']
    check.call(%w[journal conference].include?(kind) && doc.at_css("meta[name='citation_#{kind}_title']")&.[]('content') == p['venue'], "#{id}: citation venue mismatch")
  end
  check.call(!doc.at_css('meta[name="description"]')['content'].match?(/\baccepted\b/i), "#{id}: stale acceptance metadata") if p['status'] == 'published'
  check.call(Array(article['sameAs']).uniq == Array(article['sameAs']) && article['sameAs'] == graph_paper['sameAs'], "#{id}: duplicate or inconsistent identifiers")
  if p['assigned_doi'] && !p['doi_url']
    check.call(!doc.at_css('meta[name="citation_doi"]') && doc.css('a').none? { |a| a['href'].to_s.include?(p['assigned_doi']) }, "#{id}: inactive DOI offered as a published link")
  end
  if p['code_url']
    repo = software.find { |v| v['codeRepository'] == p['code_url'] }
    check.call(repo && repo.dig('citation', '@id') == article['@id'] && article['subjectOf'] == graph_paper['subjectOf'] && article['subjectOf'].include?({'@id' => repo['@id']}), "#{id}: code and paper not linked in both directions")
    quickstart = tools[id] && "https://jdding.github.io/resources/##{tools[id]['id']}"
    check.call(repo && repo.dig('subjectOf', 'url') == quickstart, "#{id}: incorrect quickstart ownership")
  end
  if p['recarch_system']
    system_url = "https://jdding.github.io/recarch/en/systems/#{p['recarch_system']}/"
    check.call(doc.at_css("a[href='#{system_url}']") && atlas.fetch('hasPart').any? { |system| system['url'] == system_url && system.dig('citation', '@id') == article['@id'] }, "#{id}: RecArch link missing")
  end
  if p['selected'] || p['recarch_system']
    refs = p.fetch('digest_blocks').map { |b| b['reference'] }.compact
    check.call(!refs.empty? && refs.all? { |r| r['url'].start_with?('https://') && doc.at_css("a.evidence-reference[href='#{r['url']}']")&.text&.include?(r['label']) }, "#{id}: missing evidence reference")
    label = p.dig('contribution', 'label') || p.fetch('aliases').first
    check.call(row.text.include?(label) && doc.at_css('title').text.include?(label), "#{id}: missing visible method name")
    check.call(home.at_css(".paper-card a[href='#{p['digest_url']}']").ancestors('article').first.text.include?(label), "#{id}: method missing from homepage card") if p['selected']
  end
  image = doc.at_css('meta[property="og:image"]')['content']
  check.call(image == "https://jdding.github.io/assets/images/social/#{id}-og.png" &&
             doc.at_css('meta[name="twitter:image"]')['content'] == image &&
             doc.at_css('meta[name="twitter:card"]')['content'] == 'summary_large_image', "#{id}: wrong share image")
  check.call(doc.at_css('meta[property="og:image:alt"]')&.[]('content')&.include?(p['title']), "#{id}: missing image description")
  dims = %w[width height].map { |axis| doc.at_css("meta[property='og:image:#{axis}']")['content'].to_i }
  png = File.join(SITE, URI(image).path)
  check.call(File.file?(png) && File.binread(png, 24)[16, 8].unpack('NN') == dims && dims.first == 1200, "#{id}: image size metadata mismatch")
  citation = doc.at_css('meta[name="citation_publication_date"]')&.[]('content')
  micro = row.at_css('[itemprop="datePublished"]')&.[]('content')
  dates = [article['datePublished'], graph_paper['datePublished'], citation, micro]
  check.call(dates.all? { |date| date == expected_date.call(p) }, "#{id}: machine date disagreement #{dates.inspect}")
  check.call(article['creativeWorkStatus'] == p['status'] && graph_paper['creativeWorkStatus'] == p['status'], "#{id}: machine status mismatch")
  (p['related_work'] || []).each do |relation|
    url = by_id.fetch(relation['publication_id'])['digest_url']
    link = doc.at_css(".related-publications a[href='#{url}']")
    check.call(link && link.parent.at_css('p').text == relation['relationship'], "#{id}: connected work missing or changed")
  end
  if p['status'] != 'published'
    status = p['status'] == 'accepted' ? 'Accepted' : 'Preprint'
    check.call(row.css('.publication-status').text.include?(status), "#{id}: list status absent")
    check.call(doc.css('.digest-kicker .publication-status').text.include?(status), "#{id}: digest status absent")
    topic = html.call("/topics/#{p['topic']}/")
    topic_row = topic.css('.subject-list li').find { |el| el.at_css('a')&.[]('href') == p['digest_url'] }
    check.call(topic_row && topic_row.css('.publication-status').text.include?(status), "#{id}: topic status absent") unless p['topic_page'] == false
  end
  if p['program']
    program_url = programs_by_id.fetch(p['program']).fetch('url')
    check.call(doc.at_css(".digest-research-link a[href='#{program_url}']"), "#{id}: digest program absent")
    check.call(graph_paper['about'].any? { |a| a['@id'].end_with?("#program-#{p['program']}") }, "#{id}: graph program absent")
  end
  check.call(doc.at_css('#paper') && row['itemid'] == article['@id'] && graph_paper['@id'] == article['@id'], "#{id}: inconsistent article identity")
  crumbs = doc.css('script[type="application/ld+json"]').map { |el| JSON.parse(el.text) }.find { |o| o['@type'] == 'BreadcrumbList' }
  check.call(crumbs['itemListElement'].map { |e| e['item'] } == ['https://jdding.github.io/', 'https://jdding.github.io/publications/', article['url']], "#{id}: wrong breadcrumbs")
  original = abstracts[id]
  check.call([article['abstract'], graph_paper['abstract'], doc.at_css('#abstract p')&.text].all? { |v| v == original&.fetch('text') }, "#{id}: inconsistent abstract")
  check.call(doc.at_css('#abstract a')['href'] == original['source'], "#{id}: abstract source mismatch") if original
  first_heading = doc.at_css('.digest-main .digest-block:not(.author-abstract) h2')&.text
  check.call(first_heading == (p['digest_blocks'] ? p['digest_blocks'].first['title'] : 'Bibliographic details'), "#{id}: content must precede bibliographic details")
  actions = doc.css('.hero-actions a').map { |a| a['href'] }
  check.call(actions.uniq == actions, "#{id}: duplicate resource links")
  check.call(doc.at_css('link[rel="canonical"]')['href'] == "https://jdding.github.io#{p['digest_url']}", "#{id}: canonical changed")
end
Dir.glob(File.join(SITE, '**/*.json')).each { |path| JSON.parse(File.read(path)) }
Dir.glob(File.join(SITE, '**/*.html')).each do |path|
  doc = Nokogiri::HTML(File.read(path))
  doc.css('script[type="application/ld+json"]').each { |s| JSON.parse(s.text) }
  doc.css('.paper-card, .program-evidence-card').each do |card|
    link = card.at_css('h3 a')['href']
    check.call(card.css("a[href='#{link}']").size == 1, "#{path}: duplicate link to #{link}")
  end
  ids = doc.css('[id]').map { |el| el['id'] }
  check.call(ids.uniq == ids, "#{path}: duplicate IDs")
  doc.css('a[href^="/"]').each do |link|
    uri = URI.parse(link['href']) rescue next
    target = File.join(SITE, URI.decode_www_form_component(uri.path))
    target = File.join(target, 'index.html') if File.directory?(target)
    check.call(File.file?(target), "#{path}: broken internal link #{link['href']}")
    if uri.fragment && File.file?(target) && File.extname(target) == '.html'
      target_doc = Nokogiri::HTML(File.read(target))
      check.call(target_doc.css('[id]').any? { |el| el['id'] == uri.fragment }, "#{path}: missing fragment #{link['href']}")
    end
  end
end
recruitment = data.call('internships')
collab = html.call('/collaborations/')
apply_link = collab.at_css('#research-intern a[href*="?subject="]')
mail = URI.parse(apply_link['href'])
fields = URI.decode_www_form(mail.opaque.split('?', 2).last).to_h
check.call(mail.scheme == 'mailto' && mail.opaque.split('?').first == recruitment['email'], 'application recipient mismatch')
check.call(fields['subject'] == recruitment['subject'] && fields['body'] == recruitment['email_body'], 'application template encoding mismatch')
check.call(%w[logistics preference].all? { |key| collab.at_css('#research-intern').text.include?(recruitment[key]) }, 'internship requirements missing')
check.call(collab.css('#research-intern h3').map(&:text) == ['Research directions', 'Background and availability', 'Apply by email'], 'internship sections missing or reordered')
check.call(home.text.include?(recruitment.fetch('homepage_summary')), 'homepage recruitment summary missing')
check.call(collab.css('#research-intern .internship-directions li strong').map { |el| el.text.delete_suffix('.') } == recruitment.fetch('directions').map { |dir| dir.fetch('title') }, 'internship directions missing or out of order')
check.call(%w[gridbd-rec lcd4ts].all? { |id| by_id.fetch(id)['status'] == 'accepted' && list.at_css("section[id='2027'] #publication-#{id}") }, '2027 accepted records missing')
check.call(list.at_css("section[id='2024'] #publication-bis-nl2sql") && by_id.fetch('bis-nl2sql')['citation_year'] == 2025, 'BIS grouping or citation year incorrect')
contact_title = 'Contact & Collaboration'
%w[.research-nav-links-desktop .research-menu-panel].each do |menu|
  [home, collab].each do |doc|
    links = doc.css("#{menu} a[href='/collaborations/'], #{menu} a[href='/#connect']")
    check.call(links.map(&:text) == [contact_title] && links.first['href'] == '/collaborations/', "#{menu}: expected one combined contact link")
  end
  check.call(collab.at_css("#{menu} a[href='/collaborations/'][aria-current='page']"), "#{menu}: contact page not highlighted")
end
check.call(collab.at_css('h1')&.text == contact_title, 'contact heading mismatch')
check.call(collab.at_css('.research-hero a[href="mailto:' + recruitment['email'] + '"]')&.text == recruitment['email'], 'contact email missing from page introduction')
check.call(home.css('.profile-links a[href^="mailto:"]').map { |a| a['href'] } == ["mailto:#{recruitment['email']}"], 'homepage profile email missing or duplicated')
check.call(home.css('#connect a').map { |a| a['href'] } == ['/collaborations/#research-intern'], 'homepage closing section must link directly to internships only')
check.call(home.at_css('.research-resource-link a[href="https://jdding.github.io/recarch/"]'), 'standalone RecArch link missing')
check.call(collab.css('[aria-labelledby="ongoing-collaborations"] h4').map(&:text) == ['Fudan University', 'Shanghai Jiao Tong University'], 'current collaborations differ from approved list')
past = collab.at_css('details#past-collaborations')
check.call(past && !past.key?('open') && past.css('h4').map(&:text).include?('Nanjing University'), 'past collaborations not collapsed or Nanjing missing')
resources = html.call('/resources/')
open_source = data.call('open_source')
picker = resources.css('.resource-picker tbody tr')
picker_links = picker.map { |row| row.at_css('th[scope="row"] a')&.[]('href') }
check.call(picker_links == open_source.map { |resource| "##{resource['id']}" } + ['https://jdding.github.io/recarch/'], 'resource picker links out of sync')
check.call(resources.at_css('script[src^="/assets/js/resource-quickstarts.js"][defer]'), 'quickstart interactions missing')
check.call(open_source.any? { |r| r['publication_id'] == 'skillresolve-bench' && r['id'] == 'samecaprisk' }, 'SameCapRisk quickstart missing')
check.call(picker.all? { |row| row.css('td').size == 2 && row.css('td').none? { |cell| cell.text.strip.empty? } }, 'resource picker needs a use and stage per row')
open_source.each do |resource|
  start = resource.fetch('onboarding')
  block = resources.at_css("##{resource['id']}")
  check.call(start['revision'].match?(/\A[0-9a-f]{40}\z/) && start['commands'].include?(start['revision']), 'quickstart revision not pinned')
  check.call(block.at_css('pre code').text == start['commands'], 'quickstart commands altered by rendering')
  check.call(block.text.include?(start['interpretation']), "#{resource['id']}: quickstart output explanation missing")
  paper = by_id.fetch(resource['publication_id'])
  check.call(resource['repository_url'] == paper['code_url'], "#{resource['id']}: repository mismatch")
  check.call(block.at_css('details:not([open]) summary') && block.at_css("button[hidden][aria-controls='commands-#{resource['id']}']"), 'quickstart default state incorrect')
  check.call(!paper['display_venue'] || resource['record'] == paper['display_venue'], "#{resource['id']}: resource venue mismatch")
  check.call(html.call(paper['digest_url']).at_css("a[href='/resources/##{resource['id']}']"), 'digest quickstart entry absent')
end
check.call(JSON.parse(File.read(File.join(SITE, 'api/research.json')))['openSource'] == data.call('open_source'), 'resource API drift')
if failures.empty?
  puts "PASS: #{checks} assertions; #{papers.size} papers; 6 selected; status/date, relationships, content order, JSON and internal links."
else
  warn failures.join("\n")
  abort "FAIL: #{failures.size} of #{checks} assertions"
end
