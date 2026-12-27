---
layout: guide
program_id: auditable-retrieval
permalink: /research/training-free-ai-search/
studies: [igpo-ai-search]
title: How can you improve AI search without retraining the model?
short_title: AI search without retraining
description: Test how inventory checks and revised search instructions affect the results a fixed language model returns, with a four-way replay and a bad-case audit.
answer: Keep the language model fixed. Check what the catalog can supply, replay failed requests against the same inventory, and revise the search rules that caused the failures. Test the revised rules on unseen requests.
last_modified_at: "2026-12-27"
---
## Which constraint caused the empty result?

Imagine a shopper asking for a waterproof blue jacket in size M, available today. The store has blue jackets in size L and green ones in size M. A fluent answer can easily combine attributes from different variants. Check size, color and stock on the **same purchasable variant**.

If no variant qualifies, explain the gap and ask which constraint the shopper would relax. Audit an unsupported promise separately from an honest empty result. The latter can be the correct answer.

## What would separate better instructions from fresher evidence?

I would replay four conditions on the same held-out requests, model version and catalog snapshot. This is a proposed diagnostic for a new service.

| Inventory check | Existing rules | Revised rules |
|---|---|---|
| Off | Baseline | Rules alone |
| On | Inventory alone | Both changes |

Within each row, compare the two rule sets. Within each column, measure the effect of checking inventory. If the improvement appears only in the bottom-right cell, inspect whether the new rule depends on fields the probe supplies. Record extra latency and tool calls alongside the fraction of unsupported results.

## What did the online test establish?

[IGPO’s 14-day randomized test](https://aclanthology.org/2026.emnlp-industry.7.pdf#page=7) compared 100,400 control users and 99,800 treatment users. Relative click-through rate increased by 3.17%. Across 1,000 audited queries, bad cases fell by 38.9% relative to control.

The treatment combined inventory probing with revised guidelines. The experiment estimates their joint effect. It leaves the individual contributions open, which is why the four-way replay is useful.
