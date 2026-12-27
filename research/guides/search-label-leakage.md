---
layout: guide
program_id: auditable-retrieval
permalink: /research/search-label-leakage/
studies: [onsetcheck, focalswap]
title: How do you detect label leakage in search-onset prediction?
short_title: Pending search labels
description: Replay feed impressions at prediction time, track when each search label resolves, and measure how many predictions depend on pending outcomes.
answer: Give each historical label a second timestamp for when its value became knowable. At each prediction, keep the historical impression but withhold any label that had yet to resolve. Replay the evaluation on the same prediction rows.
last_modified_at: "2026-12-27"
---
## When is a negative label known?

Suppose the label is “will a search start within five minutes of this impression?” At 10:04 the model scores a new impression. These examples describe separate visits, with immediately available event logs.

| Earlier impression | Eventual outcome | Available at 10:04 |
|---|---|---|
| 09:58 | No search by 10:03 | Negative |
| 10:00 | Search at 10:03 | Positive |
| 10:01 | Search at 10:05 | Pending |
| 10:02 | No search by 10:07 | Pending |

A pending negative and a pending positive look identical at prediction time. Filling both with zero would introduce incorrect labels. With delayed logs, use the time at which the service could actually read the result. Define how simultaneous events are ordered.

## How much of the evaluation is affected?

Count pending labels over historical labels, then count prediction rows containing at least one pending label. A row with many unresolved impressions can dominate the first rate. [Run OnsetCheck](/resources/#onsetcheck) to see why two of four historical labels can correspond to two of five prediction rows.

Train and evaluate twice on matched splits, first with the recorded labels and then with only resolved labels. Keep the target and history lengths fixed. Compare both scores to a baseline that uses timing alone.

## Does a correction always change the ranking?

On dense Qilin impressions, [OnsetCheck](https://arxiv.org/abs/2612.33828v1) reports average precision of 0.571 for the neural point process with early access and 0.252 after correction. A timing baseline scored 0.302. At session starts, the retained labels had already resolved and the tested tree model gave identical scores. Repeat the audit for the exact moments when the system will predict.

## What if a search has already happened?

A feed ranker can legitimately use a completed search. To test whether that particular episode changes ranking, [try FocalSwap](/resources/#focalswap) with the same candidates and an alternative search. This [replacement test](/research/retrieval-decisions/) answers a separate question from the timing audit.
