---
layout: guide
program_id: adaptive-recommendation
permalink: /research/popularity-bias/
studies: [tois-popularity-bias, task-dependency-graphs]
title: How do you diagnose popularity bias in a recommender?
short_title: Popularity bias in ranking
description: Separate candidate coverage, ranking bias and sparse conversion feedback. Compare two ranking objectives on datasets where their ordering reverses.
answer: Trace items from eligibility through retrieval, exposure and response. Group them by popularity measured before the test period. Find the first stage where less popular items disappear, then compare interventions at that stage.
last_modified_at: "2026-12-27"
---
## Where do less popular items disappear?

Suppose a shop stocks 1,000 niche titles. Only 100 enter a candidate pool and ten reach the first page. Counting ten impressions alone cannot tell you whether readers prefer bestsellers. For each held-out purchase, check three things in order.

1. Was the book available and eligible when the request arrived?
2. If eligible, did retrieval include it in the candidate pool?
3. If retrieved, did it reach the visible positions?

Report both end-to-end recall and recall conditional on retrieval. Keep the pool fixed for a ranker comparison. Logged purchases reflect what readers had a chance to see, so these counts locate a loss without identifying the underlying preference.

## Does correcting the loss help everywhere?

[Mult-BiW](/tois-popularity-bias/) learns representations before gradually increasing the correction for popularity bias. In the [matrix factorization comparison, Table 3](https://arxiv.org/pdf/2609.35041v1#page=13), it had the highest mean Recall@10 on five of six datasets over five runs. These two rows show why the sixth matters.

| Dataset | Mult-BiW | CPR |
|---|---:|---:|
| Amazon Books | **0.0807** | 0.0637 |
| Google Local | 0.1441 | **0.1471** |

The ordering reverses. Neither overall mean shows which popularity groups gained. For a new catalog, freeze popularity bands before evaluation and report gains and losses for each band alongside the aggregate.

## Could the missing signal come from another task?

An item may get frequent clicks but few purchases. Cross popularity bands with the amount of conversion feedback and compare a conversion-only model against a joint click and conversion model on the same exposures. If degradation follows sparse conversions even for popular items, investigate how the tasks share information.

[Personalized task dependency graphs](https://doi.org/10.1145/3799682.3839876) model those interactions. That study addresses signal erosion across tasks. To establish a reduction in popularity bias, measure the exposure and ranking changes by popularity group separately.
