---
layout: research
author_profile: false
title: "Patents"
permalink: /patents/
classes: wide
description: "Patents by Jiandong Ding spanning recommendation, interactive media, mobility intelligence, data platforms, and sequence analysis."
---

{% assign patents = site.data.patents | where: "status", "Granted" %}
{% assign first_inventor = patents | where: "role", "First Inventor" %}
{% assign jurisdictions = patents | map: "jurisdiction" | uniq %}

<div class="research-site">
  <section class="research-hero">
    <div class="research-shell hero-layout">
      <div>
        <h1>Patents</h1>
        <p class="lede">Granted patents across interactive media, mobility intelligence, data platforms, user modeling, and earlier sequence-analysis work.</p>
        <div class="hero-actions">
          <a class="button primary" href="#patent-record">View records</a>
        </div>
      </div>
      <aside class="summary-board" aria-label="Patent summary">
        <div class="summary-row"><strong>{{ patents.size }}</strong><span>granted patents</span></div>
        <div class="summary-row"><strong>{{ first_inventor.size }}</strong><span>as first inventor</span></div>
        <div class="summary-row"><strong>{{ jurisdictions.size }}</strong><span>jurisdictions (CN, US, DE)</span></div>
      </aside>
    </div>
  </section>

  <section class="research-section">
    <div class="research-shell">
      <div class="section-head">
        <h2>Applied areas</h2>
        <p>The records fall into five applied areas, from current industrial AI systems to earlier sequence-analysis work.</p>
      </div>
      <div class="topic-overview">
        <article class="topic-card"><h3>User modeling and applied systems</h3><p>Resource-gap prediction models and applied control systems in industrial platforms.</p></article>
        <article class="topic-card"><h3>Interactive media</h3><p>Virtual streaming, live broadcast interaction, sound effects, video preview, and content generation.</p></article>
        <article class="topic-card"><h3>Mobility and spatial intelligence</h3><p>Road networks, traffic analysis, spatial-region modeling, route search, and trip-mode recommendation.</p></article>
        <article class="topic-card"><h3>Data and platform systems</h3><p>ETL processing, service registration, resource allocation, data visualization, and test-data expansion.</p></article>
        <article class="topic-card"><h3>Bioinformatics and sequence analysis</h3><p>Gene sequence management, genome compression, and protein-sequence analysis.</p></article>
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
                  <span>{{ patent.year }} / {{ patent.area }}</span>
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
