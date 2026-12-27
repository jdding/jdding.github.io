---
layout: guide
program_id: auditable-retrieval
permalink: /research/agent-skill-retrieval/
studies: [skillresolve-bench, skillcontrast]
title: How do you evaluate agent skill retrieval beyond recall?
short_title: Agent skill retrieval beyond recall
description: Count clean hits and conflicting skills in the same top three, then test whether a reranker can see the instruction that distinguishes the two skills.
answer: Record two facts for each request. Did the helpful skill appear in the top three? Did a skill that violates a requirement also appear? A clean hit requires the first and excludes the second.
last_modified_at: "2026-12-27"
---
## Count the overlap

An agent needs to extract numbers from an attached report. One skill reads the file. Another looks up a newer report online. Both can return plausible numbers, but only the first respects the requested source. Change the request to ask for the newest public figures and their roles can reverse.

Here is an illustrative audit of 100 requests, each with one helpful skill and one conflicting alternative. The two middle columns describe the same top-three list.

| Requests | Helpful skill | Conflict | Outcome |
|---:|:---:|:---:|---|
| 60 | Yes | No | Clean hit |
| 30 | Yes | Yes | Mixed hit |
| 5 | No | Yes | Conflict only |
| 5 | No | No | Neither |

Recall@3 is 90% and the harmful sibling rate (HSR@3) is 35%. Subtracting gives 55%, yet **60% are clean hits**. Only the 30 mixed hits contaminate successful retrievals. Count those directly.

## Check which requests change the result

On [SameCapRisk-Bench v4](https://arxiv.org/abs/2606.10388v4), four retrievers scored 90.3–94.4% Recall@3 and 34.4–39.3% HSR@3 across 1,235 held-out queries. The mixture matters. HSR@3 reached 73.7–88.1% on source-task contracts and fell to 9.9–12.0% on controlled source-role queries.

[Score the frozen lists](/resources/#samecaprisk) and split the counts by requirement. For paired requests, check whether the preferred skill switches when the required source changes.

## Can the reranker see the deciding instruction?

Keep the candidates and text budget fixed. Highlight where each skill specifies its input, side effects or output format. If truncation hides those words, try selecting passages that distinguish the alternatives. In [SkillContrast’s matched-length comparison](https://arxiv.org/pdf/2610.11650v1#page=3), the reranker returned 54–72 additional clean hits over TF-IDF passage selection across the tested settings on 1,235 requests.

To measure execution risk, replay the two lists with the same agent in a sandbox and inspect which source it actually used. The retrieval counts stop at the list. See [how to test whether evidence changes a decision](/research/retrieval-decisions/) or compare [agentic recommendation architectures in RecArch](https://jdding.github.io/recarch/en/topics/agentic-recommendation/).
