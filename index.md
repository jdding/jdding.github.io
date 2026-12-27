---
last_modified_at: "2026-12-27"
layout: default
author_profile: false
title: "Jiandong Ding (丁建栋) | Recommender Systems & AI Search | Huawei"
description: "Jiandong Ding is a Principal Algorithm Expert at Huawei researching recommender systems, generative retrieval, Semantic IDs and AI agents. Explore publications, research findings and open-source tools."
classes: wide
---

{% include research-nav.html %}

{% assign topics = site.data.topics | sort: "order" %}
{% assign programs = site.data.research_programs | sort: "order" %}
{% assign all_public_papers = site.data.publications | where_exp: "item", "item.hidden != true" %}
{% assign selected_papers = all_public_papers | where: "selected", true | sort: "selected_order" %}

<main id="main" class="research-site homepage">
  <section class="research-hero">
    <div class="research-shell hero-layout hero-copy">
      <header class="hero-identity">
        <h1>Jiandong Ding <span class="identity-native-name">(丁建栋)</span></h1>
        <p class="hero-role">Principal Algorithm Expert · Huawei</p>
      </header>
      <img class="identity-portrait" src="/assets/images/Profile.webp" width="500" height="494" alt="Portrait of Jiandong Ding" fetchpriority="high">
      <div class="hero-details">
        <nav class="profile-links" aria-label="Contact and professional profiles">
          <a href="mailto:{{ site.data.internships.email }}">Email</a>
          {% assign profile_names = 'Google Scholar,GitHub,LinkedIn' | split: ',' %}
          {% for profile_name in profile_names %}
            {% assign profile = site.social_media | where: 'name', profile_name | first %}
            {% if profile %}<a rel="me" href="{{ profile.url }}">{{ profile.name }}</a>{% endif %}
          {% endfor %}
        </nav>
        <p class="lede">Which signals can recommender systems and AI agents rely on? I test how user history, item codes and search results affect ranking and use those findings to improve retrieval.</p>
        <div class="identity-facts" aria-label="Professional profile">
          <div>
            <span>Track record</span>
            <p>IBM · Bosch · Alibaba DAMO · Huawei</p>
          </div>
        </div>
        <div class="hero-actions" aria-label="Primary actions">
          <a class="button primary" href="#research" data-scroll-ignore>Explore research</a>
          <a class="text-link" href="/publications/">Publications</a>
          <a class="mobile-selected-link" href="#selected" data-scroll-ignore>Selected papers →</a>
        </div>
      </div>
    </div>
  </section>

  <section id="research" class="research-section">
    <div class="research-shell">
      <span id="trajectory" class="anchor-alias" aria-hidden="true"></span>
      <div class="section-head section-head-row">
        <h2>Research</h2>
        <a class="text-link" href="/resources/">Open-source examples →</a>
      </div>
      <div class="research-program-stack">
        {% for program in programs %}
        {% assign line_papers = all_public_papers | where: "program", program.id %}
        {% assign line_code = line_papers | where_exp: "item", "item.code_url" %}
        <article id="program-{{ program.id }}" class="research-program-block program-card" data-program="{{ program.id }}">
          <div class="program-overview">
            <h3><a class="paper-title-link" href="{{ program.url }}">{{ program.title }}</a></h3>
            <p>{{ program.hero_short }}</p>
            <div class="program-card-foot">
              <span class="program-metrics"><a href="/publications/?line={{ program.id }}">{{ line_papers.size }} papers</a> · <a href="{{ program.url }}#artifacts">{{ line_code.size }} code repos</a></span>
              <a class="text-link" href="{{ program.url }}">Explore line →</a>
            </div>
          </div>
        </article>
        {% endfor %}
      </div>
      <div class="research-resource-link recarch-banner">
        <div class="recarch-banner-copy">
          <strong>RecArch · Production Recommender Architecture Atlas</strong>
          <p>A bilingual library of industrial search, ranking, and generative recommendation architectures, built for engineers and AI agents.</p>
        </div>
        <div class="recarch-banner-actions">
          <a class="text-link" href="https://jdding.github.io/recarch/en/">Explore RecArch →</a>
          <a class="text-link" href="https://jdding.github.io/recarch/" lang="zh-Hans">中文版</a>
          <a class="pill link" href="https://jdding.github.io/recarch/en/ai/">AI / llms.txt</a>
        </div>
      </div>
    </div>
  </section>

  <section id="selected" class="research-section">
    <div class="research-shell">
      <span id="updates" class="anchor-alias" aria-hidden="true"></span>
      <span id="recent-publications" class="anchor-alias" aria-hidden="true"></span>
      <div class="section-head section-head-row">
        <div>
          <h2>Selected papers</h2>
        </div>
        <a class="text-link" href="/publications/">All publications</a>
      </div>
      <div class="paper-grid">
        {% for paper in selected_papers %}
        {% assign topic = topics | where: "slug", paper.topic | first %}
        {% if paper.program %}{% assign program = programs | where: "id", paper.program | first %}{% else %}{% assign program = nil %}{% endif %}
        <article class="paper-card" data-program="{{ paper.program | default: 'other' }}">
          <div class="paper-body">
            <div class="paper-meta">
              <span class="paper-venue">{% include publication-venue.html paper=paper %}</span>
              {% include publication-status.html paper=paper %}
              <span class="paper-context">{{ program.hero_title | default: paper.research_context | default: topic.title }}</span>
            </div>
            <h3><a class="paper-title-link" href="{{ paper.digest_url }}">{{ paper.title }}</a></h3>
            <div class="paper-description">
              <p>{{ paper.selected_summary }}</p>
              {% if paper.selected_evidence %}<p class="paper-evidence">{{ paper.selected_evidence | escape }}</p>{% endif %}
            </div>
            <div class="record-actions">
              {% if paper.digest_url %}<a class="pill digest" href="{{ paper.digest_url }}">Digest</a>{% endif %}
              {% include publication-links.html paper=paper prefer_paper=true %}
            </div>
          </div>
        </article>
        {% endfor %}
      </div>
    </div>
  </section>

  <section id="connect" class="research-section">
    <div class="research-shell">
      <div class="contact-closing">
        <div class="contact-intro">
          <h2>Contact and internships</h2>
          <p>{{ site.data.internships.homepage_summary }}</p>
          <nav class="contact-links" aria-label="Contact and opportunities">
            <a class="text-link" href="mailto:{{ site.data.internships.email }}">{{ site.data.internships.email }}</a>
            <a class="text-link" href="/collaborations/">Research collaboration</a>
            <a class="text-link" href="/collaborations/#research-intern">Research internships →</a>
          </nav>
        </div>
      </div>
    </div>
  </section>
</main>
