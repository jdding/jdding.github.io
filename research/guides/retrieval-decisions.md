---
layout: guide
demo: focalswap
program_id: auditable-retrieval
permalink: /research/retrieval-decisions/
studies: [onsetcheck, focalswap, skillresolve-bench, skillcontrast]
title: Did retrieved information change the decision?
short_title: Testing whether retrieval changes a decision
description: Test label availability, compare masking with matched replacements, and measure conflicting skills alongside recall in search and agent retrieval.
answer: Replay the same decision with one piece of evidence changed. Check what was known at the time, keep the alternatives fixed, and measure both the direction of the change and the mistakes it introduces.
last_modified_at: "2026-12-27"
---
## Could the system have known the answer?

At 10:00 a user sees a post. At 10:02 a model predicts whether they will search. At 10:05 they do. An offline table can attach that outcome to the 10:00 impression, making a future event look like historical evidence.

[OnsetCheck](/onsetcheck/) delays each label until its outcome is known. On dense Qilin impressions, average precision for the neural point process fell from 0.571 with early label access to 0.252 after the correction. The timing baseline scored 0.302. At session starts, the retained labels had already resolved and the tested tree model gave identical scores. The [study](https://arxiv.org/abs/2612.33828v1) shows why the prediction time matters.

[Run the label audit](/resources/#onsetcheck). In the example, two of four historical labels are pending, but only two of five prediction rows contain a pending label. Report both denominators.

## What would replace the retrieved evidence?

For a feed recommendation, freeze the trained scorer, user history, candidate list and target. First hide the latest search episode. Then replace it with an observed search from a similar context. Hiding asks how the scorer responds to missing information. Replacement asks whether the specific search matters relative to a plausible alternative.

[FocalSwap](/focalswap/) found no clear positive gain in reciprocal rank from the latest episode alone in the primary SESRec and UniSAR tests. For **the full search history**, the estimates changed sign across the two controls on 66,139 shared requests at three UniSAR checkpoints. [Figure 4 and Table 3](https://arxiv.org/pdf/2611.06044v3#page=7) report the comparison.

The [FocalSwap example](/resources/#focalswap) produces eight masking results and four matched replacements. Compare the four shared rows before attributing any difference to the control.

## Is retrieving the right skill enough?

Consider an agent asked to preview a document. Its top three results contain both a preview skill and a similar skill that publishes the document. Recall counts a hit. A clean hit requires the useful skill to appear **without** its conflicting sibling.

[SameCapRisk](/skillresolve-bench/) measures that exposure. [SkillContrast](/skillcontrast/) changes the passages a reranker reads so it can distinguish similar skills. With equal text budgets, it produced [54–72 more clean hits than TF-IDF](https://arxiv.org/pdf/2610.11650v1#page=3) on 1,235 benchmark requests across the tested settings.

[Score the frozen lists](/resources/#samecaprisk) before changing the retriever. To test whether cleaner lists improve actual decisions, hold the agent and task fixed and record the skill it selects in a sandbox. A list-level gain alone cannot establish that the agent takes a safer action.
