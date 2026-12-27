---
layout: guide
demo: sidinspector
program_id: adaptive-recommendation
permalink: /research/semantic-ids/
studies: [sidinspector, sidscope, hpgr]
title: How do you evaluate Semantic IDs before training a recommender?
short_title: Semantic ID checks before training
description: Compare coverage, collisions and behavioral neighbors in a Semantic ID mapping. Then test candidate budgets and checkpoint reuse after a catalog update.
answer: Start with the exported item codes. Check which items have a code, which items share one, and which items a short prefix puts together. Each check catches a different failure.
last_modified_at: "2026-12-27"
---
## What does a unique code guarantee?

Imagine three items with codes `12–04`, `12–09` and `71–04`. All three codes are unique. A decoder that keeps only prefix `12` can still discard the third item before comparing the final digits. If the first and third items often appear together in purchase histories, the first split deserves a closer look.

In [SIDInspector’s Musical catalog comparison](https://arxiv.org/pdf/2606.10375v2#page=3), both ReSID/GAOQ and a category-prefix control assigned collision-free codes to 23,742 items. At the first level, behavioral neighbor recall was **0.154 for ReSID/GAOQ and 0.447 for the control**. That difference describes the grouping of items. A trained model could still rank them differently.

## Which check should come first?

1. **Coverage.** Join the mapping to the eligible catalog by item ID. Count missing codes separately for new and infrequent items. Computing collisions only on mapped items can hide a coverage gap.
2. **Collisions.** Group items by the full code. When multiple items share a code, record how the decoder chooses between them. Replay the same generated codes with each rule to isolate the effect of that choice.
3. **Prefix quality.** Define neighbors from historical interactions and measure how many share a prefix at each depth. Report group sizes too. One huge group can retain many neighbors yet exceed the candidate budget.

[Run SIDInspector](/resources/#sidinspector) on the bundled mapping first. In a separate virtual environment, [run SIDScope](/resources/#sidscope) and inspect `coverage_report.csv`. The two packages share an import name.

## What changes after a catalog refresh?

Keep the old checkpoint and the same test targets. Compare item coverage under both mappings, then check whether the generator reaches each target’s code and whether the decoder returns the item within budget.

In [SIDScope’s DACT Tools example](https://arxiv.org/html/2608.18779v2), the refresh gave codes to 275 previously unmapped items. Among 584 new-item targets, Recall@20 stayed at zero with the old checkpoint and reached 12.0–12.7% after fine-tuning across three seeds. That comparison includes additional training, so it cannot isolate the effect of the new codes.

## Where does model design enter?

Once the mapping checks pass, hold it fixed and vary how the model uses history. [HPGR](/hpgr/) illustrates how session structure and selective attention affect recommendation. Its AppGallery A/B test compares complete ranking systems. It does not establish which tokenizer to choose.

For deployment examples, compare [Semantic ID architectures in RecArch](https://jdding.github.io/recarch/en/topics/semantic-id-tokenization/) and look for the point where the production system caps the candidate set.
