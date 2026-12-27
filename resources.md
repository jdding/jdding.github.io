---
last_modified_at: "2026-12-27"
layout: research
title: "Open-source quickstarts"
permalink: /resources/
description: "Run small CPU examples for DeltaGate, SIDInspector, SIDScope, FocalSwap, ONHC, OnsetCheck and SameCapRisk. Each guide includes inputs and expected outputs."
---
<!-- Hallmark · pre-emit critique: P5 H4 E4 S5 R5 V4; existing research-site tokens retained. -->
<div class="research-site">
  <section class="research-hero">
    <div class="research-shell">
      <h1>Start with a small example</h1>
      <p class="lede">Choose a task to see the requirements, run a CPU example and check your results.</p>
      <h2 id="choose-a-resource">Choose a resource</h2>
      <table class="resource-picker" aria-labelledby="choose-a-resource">
        <thead><tr><th scope="col">Resource</th><th scope="col">Use it to</th><th scope="col">When</th></tr></thead>
        <tbody>
          {% for artifact in site.data.open_source %}
          <tr>
            <th scope="row"><a class="text-link" href="#{{ artifact.id }}" data-scroll-ignore>{{ artifact.title }}</a></th>
            <td>{{ artifact.task | default: artifact.summary }}</td><td>{{ artifact.use_when | default: 'See quickstart' }}</td>
          </tr>
          {% endfor %}
          <tr><th scope="row"><a class="text-link" href="https://jdding.github.io/recarch/">RecArch</a></th><td>Explore a reference architecture for recommender systems.</td><td>During system design</td></tr>
        </tbody>
      </table>
      <p class="record-meta">For ongoing updates, see the <a class="text-link" href="https://jdding.github.io/recarch/changelog/">RecArch changelog</a> or each repository's commit history on GitHub.</p>
      <p class="record-meta">Commands use macOS/Linux shells. Keep SIDInspector and SIDScope in separate virtual environments because they share an import name.</p>
    </div>
  </section>
  {% for artifact in site.data.open_source %}
  {% assign start = artifact.onboarding %}
  {% assign paper = site.data.publications | where: "id", artifact.publication_id | first %}
  {% assign program = site.data.research_programs | where: "id", artifact.program | first %}
  <section id="{{ artifact.id }}" class="research-section resource-quickstart">
    <div class="research-shell">
      <div class="section-head"><h2>{{ artifact.title }}</h2><p>{{ artifact.summary }}</p></div>
      <dl class="digest-record">
        <div><dt>Requirements</dt><dd>{{ start.requirements }}</dd></div>
        <div><dt>Expected output</dt><dd>{{ start.output }}</dd></div>
      </dl>
      <details class="quickstart-details">
        <summary aria-label="Run the example for {{ artifact.title }}">Run the example</summary>
        <p>{{ start.input }}</p>
        <div class="command-tools">
          <button type="button" class="button secondary copy-commands" aria-controls="commands-{{ artifact.id }}" hidden>Copy commands</button>
          <span role="status"></span>
        </div>
        <pre class="quickstart-code"><code id="commands-{{ artifact.id }}">{{ start.commands | escape }}</code></pre>
        <p>{{ start.interpretation }}</p>
        <p class="record-meta">Checked against the <a class="text-link" href="{{ start.source_url }}">example source</a> on {{ start.reviewed_on }}. The commands use that revision and the expected output covers only the bundled example.</p>
        <a class="text-link" href="{{ start.guide_url }}">{{ start.guide_label | default: "Use your own data" }} →</a>
        <p class="record-meta">Research line · <a class="text-link" href="{{ program.url }}">{{ program.title }}</a></p>
      </details>
      <div class="hero-actions">
        <a class="text-link" href="{{ artifact.repository_url }}">Repository</a>
        <a class="text-link" href="{{ paper.digest_url }}">Paper digest</a>
        <a class="text-link" href="#choose-a-resource" data-scroll-ignore>Back to list ↑</a>
      </div>
    </div>
  </section>
  {% endfor %}
</div>
<script src="/assets/js/resource-quickstarts.js?v=1" defer></script>

<script type="application/ld+json">
{
  "@context": "https://schema.org",
  "@graph": [
    {% for artifact in site.data.open_source %}
    {% assign resource_paper = site.data.publications | where: "id", artifact.publication_id | first %}
    {% include software.json paper=resource_paper %}{% unless forloop.last %},{% endunless %}
    {% endfor %}
  ]
}
</script>
