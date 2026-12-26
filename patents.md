---
last_modified_at: "2026-12-22"
layout: research
author_profile: false
title: "Patents"
permalink: /patents/
classes: wide
description: "Granted patents by Jiandong Ding spanning mobility intelligence, data platforms, interactive media, bioinformatics, and applied predictive systems."
---

{% assign patents = site.data.patents | where: "status", "Granted" %}
{% assign first_inventor = patents | where: "role", "First Inventor" %}
{% assign jurisdictions = patents | map: "jurisdiction" | uniq | sort %}
{% assign mobility_count = patents | where: "area", "Mobility and spatial intelligence" | size %}
{% assign platform_count = patents | where: "area", "Data and platform systems" | size %}
{% assign media_count = patents | where: "area", "Interactive media and content generation" | size %}
{% assign bio_count = patents | where: "area", "Bioinformatics" | size %}
{% assign other_count = patents.size | minus: mobility_count | minus: platform_count | minus: media_count | minus: bio_count %}

<div class="research-site">
  <section class="research-hero">
    <div class="research-shell hero-layout">
      <div>
        <h1>Patents</h1>
        <p class="lede">Granted patents across mobility and spatial intelligence, data platforms, interactive media, bioinformatics, and applied predictive systems.</p>
        <div class="hero-actions">
          <a class="button primary" href="#patent-record" data-scroll-ignore>View records</a>
        </div>
      </div>
      <aside class="summary-board" aria-label="Patent summary">
        <div class="summary-row"><strong>{{ patents.size }}</strong><span>granted patents</span></div>
        <div class="summary-row"><strong>{{ first_inventor.size }}</strong><span>as first inventor</span></div>
        <div class="summary-row"><strong>{{ jurisdictions.size }}</strong><span>jurisdictions ({{ jurisdictions | join: ", " }})</span></div>
      </aside>
    </div>
  </section>

  <section class="research-section">
    <div class="research-shell">
      <div class="section-head">
        <h2>Applied areas</h2>
        <p>The {{ patents.size }} granted patents span five applied areas, from industrial mobility, platform, and media systems to earlier bioinformatics work.</p>
      </div>
      <div class="topic-overview">
        <article class="topic-card"><h3>Mobility and spatial intelligence ({{ mobility_count }})</h3><p>Road network generation, traffic analysis, spatial object identification, region clustering, trajectory reconstruction, and candidate path search.</p></article>
        <article class="topic-card"><h3>Data and platform systems ({{ platform_count }})</h3><p>Service registration, ETL task processing, resource allocation, test-data expansion, and power-network topology detection.</p></article>
        <article class="topic-card"><h3>Interactive media and content generation ({{ media_count }})</h3><p>Virtual streaming management, virtual anchor behavior control, video preview animation, and text creation.</p></article>
        <article class="topic-card"><h3>Bioinformatics and sequence analysis ({{ bio_count }})</h3><p>Genome compression and decompression, gene-order management, and protein-sequence property analysis.</p></article>
        <article class="topic-card"><h3>Predictive and control systems ({{ other_count }})</h3><p>Resource-gap prediction modeling and applied control devices for industrial platforms.</p></article>
      </div>
    </div>
  </section>

  <section id="patent-record" class="research-section">
    <div class="research-shell">
      <div class="section-head">
        <h2>Patent records</h2>
      </div>
      <div class="record-list">
        <section class="patent-group">
          <div class="group-label">Granted</div>
          <div class="record-stack">
            {% for patent in patents %}
            <article class="patent-card">
              <div>
                <h3>{{ patent.title }}</h3>
                <div class="patent-meta meta-lines">
                  <span><a href="{{ patent.source_url }}">{{ patent.number }}</a></span>
                  <span>{{ patent.inventors }}</span>
                  <span>Granted {{ patent.grant_date }} · {{ patent.area }}</span>
                </div>
              </div>
              <div class="patent-tags">
                <span class="pill link">{{ patent.status }}</span>
                <span class="pill">{{ patent.jurisdiction }}</span>
                {% if patent.role == "First Inventor" %}<span class="pill topic">First Inventor</span>{% endif %}
              </div>
            </article>
            {% endfor %}
          </div>
        </section>
      </div>
    </div>
  </section>
</div>
