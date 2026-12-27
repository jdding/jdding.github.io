---
layout: guide
program_id: adaptive-recommendation
permalink: /research/returning-users/
studies: [deltagate, onhc]
title: How do you recommend items to returning users with no new activity?
short_title: Returning users without new activity
description: Use a top-ten reachability test to decide when to change ranking signals and when to adapt a frozen recommender after a long absence.
answer: Check whether the current signals can bring the next purchase into the top ten. If they can, test how much of the old history to retain. If they cannot, changing the weights alone will leave the item out of reach.
last_modified_at: "2026-12-27"
---
## Start with the first decision after a gap

A shopper last bought a camera a year ago. Today they open the app. The service knows how long they have been away, but has no new click to interpret. The catalog now includes accessories that did not exist a year ago.

Reconstruct the catalog at that visit. Hold out the shopper’s first purchase as the target and use only information available before the visit. Count targets missing from the candidate set separately. A ranker cannot promote an item it never sees.

## Which test should come next?

1. **Target missing from the pool?** Check eligibility, inventory and candidate generation. Stop here for that request.
2. **At least ten candidates dominate the target on every available signal?** Test a new signal or a different scoring assumption. The exact dominance rule is below.
3. **Fewer than ten?** The check leaves the outcome open. Compare a reweighted score and a frozen-model adaptation against their own baselines.

For a long history, compare [how production systems select past behavior in RecArch](https://jdding.github.io/recarch/en/topics/long-user-sequence-modeling/). Sequence length and time since the last event measure different things.

## Can any change of weights help?

[ONHC](/onhc/) scores items on three signals derived from old purchases and the current catalog. These are similarity to the shopper’s average preference, similarity to individual past purchases, and popularity. Count how many candidates match or beat the target on all three signals and beat it on at least one.

**Ten such candidates rule out a top-ten hit** for every score that increases strictly with each signal. Fewer than ten leave the question open. A single set of weights may still fail across shoppers.

In [three offline H&M windows](https://arxiv.org/abs/2612.34130v1), 91.91–93.80% of first purchases after gaps of at least a year met this exclusion condition using a fixed catalog and pre-return popularity. For those cases, I would first test an additional signal that distinguishes the target from the items ahead of it.

## When should the model trust old preferences?

[DeltaGate](/deltagate/) asks a different question. With the sequential model frozen, it learns how much weight to give each dimension of the old user representation and how much to give a shared prior. The time gap and the user representation both inform that choice.

On Amazon Video Games, for gaps over 365 days, mean Hit@10 across five seeds went from 0.025 for BERT4Rec to 0.046 with DeltaGate. The [offline comparison in Table 3](https://arxiv.org/pdf/2607.19802v1#page=6) uses a different dataset and scoring model from ONHC. It cannot tell us how many of the excluded H&M purchases DeltaGate would recover.

## Try a small check

Run the [ONHC example](/resources/#onhc) to compare gains and losses from one choice of weights. On the September example, the chosen setting gained 73 hits and lost 82. Looking only at the gains hides a net loss of nine. This example uses completed-window counts, so keep it separate from the pre-return test above.

The [DeltaGate smoke test](/resources/#deltagate) checks the frozen model and the shapes of its outputs. To measure an improvement, compare the same backbone with and without the gate on the same held-out visits, grouped by gap length.
