# Session 16 — Wave 12: Tuning Iteration 5 (MV-First)

**Date:** 2026-12-19
**Run ID:** 355459997171461
**Branch:** development
**Mode:** edit (allow_execute, allow_deploy)
**SDK:** 0.1.8

## Outcome

Tuning iteration 5 completed. Applied tuning_plan_05.md: three YAML comment reverts (R1-R3) to undo harmful plan 04 changes, plus one new cross-view example SQL (10e). **Result: mixed.** Tuning accuracy rose 0.8pp (79.2% → 80.0%), but holdout dropped 5.3pp (92.1% → 86.8%). 6 questions fixed, 5 regressed. Holdout gap (7.89pp below best) blocks the asymptote.

| Split | After Iter 4 | After Iter 5 | Delta |
|---|---|---|---|
| Tuning | 79.2% (103/130) | 80.0% (104/130) | +0.8pp |
| Holdout | 92.1% (35/38) | 86.8% (33/38) | −5.3pp |
| **Overall** | **82.1% (138/168)** | **81.5% (137/168)** | **−0.6pp** |

Asymptote not reached: holdout accuracy is 7.89pp below its best (94.7% at baseline); tolerance 2.0pp. Tuning deltas [-2.31, +0.77] are both below the threshold (3.51pp) — the tuning curve has plateaued — but the holdout gap blocks.

## Root cause analysis

1. **Reverts R1-R3 (YAML comments):** Successfully recovered the 3 targeted iter-4 regressions (a-006, a-031, x-009) and 3 additional questions (a-020, x-019, x-029). However, 5 new regressions appeared (b-008, b-015, x-003, x-036, x-038). The simpler comments lose some steering that was helping certain questions.

2. **Fix 10e (cross-view example SQL):** Did not fix its targets (x-016, a-059). x-003 regressed (was passing after iter 4). The holdout dropped 5.3pp in the same iteration — an overfitting signal. Per protocol, plan 06 reverts 10e.

3. **Holdout drop:** The holdout fell from 92.1% to 86.8% while tuning barely moved (+0.8pp). This is the classic overfitting pattern. The latest agent-layer change (10e) is the primary suspect, since iter 2's example additions also correlated with a holdout drop. Plan 06 reverts 10e to isolate the effect.

## Changes applied (MV-first ladder order)

### Step 1: Comments (metric view) — reverts
* Revert R1: removed fix 1a sentence from claims view (**HELPFUL** for a-006 recovery, but x-038 regressed)
* Revert R2: simplified Claim Population comment on loss_ratio view (**HELPFUL** for x-009, a-031 recovery; x-051 still failing)
* Revert R3: restored original Global Party ID comment (**NEUTRAL**, a-049 still failing)

### Step 10: Agent example SQL
* Fix 10e: cross-view premium + incurred by client with HAVING (**HARMFUL**, 0 targets fixed, x-003 regressed, holdout dropped)

## Deploys
* `ontology-metric-views` bundle: mv_yaml validate rc 0, manifest unchanged, validate --strict OK, deploy dev OK.
* `register_metric_views` job 80686041812712: run 211838511533452 SUCCESS.
* `ontology-genie-agents` bundle: render --check rc 0 (3 identifiers resolve), validate_space [], validate --strict OK, deploy dev OK (1 resource changed: Genie space 01f1fbcc79921411b404524104d7076b).

## Evaluation
* Eval run: 01f1fbff058c1d8f9d7538aa8f00ae77 (started 2026-12-19T22:53:35+00:00, ~33 min)
* 2 questions flagged needs_review (x-015, x-036).
* 0 unit mismatches.

## Fixed questions (6 tuning-split)
a-006 (claims by year — R1 revert recovered view choice), a-020 (severity by year — recovered), a-031 (GA share — R2 revert removed try_divide trigger), x-009 (GA incurred vs premium — R2 revert removed ILIKE trigger), x-019 (claim count reconciliation — recovered), x-029 (policies with claims LR — recovered)

## Regressed questions (5 tuning-split)
b-008 (average cost per year — new regression), b-015 (claims by policy year — new regression), x-003 (clients with incurred > half premium — was fixed in iter 4, regressed), x-036 (non-GA loss ratio — new regression, needs_review), x-038 (loss ratio excluding 2026 — was fixed in iter 4, regressed)

## Still failing (21 tuning-split, carried from earlier iterations)
a-024, a-049, a-059, a-062, a-065, a-066, b-009, b-022, b-023, b-046, x-006, x-015, x-016, x-021, x-022, x-027, x-030, x-033, x-037, x-040, x-051

## Files changed
* `ontology-metric-views/metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_loss_ratio.yml` — R2 (Claim Population), R3 (Global Party ID)
* `ontology-metric-views/metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_claims.yml` — R1 (removed severity steering)
* `ontology-genie-agents/agents/marine_cargo_loss_ratio_agent.geniespace.json` — fix 10e (cross-view example)
* `ontology-genie-agents/.rendered/marine_cargo_loss_ratio_agent.geniespace.json` — re-rendered
* `docs/tuning/accuracy_history.json` — iteration 5 entry appended
* `docs/tuning/iterations/05.md` — created
* `docs/tuning/tuning_plan_05.md` — marked applied with outcomes
* `docs/tuning/tuning_plan_06.md` — created (revert 10e to recover holdout)

## Assets changed
* register_metric_views job 80686041812712 run 211838511533452 (SUCCESS)
* Genie space 01f1fbcc79921411b404524104d7076b (redeployed)

## Notes for session 17 (iteration 6)
* tuning_plan_06.md focuses on reverting 10e to recover the holdout. No new changes.
* The tuning curve has plateaued (deltas below threshold). If the holdout recovers after removing 10e, the asymptote should be reached.
* If the holdout does NOT recover, the YAML reverts R1-R3 are also implicated and may need to be undone (restoring iter 4's state).
* x-015 and x-036 are needs_review — benchmark defect candidates.
* 21 questions persist across iterations 1-5; they are the residual for the tuning summary.
