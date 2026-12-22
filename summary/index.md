---
layout: research
author_profile: false
title: "Research Profile Overview"
permalink: /summary/
classes: wide
description: "Overview of Jiandong Ding's research at Huawei, including publications, patents, research topics, open-source artifacts, and collaboration routes."
robots: "noindex, follow"
sitemap: false
---

<div class="research-site">
  <section class="research-hero">
    <div class="research-shell">
      <h1>Research profile overview</h1>
      <p class="lede">A compact overview of Jiandong Ding's research areas, publication record, patent record, active projects, and collaboration routes.</p>
    </div>
  </section>

  <section class="research-section">
    <div class="research-shell">
      <div class="section-head">
        <h2>Main sections</h2>
      </div>
      <div class="topic-page-grid">
        <article class="topic-card">
          <h3>Research mainline</h3>
          <p>The <a href="/#research">homepage</a> presents adaptive recommendation and auditable AI retrieval through representative contributions. Its <a href="/#trajectory">research connections</a> section relates earlier learning methods, current papers, and industrial systems without treating them as one algorithm.</p>
        </article>
        <article class="topic-card">
          <h3>Full publications</h3>
          <p>The <a href="/publications/">publication page</a> groups {{ site.data.publications | where_exp: "item", "item.hidden != true" | size }} papers by year, with recent work first, paper links, and research notes connected to each entry.</p>
        </article>
        <article class="topic-card">
          <h3>Topic pages</h3>
          <p><a href="/topics/llm-agents/">LLM Agents</a>, <a href="/topics/recommender-systems/">Recommender Systems</a>, and <a href="/topics/data-mining/">Data Mining</a> each summarize a public research area and connect it to mature outputs.</p>
        </article>
        <article class="topic-card">
          <h3>Patents</h3>
          <p>The <a href="/patents/">patents page</a> lists {{ site.data.patents | where: "status", "Granted" | size }} granted patents across mobility intelligence, data platforms, interactive media, bioinformatics, and applied predictive systems.</p>
        </article>
      </div>
    </div>
  </section>

  <section class="research-section">
    <div class="research-shell">
      <div class="section-head">
        <h2>Structured data</h2>
        <p>Machine-readable research data is available for academic indexing, answer engines, and profile extraction.</p>
      </div>
      <div class="record-list">
        <section class="year-block">
          <div class="year-label">API</div>
          <div class="record-stack">
            <article class="record-item"><div><h3><a class="record-title-link" href="/api/research.json">Research profile</a></h3><div class="record-meta">Machine-readable profile and research data.</div></div></article>
            <article class="record-item"><div><h3><a class="record-title-link" href="/api/">Publications, patents, topics, and projects</a></h3><div class="record-meta">JSON endpoints for the site's public research records.</div></div></article>
            <article class="record-item"><div><h3><a class="record-title-link" href="/api/knowledge-graph.json">Research graph</a></h3><div class="record-meta">JSON-LD graph and <a href="/llms.txt">LLM-readable index</a>.</div></div></article>
          </div>
        </section>
      </div>
    </div>
  </section>
</div>
