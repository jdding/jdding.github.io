---
last_modified_at: "2026-12-27"
layout: research
author_profile: false
title: "Full Publications"
permalink: /publications/
classes: wide
description: "Browse papers by Jiandong Ding (丁建栋) on reliable recommender systems, AI search and agent retrieval. Filter by research line or find papers with code."
---

{% assign publications = site.data.publications | where_exp: "item", "item.hidden != true" %}
{% assign topics = site.data.topics | sort: "order" %}
{% assign programs = site.data.research_programs | sort: "order" %}
{% assign years = publications | map: "year" | uniq | sort | reverse %}

<div class="research-site publications-page">
  <section class="research-hero">
    <div class="research-shell">
      <h1>Full publications</h1>
      <p class="record-meta">Select a title to read the research digest or bibliographic record.</p>
      <form class="publication-filters" role="search" aria-label="Filter publications" data-owner="{{ site.author.name | escape }}" hidden>
        <label>Search papers <input type="search" name="query" placeholder="Title, author, venue, DOI, CCF, CAS…" aria-controls="all-publications"></label>
        <label>Research line <select name="line" aria-controls="all-publications">
          <option value="">All research lines</option>
          {% for program in programs %}<option value="{{ program.id }}">{{ program.title }}</option>{% endfor %}
        </select></label>
        <label>Topic <select name="topic" aria-controls="all-publications">
          <option value="">All topics</option>
          {% for topic in topics %}<option value="{{ topic.slug }}">{{ topic.title }}</option>{% endfor %}
        </select></label>
        <label class="publication-code-filter"><input type="checkbox" name="code" aria-controls="all-publications"> With code</label>
        <button type="reset">Clear filters</button>
        <p class="publication-match" role="status"></p>
      </form>
      <nav class="year-navigation" aria-label="Publication years">{% for year in years %}{% assign yc = publications | where: "year", year | size %}{% capture ganzhi %}{% include year-ganzhi.html year=year %}{% endcapture %}<a href="#{{ year }}" class="year-chip" title="{{ year }} · {{ ganzhi }}" aria-label="{{ year }} ({{ ganzhi }})" data-scroll-ignore>{% include year-scale.html count=yc %}<span class="year-chip-num">{{ year }}</span><span class="year-chip-ganzhi">{{ ganzhi }}</span></a>{% endfor %}</nav>
    </div>
  </section>

  <section id="all-publications" class="research-section">
    <div class="research-shell">
      <div class="record-list">
        {% for year in years %}
        {% assign year_papers = publications | where: "year", year %}
        <section id="{{ year }}" class="year-block">
          {% capture year_ganzhi %}{% include year-ganzhi.html year=year %}{% endcapture %}
          <h2 class="year-label"><span class="year-heading-text"><span class="year-heading-num">{{ year }}</span><span class="year-ganzhi">{{ year_ganzhi }}</span></span><span class="year-label-scale">{% include year-scale.html count=year_papers.size %}</span></h2>
          <div class="record-stack">
            {% for paper in year_papers %}
            {% assign topic = topics | where: "slug", paper.topic | first %}
            {% assign topic_label = paper.topic_label | default: topic.title %}
            {% capture published_date %}{% include publication-date.html paper=paper %}{% endcapture %}
            {% assign published_date = published_date | strip %}
            <article id="publication-{{ paper.id }}" class="record-item" data-topic="{{ paper.topic }}"
              {% if paper.doi_url or paper.assigned_doi %}data-doi="{{ paper.doi_url | default: paper.assigned_doi | escape }}"{% endif %}
              {% if paper.ccf_rank %}data-ccf-rank="{{ paper.ccf_rank | escape }}"{% endif %}
              {% if paper.cas_tier %}data-cas-tier="{{ paper.cas_tier | escape }}"{% endif %}
              {% if paper.program %}data-program="{{ paper.program }}"{% endif %}
              {% if paper.contribution.label %}data-method="{{ paper.contribution.label | escape }}"{% endif %}
              {% if paper.aliases %}data-aliases="{{ paper.aliases | join: ' ' | escape }}"{% endif %}
              {% if paper.keywords %}data-keywords="{{ paper.keywords | join: ' ' | escape }}"{% endif %}
              {% if paper.code_url %}data-with-code{% endif %} itemscope itemtype="https://schema.org/ScholarlyArticle" itemid="{{ site.url }}{{ paper.digest_url }}#paper">
              <div>
                <h3 itemprop="headline">
                  {% if paper.digest_url %}<a class="record-title-link" href="{{ paper.digest_url }}" itemprop="url">{{ paper.title }}</a>{% else %}{{ paper.title }}{% endif %}
                </h3>
                <div class="record-meta meta-lines">
                  <span>{% include author-list.html authors=paper.authors credit=true %}</span>
                  {% assign method = paper.contribution.label | default: paper.aliases.first %}
                  {% if paper.method_label == false %}{% assign method = nil %}{% endif %}
                  <span class="record-venue">{% if method %}{% unless paper.title contains method %}<span class="method-name" itemprop="alternateName">{{ method | escape }}</span>{% endunless %}{% endif %}<span class="venue-name" itemprop="isPartOf" data-venue-name="{{ paper.venue | escape }}">{% include publication-venue.html paper=paper %}</span> {% include publication-status.html paper=paper published=true %}{% if topic_label and topic %} <a class="meta-topic" href="/topics/{{ topic.slug }}/">{{ topic_label }}</a>{% elsif topic_label %} <span class="meta-topic">{{ topic_label }}</span>{% endif %}</span>
                  {% if paper.program %}{% assign paper_program = site.data.research_programs | where: "id", paper.program | first %}<a class="record-program-link" href="{{ paper_program.url }}">{{ paper_program.title }}</a>{% endif %}
                  {% if published_date != empty %}<meta itemprop="datePublished" content="{{ published_date }}">{% endif %}
                  <meta itemprop="creativeWorkStatus" content="{{ paper.status }}">
                </div>
              </div>
              {% capture actions %}
                {% for link in paper.list_links %}
                <a class="pill link" href="{{ link.url }}">{{ link.label }}</a>
                {% endfor %}
                {% include publication-links.html paper=paper %}
              {% endcapture %}
              {% assign actions = actions | strip %}
              {% unless actions == empty %}<div class="record-actions">{{ actions }}</div>{% endunless %}
            </article>
            {% endfor %}
          </div>
        </section>
        {% endfor %}
      </div>
    </div>
  </section>
</div>

<script src="/assets/js/publication-filters.js?v=ranks-1" defer></script>
<script type="application/ld+json">
{
  "@context": "https://schema.org",
  "@type": "CollectionPage",
  "@id": "{{ site.url }}/publications/#collection",
  "url": "{{ site.url }}/publications/",
  "name": "Full Publications",
  "description": {{ page.description | jsonify }},
  "about": { "@id": "{{ site.url }}/#person" },
  "mainEntity": {
    "@type": "ItemList",
    "numberOfItems": {{ publications | size }},
    "itemListOrder": "https://schema.org/ItemListOrderDescending",
    "itemListElement": [
      {% for paper in publications %}{
        "@type": "ListItem",
        "position": {{ forloop.index }},
        "name": {{ paper.title | jsonify }},
        "url": "{{ site.url }}{{ paper.digest_url }}"
      }{% unless forloop.last %},{% endunless %}{% endfor %}
    ]
  }
}
</script>
