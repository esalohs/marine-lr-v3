# Tuning plan 06

**Iteration 5 tuning accuracy:** 80.0% (104/130) — UP 0.8pp from 79.2%
**Tuning failures:** 26 / 130 (5 regressions + 21 still failing)
**Holdout accuracy:** 86.8% (33/38) — DOWN 5.3pp from 92.1%
**Holdout gap:** 7.89pp below best (94.7% at baseline); tolerance 2.0pp — BLOCKS ASYMPTOTE

Iteration 5 reverts (R1-R3) recovered the 3 targeted iter-4 regressions (a-006, a-031, x-009) and also recovered a-020, x-019, x-029 (+6 fixed). But 5 new regressions appeared (b-008, b-015, x-003, x-036, x-038) and the holdout dropped 5.3pp. The tuning-split deltas are now [-2.31, +0.77] pp, both below the 3.51pp threshold — the tuning curve has plateaued — but the holdout gap blocks the asymptote.

**Overfitting signal.** The holdout fell while the tuning split barely moved. Per protocol: revert the latest agent-layer changes first.

## Priority 1: Revert latest agent-layer change to recover holdout

**Revert 10e: Remove the cross-view example SQL added in plan 05**

The fifth cross-view example (premium + incurred by client with HAVING) did not fix its targets (x-016, a-059) and x-003 regressed. The holdout dropped 5.3pp in the same iteration. While YAML reverts R1-R3 also changed, the agent example is the most likely overfitting source (iter 2's example additions correlated with the first holdout drop). Remove it.

| Orig ID | Expected effect |
|---|---|
| holdout | Recover toward 92.1% (the level before 10e was added) |
| x-003 | May recover (was passing in iter 4 before 10e) |

## Priority 2: No new MV or agent changes

Do not add new comments, synonyms, instructions or examples in this iteration. The goal is to isolate whether removing 10e recovers the holdout. If the holdout recovers, the asymptote may be reached (tuning deltas already below threshold). If it does not recover, the YAML reverts R1-R3 are also implicated and should be re-examined.

## Deferred questions (21 still failing, unchanged from plan 05)

a-024, a-049, a-059, a-062, a-065, a-066, b-009, b-022, b-023, b-046, x-006, x-015, x-016, x-021, x-022, x-027, x-030, x-033, x-037, x-038, x-040, x-051 — these have persisted across multiple iterations. If the asymptote is reached after removing 10e, they are reported in the tuning summary as remaining failures. If not, further investigation is needed.

## Benchmark defect candidates

x-015 (needs_review in iterations 4 and 5), x-036 (needs_review in iteration 5). Report for owner inspection.

## Exhaustion records

No new step 9/10 changes in this plan (only a revert).
