# Session 13 — Wave 9: Tuning Iteration 2 (MV-First)

**Date:** 2026-12-19
**Run ID:** 355459997171461
**Branch:** development
**Mode:** edit (allow_execute, allow_deploy)
**SDK:** 0.1.8

## Outcome

Tuning iteration 2 completed. Applied tuning_plan_02.md: MV comment refinements, agent instruction changes, and 2 cross-view example SQLs. **Result: net regression.** Tuning accuracy dropped from 80.8% to 70.8% (-10.0pp). Holdout dropped from 94.7% to 89.5% (-5.3pp). 9 questions fixed, 22 regressed.

| Split | After Iter 1 | After Iter 2 | Delta |
|---|---|---|---|
| Tuning | 80.8% (105/130) | 70.8% (92/130) | -10.0pp |
| Holdout | 94.7% (36/38) | 89.5% (34/38) | -5.3pp |
| **Overall** | **83.9% (141/168)** | **75.0% (126/168)** | **-8.9pp** |

Asymptote not reached (2 of 3 required iterations applied). Threshold: 3.99pp.

## Root cause analysis

Four changes from plan 02 caused the regressions:

1. **View steering comments on loss_ratio and claims views** (8 regressions): Telling Genie to use the claims view for "claims-only questions" caused it to pick the wrong view for questions where the loss_ratio view is correct (it has all years including 2026). Questions b-008, b-015, b-023, a-024, a-040, x-003, x-024, x-040 regressed.

2. **ILIKE warning on Claim Population** (5 regressions): Despite saying "never ILIKE", mentioning it explicitly caused Genie to use `ILIKE '%general average%'` more often (matches both populations). Questions a-031, a-037, a-065, x-009, x-051 regressed.

3. **"Return only columns" instruction** (4 regressions): Expected answers include building-block columns alongside ratios; stripping them caused mismatches. Questions a-059, a-066 and partially a-065, x-051 regressed.

4. **Removing "never recompute ratios" instruction** (5 regressions): Cross-view queries that relied on loss_ratio view pre-computed ratios broke. Questions x-004, x-005, x-007, x-011, x-035 regressed.

## Changes applied (MV-first ladder order)

### Step 1: Comments (metric view)
* loss_ratio view comment: added claims-only steering and population split guidance (**harmful**)
* claims view comment: added steering to loss_ratio for premium questions (**harmful**)
* premium Valuation Date comment: show premium alongside (**helpful**, fixed b-038)
* Net Loss Ratio comment: return only ratios and difference when asked (**helpful**, fixed a-068)
* Claim Population comment: ILIKE warning (**harmful**)
* GA/non-GA measure comments on claims view: redirect to loss_ratio (**neutral/harmful**)

### Step 9: Agent instructions
* Revised top-N instruction: 'largest' means by measure (**helpful**, fixed b-041)
* Removed "never recompute ratios" sentence (**harmful**, 5 regressions)
* Added "return only columns asked for" (**harmful**, 4 regressions)

### Step 10: Example SQL
* Cross-view premium + paid/outstanding by year (**helpful**, fixed x-013)
* Cross-view open claims vs policies by client (**neutral**)

## Deploys
* `ontology-metric-views` bundle: validate --strict OK, deploy dev OK.
* `register_metric_views` job 80686041812712: run 212485525589374 SUCCESS.
* `ontology-genie-agents` bundle: validate --strict OK, deploy dev OK (1 resource changed: Genie space 01f1fbcc79921411b404524104d7076b).
* Render --check: rc 0, 3 identifiers resolve.

## Evaluation
* Eval run: 01f1fbe1473217abae28d5477b3d3bd1 (started 2026-12-19T19:20:40+00:00, ~31 min)
* 2 questions flagged needs_review (x-015, x-043).
* 0 unit mismatches.

## Fixed questions (9 tuning-split)
a-006, a-020, a-068, b-009, b-034, b-038, b-041, b-042, x-013

## Regressed questions (22 tuning-split)
a-024, a-031, a-037, a-040, a-059, a-065, a-066, b-008, b-015, b-023, x-003, x-004, x-005, x-007, x-009, x-011, x-019, x-024, x-030, x-035, x-040, x-051

## Still failing (16 tuning-split)
a-049, a-062, b-010, b-022, x-006, x-012, x-015, x-016, x-021, x-022, x-027, x-029, x-033, x-037, x-038, x-043

## Files changed
* `ontology-metric-views/metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_loss_ratio.yml` — comments updated
* `ontology-metric-views/metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_claims.yml` — comment updated
* `ontology-metric-views/metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_premium.yml` — Valuation Date comment updated
* `ontology-genie-agents/agents/marine_cargo_loss_ratio_agent.geniespace.json` — instructions revised, 2 example SQL added
* `ontology-genie-agents/.rendered/marine_cargo_loss_ratio_agent.geniespace.json` — re-rendered
* `docs/tuning/accuracy_history.json` — iteration 2 entry appended
* `docs/tuning/iterations/02.md` — created
* `docs/tuning/tuning_plan_02.md` — marked applied with outcomes
* `docs/tuning/tuning_plan_03.md` — created (reverts + fresh triage)

## Assets changed
* register_metric_views job 80686041812712 run 212485525589374 (SUCCESS)
* Genie space 01f1fbcc79921411b404524104d7076b (redeployed)

## Notes for session 14 (iteration 3)
* tuning_plan_03.md prescribes reverting 4 harmful changes (R1-R5) while keeping 5 helpful ones. This should recover the 22 regressions.
* After reverts, the 16 still-failing questions (mostly cross-view) need fresh triage with more example SQL or targeted MV changes.
* x-015 and x-043 remain needs_review — benchmark defect candidates for the owner.
