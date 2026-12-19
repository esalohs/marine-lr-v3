# Session 14 — Wave 10: Tuning Iteration 3 (MV-First)

**Date:** 2026-12-19
**Run ID:** 355459997171461
**Branch:** development
**Mode:** edit (allow_execute, allow_deploy)
**SDK:** 0.1.8

## Outcome

Tuning iteration 3 completed. Applied tuning_plan_03.md: reverted 4 harmful changes from plan 02 while keeping 5 helpful ones. **Result: net recovery.** Tuning accuracy recovered from 70.8% to 81.5% (+10.8pp), surpassing the pre-regression level of 80.8% by 0.7pp. Holdout recovered from 89.5% to 92.1% (+2.6pp). 17 questions fixed, 3 regressed.

| Split | After Iter 2 | After Iter 3 | Delta | vs Iter 1 |
|---|---|---|---|---|
| Tuning | 70.8% (92/130) | 81.5% (106/130) | +10.8pp | +0.8pp |
| Holdout | 89.5% (34/38) | 92.1% (35/38) | +2.6pp | -2.6pp |
| **Overall** | **75.0% (126/168)** | **83.9% (141/168)** | **+8.9pp** | **+0.0pp** |

Asymptote not reached: last 2 deltas [-10.0, +10.8] pp; threshold 3.4pp (max(1.0pp, 1 SE = 3.4pp)). Holdout gap 2.6pp (tolerance 2.0pp — slightly over but trending back).

## Root cause analysis

The reverts were effective. The 4 harmful plan 02 changes had a compounding negative effect that the reverts largely unwound:

1. **R1 (loss_ratio view steering):** Removing the claims-only steering recovered most of the 8 targeted regressions. The simplified comment ("use it for any question that groups claims, premium, loss ratios or frequency by year, client or population") is cleaner and less likely to cause view confusion.

2. **R2 (claims view steering):** Restoring the original claims view comment reinforced R1. However, two questions that plan 02 had fixed (a-020 severity by year, b-009 population split) re-regressed because they relied on the now-reverted steering.

3. **R3 (ILIKE warning):** Removing the explicit "never ILIKE" mention fixed 5 regressions and also fixed b-010 (which had been stuck since iteration 1). This confirms the paradoxical effect: mentioning ILIKE caused Genie to use it.

4. **R4 + R5 (agent instructions):** Removing "return only columns" recovered 1 question; restoring "never recompute ratios" recovered 5 questions. The net effect of the agent instruction changes was strongly positive.

## Changes applied (MV-first ladder order)

### Step 1: Comments (metric view) — reverts
* R1: loss_ratio view comment — removed claims-only steering, replaced with general guidance (**helpful**, recovered 6+ regressions)
* R2: claims view comment — restored original "for claim counts or severity by year use the loss ratio view"; removed GA measure redirect comments (**helpful**, 2 re-regressions: a-020, b-009)
* R3: Claim Population comment — removed explicit ILIKE warning (**helpful**, recovered 5 regressions + fixed b-010)

### Step 9: Agent instructions — reverts
* R4: removed "return only columns asked for" (**helpful**, recovered a-066)
* R5: restored "Never sum or average the per-row ratio columns" (**helpful**, recovered 5 regressions)

## Deploys
* `ontology-metric-views` bundle: mv_yaml validate rc 0, validate --strict OK, deploy dev OK.
* `register_metric_views` job 80686041812712: run 134578399761055 SUCCESS.
* `ontology-genie-agents` bundle: render --check rc 0 (3 identifiers resolve), validate_space [], validate --strict OK, deploy dev OK (1 resource changed: Genie space 01f1fbcc79921411b404524104d7076b).

## Evaluation
* Eval run: 01f1fbf0a0371633b6f71cb521b16c1f (started 2026-12-19T21:10:12+00:00, ~31 min)
* 3 questions flagged needs_review (x-002, x-015, x-043).
* 0 unit mismatches.

## Fixed questions (17 tuning-split)
**Recovered regressions (15):** a-031, a-037, a-040, a-066, b-008, b-015, b-023, x-004, x-005, x-007, x-009, x-011, x-024, x-035, x-051
**Fixed from still-failing (2):** b-010, x-029

## Regressed questions (3 tuning-split)
a-020 (severity by year picks claims view), b-009 (population split picks claims view filtered measures), x-002 (new: loss ratio reconciliation, needs_review)

## Still failing (21 tuning-split, carried from earlier iterations)
a-024, a-049, a-059, a-062, a-065, b-022, x-003, x-006, x-012, x-015, x-016, x-019, x-021, x-022, x-027, x-030, x-033, x-037, x-038, x-040, x-043

## Files changed
* `ontology-metric-views/metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_loss_ratio.yml` — R1 (view comment simplified), R3 (ILIKE warning removed from Claim Population)
* `ontology-metric-views/metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_claims.yml` — R2 (view comment restored, GA measure comments simplified)
* `ontology-genie-agents/agents/marine_cargo_loss_ratio_agent.geniespace.json` — R4 (removed 'return only columns'), R5 (restored 'never recompute ratios')
* `ontology-genie-agents/.rendered/marine_cargo_loss_ratio_agent.geniespace.json` — re-rendered
* `docs/tuning/accuracy_history.json` — iteration 3 entry appended
* `docs/tuning/iterations/03.md` — created
* `docs/tuning/tuning_plan_03.md` — marked applied with outcomes
* `docs/tuning/tuning_plan_04.md` — created (comment fixes, cross-view examples, comparison instruction)

## Assets changed
* register_metric_views job 80686041812712 run 134578399761055 (SUCCESS)
* Genie space 01f1fbcc79921411b404524104d7076b (redeployed)

## Notes for session 15 (iteration 4)
* tuning_plan_04.md focuses on the 24 remaining failures: comment fixes for 3 re-regressions, 2 new cross-view example SQLs, 1 comparison instruction for b-022.
* The largest group remains cross-view joins (13 questions). The two existing examples helped some; two more targeted examples may fix a larger share.
* x-002, x-015, x-043 are needs_review — benchmark defect candidates for the owner.
* Holdout gap is 2.6pp (over the 2.0pp tolerance). If it widens further, consider reverting agent-layer changes.
