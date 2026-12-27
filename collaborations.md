---
last_modified_at: "2026-12-27"
layout: research
author_profile: false
title: "Contact & Collaboration"
permalink: /collaborations/
classes: wide
description: "Contact Jiandong Ding at Huawei about joint research or invited talks. Find research internship requirements, application instructions, institutional collaborations and academic service."
---

{% assign collaborations = site.data.research.collaborations %}
{% assign internship = site.data.internships %}
{% assign service_items = site.data.service %}

<div class="research-site">
  <section class="research-hero">
    <div class="research-shell">
      <h1>{{ page.title | escape }}</h1>
      <p class="lede">For joint research or speaking invitations, email me at <a href="mailto:{{ internship.email }}">{{ internship.email }}</a>.</p>
      <div class="hero-actions">
        <a class="text-link" href="#research-intern" data-scroll-ignore>Research internships</a>
        <a class="text-link" href="#institutional-collaborations" data-scroll-ignore>Institutional collaborations</a>
        <a class="text-link" href="#academic-service" data-scroll-ignore>Academic service</a>
      </div>
    </div>
  </section>

  <section id="research-intern" class="research-section">
    <div class="research-shell">
      <div class="section-head">
        <h2>{{ internship.title }}</h2>
        <p>{{ internship.intro }}</p>
      </div>
      <h3>Research directions</h3>
      <ol class="internship-directions">
        {% for direction in internship.directions %}
        <li><strong>{{ direction.title }}.</strong> {{ direction.description }}</li>
        {% endfor %}
      </ol>
      <h3>Background and availability</h3>
      <p>Applicants should have strong machine-learning fundamentals and hands-on Python experience. {{ internship.logistics }} {{ internship.preference }}</p>
      <h3>Apply by email</h3>
      <p>To apply, email <a href="mailto:{{ internship.email }}">{{ internship.email }}</a> with your CV, the direction you’re interested in, one research question you’d like to explore, and one or two links to relevant papers or code. Please include your earliest start date, how long you can stay, and how many days per week you can work onsite.</p>
      <div class="hero-actions">
        <a class="button primary" href="mailto:{{ internship.email }}?subject={{ internship.subject | uri_escape }}&amp;body={{ internship.email_body | uri_escape }}">Draft application</a>
        <a class="button secondary" href="/resources/">Explore the code</a>
      </div>
      <p>The button opens an editable draft in your email app. Attach your CV before sending.</p>
      <details class="program-more">
        <summary>Application email template</summary>
        <p><strong>Subject:</strong> {{ internship.subject }}</p>
        <pre class="application-template">{{ internship.email_body | escape }}</pre>
      </details>
    </div>
  </section>

  <section id="institutional-collaborations" class="research-section">
    <div class="research-shell">
      <div class="section-head">
        <h2>Institutional collaborations</h2>
      </div>
      {% assign ongoing_collaborations = collaborations | where: "status", "Current" %}
      {% assign past_collaborations = collaborations | where: "status", "Past" %}
      <div class="record-list">
        <section class="year-block" aria-labelledby="ongoing-collaborations">
          <h3 id="ongoing-collaborations" class="year-label">Ongoing collaborations</h3>
          <div class="record-stack">
            {% for item in ongoing_collaborations %}
            <article class="record-item">
              <div>
                <h4>{{ item.name }}</h4>
                <div class="record-meta meta-lines">
                  <span>{{ item.location }}</span>
                  {% if item.focus %}<span>{{ item.focus }}</span>{% endif %}
                </div>
              </div>
            </article>
            {% endfor %}
          </div>
        </section>
        <details class="program-more" id="past-collaborations">
          <summary>Past collaborations ({{ past_collaborations.size }})</summary>
          <div class="record-stack">
            {% for item in past_collaborations %}
            <article class="record-item">
              <div>
                <h4>{{ item.name }}</h4>
                <div class="record-meta meta-lines">
                  <span>{{ item.location }}</span>
                  {% if item.focus %}<span>{{ item.focus }}</span>{% endif %}
                </div>
              </div>
            </article>
            {% endfor %}
          </div>
        </details>
      </div>
    </div>
  </section>

  <section id="academic-service" class="research-section">
    <div class="research-shell">
      <div class="section-head">
        <h2>Academic service</h2>
        <p>Current program committee and reviewing service.</p>
      </div>
      {% assign pc_service = service_items | where: "group", "Program Committee" %}
      {% assign reviewer_service = service_items | where: "group", "Reviewer" %}
      <div class="record-list">
        <section class="year-block" aria-labelledby="service-pc">
          <h3 id="service-pc" class="year-label">Program Committee</h3>
          <div class="record-stack">
            {% for item in pc_service %}
            <article class="record-item">
              <div>
                <h4>{{ item.venue }}</h4>
                <div class="record-meta meta-lines">
                  <span>{{ item.role }}</span>
                  <span>{{ item.detail }}</span>
                </div>
              </div>
              <div class="record-actions">
                <span class="pill">{{ item.year }}</span>
              </div>
            </article>
            {% endfor %}
          </div>
        </section>
        <section class="year-block" aria-labelledby="service-reviewer">
          <h3 id="service-reviewer" class="year-label">Reviewer</h3>
          <div class="record-stack">
            {% for item in reviewer_service %}
            <article class="record-item">
              <div>
                <h4>{{ item.venue }}</h4>
                <div class="record-meta meta-lines">
                  <span>{{ item.role }}</span>
                  <span>{{ item.detail }}</span>
                </div>
              </div>
              <div class="record-actions">
                <span class="pill">{{ item.year }}</span>
              </div>
            </article>
            {% endfor %}
          </div>
        </section>
      </div>
    </div>
  </section>
</div>
