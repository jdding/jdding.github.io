---
layout: research
author_profile: false
title: "Collaborations"
permalink: /collaborations/
classes: wide
description: "Research collaboration, student research internship, invited talk, and applied AI exchange opportunities with Jiandong Ding at Huawei."
---

{% assign collaborations = site.data.research.collaborations %}
{% assign internship = site.data.internships %}

<div class="research-site">
  <section class="research-hero">
    <div class="research-shell">
      <h1>Collaborations</h1>
      <p class="lede">Research internships, joint research, and invited talks.</p>
      <div class="hero-actions">
        <a class="text-link" href="mailto:dingjiandong2@huawei.com?subject=Research%20collaboration">Discuss a collaboration</a>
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
      <p>The button opens an editable draft in your email app. Attach your CV before sending. You can also email <a href="mailto:{{ internship.email }}">{{ internship.email }}</a> directly.</p>
      <details class="program-more">
        <summary>Application email template</summary>
        <p><strong>Subject:</strong> {{ internship.subject }}</p>
        <pre class="application-template">{{ internship.email_body | escape }}</pre>
      </details>
    </div>
  </section>

  <section class="research-section">
    <div class="research-shell">
      <div class="section-head">
        <h2>Institutional collaboration history</h2>
        <p>Current and past institutional collaborations.</p>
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
</div>
