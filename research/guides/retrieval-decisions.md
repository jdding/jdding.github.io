---
layout: guide
program_id: auditable-retrieval
permalink: /research/retrieval-decisions/
studies: [onsetcheck, focalswap, skillresolve-bench, skillcontrast]
title: How do you test whether retrieval changes recommendations and agent decisions?
short_title: Testing whether retrieval changes a decision
description: Test label availability, compare masking with matched replacements, and measure conflicting skills alongside recall in search and agent retrieval.
answer: Replay the same decision with one piece of evidence changed. Check what was known at the time, keep the alternatives fixed, and measure both the direction of the change and the mistakes it introduces.
last_modified_at: "2026-12-27"
---
## Which comparison answers your question?

| Question | Change | Hold fixed |
|---|---|---|
| Was information available? | Hide pending labels | Prediction times |
| Did this search matter? | Replace the episode | Scorer and candidates |
| Did the agent choose correctly? | Vary the skill list | Task and agent |

A shopper can trigger two separate predictions. Before the search, a model estimates whether one is about to start. Afterwards, a ranker decides which items to show. The very same search can leak the answer into the first test and be legitimate evidence in the second.

## Could the system have known the answer?

[Audit label timing](/research/search-label-leakage/) before comparing models. A historical impression may precede a prediction even when its outcome arrives later. [Run the label audit](/resources/#onsetcheck) and count how many predictions used unresolved outcomes.

## What would replace the retrieved evidence?

For a feed recommendation, freeze the trained scorer, user history, candidate list and target. First hide the latest search episode. Then replace it with an observed search from a similar context. Hiding asks how the scorer responds to missing information. Replacement asks whether the specific search matters relative to a plausible alternative.

[FocalSwap](/focalswap/) found no clear positive gain in reciprocal rank from the latest episode alone in the primary SESRec and UniSAR tests. For **the full search history**, the estimates changed sign across the two controls on 66,139 shared requests at three UniSAR checkpoints. [Figure 4 and Table 3](https://arxiv.org/pdf/2611.06044v3#page=7) report the comparison.

The [FocalSwap example](/resources/#focalswap) produces eight masking results and four matched replacements. Compare the four shared rows before attributing any difference to the control.

## Is retrieving the right skill enough?

Consider an agent asked to preview a document. Its top three results contain both a preview skill and a similar skill that publishes the document. Recall counts a hit. A clean hit requires the useful skill to appear **without** its conflicting sibling.

[Score the frozen lists](/resources/#samecaprisk) before changing the retriever. [Count the overlap between hits and conflicts](/research/agent-skill-retrieval/) to see which cases a passage selector such as SkillContrast could improve. Then replay the lists with the same agent in a sandbox and record its choice. A cleaner list can still lead to the same action.
