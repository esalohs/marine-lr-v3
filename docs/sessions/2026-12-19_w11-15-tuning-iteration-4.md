# Session 15 — Wave 11: Tuning Iteration 4 (MV-First)

**Date:** 2026-12-19
**Run ID:** 355459997171461
**Branch:** development
**Mode:** edit (allow_execute, allow_deploy)
**SDK:** 0.1.8

## Outcome

Tuning iteration 4 completed. Applied tuning_plan_04.md: comment fixes on claims view (1a), loss_ratio Claim Population (1b/1c), loss_ratio Global Party ID (1d), plus agent instruction 9a (CASE comparison) and two new cross-view example SQLs (10c, 10d). **Result: net regression.** Tuning accuracy dropped from 81.5% to 79.2% (−2.3pp). Holdout held steady at 92.1% (35/38). 5 questions fixed, 8 regressed.

| Split | After Iter 3 | After Iter 4 | Delta |
|---|---|---|---|
| Tuning | 81.5% (106/130) | 79.2% (103/130) | −2.3pp |
| Holdout | 92.1% (35/38) | 92.1% (35/38) | 0pp |
| **Overall** | **83.9% (141/168)** | **82.1% (138/168)** | **−1.8pp** |

Asymptote not reached: last 2 deltas [+10.77, −2.31] pp; threshold 3.56pp (max(1.0pp, 1 SE = 3.56pp)). Holdout gap 2.63pp (tolerance 2.0pp — slightly over, stable).

## Root cause analysis

The comment changes (fixes 1a, 1b) repeated the failure pattern from iteration 2: explicit mention of concepts in comments triggers Genie to use those concepts inappropriately.

1. **Fix 1a (claims view severity steering):** Adding "For average claim severity by underwriting year, use the loss ratio view (it includes years with 0 claims)" over-steered. a-006 ("show gross incurred and claims by year") picked the loss_ratio view instead of the claims view, introducing 2026 (0 claims) in the result.

2. **Fix 1b (Claim Population GA/null text):** Mentioning "General Average population carries no premium, so its Gross Loss Ratio and Net Loss Ratio are null" triggered two failure modes:
   - x-009 used ILIKE on Claim Population (the same paradoxical effect seen in iter 2 with ILIKE warnings)
   - a-031, x-051 used `try_divide(100 * ...)` multiplying ratios by 100

3. **Fixes 10c and 10d (cross-view examples):** These were effective. The premium + frequency/share example (10c) fixed x-012 and x-043. The by-currency example (10d) contributed to fixing x-003. x-038 also fixed (possibly from the cumulative instruction changes).

4. **Fix 9a (CASE comparison instruction):** Did not fix b-022 but caused no regressions. The instruction is clean; the question may need a more specific example.

5. **Fix 1d (Global Party ID):** Did not fix a-049. Neutral impact.

## Changes applied (MV-first ladder order)

### Step 1: Comments (metric view)
* Fix 1a: claims view comment — added severity steering sentence (**HARMFUL**, caused a-006 regression)
* Fix 1b/1c: loss_ratio Claim Population comment — added GA/null/split guidance (**HARMFUL**, caused x-009, a-031, x-051 regressions)
* Fix 1d: loss_ratio Global Party ID comment — added display guidance (**NEUTRAL**, a-049 not fixed)

### Step 9: Agent instruction
* Fix 9a: CASE expression for "the rest" comparisons (**NEUTRAL**, b-022 not fixed, no regressions)

### Step 10: Agent example SQL
* Fix 10c: cross-view premium + frequency/share by year (**HELPFUL**, fixed x-012, x-043)
* Fix 10d: cross-view premium + incurred by native currency (**HELPFUL**, fixed x-003)

## Deploys
* `ontology-metric-views` bundle: mv_yaml validate rc 0, validate --strict OK, deploy dev OK.
* `register_metric_views` job 80686041812712: run 489003531965180 SUCCESS.
* `ontology-genie-agents` bundle: render --check rc 0 (3 identifiers resolve), validate_space [], validate --strict OK, deploy dev OK (1 resource changed: Genie space 01f1fbcc79921411b404524104d7076b).

## Evaluation
* Eval run: 01f1fbf79a1214efa2cc1be4c652a723 (started 2026-12-19T22:00:28+00:00, ~33 min)
* 1 question flagged needs_review (x-015).
* 0 unit mismatches.

## Fixed questions (5 tuning-split)
x-002 (loss ratio reconciliation), x-003 (clients with incurred > half premium), x-012 (share of policies with claims by year), x-038 (loss ratio excluding 2026), x-043 (frequency vs share of policies with claims by year)

## Regressed questions (8 tuning-split)
a-006 (claims by year → picked loss_ratio view), a-031 (GA share → try_divide 100x), a-066 (2026 LR → extra columns), b-023 (severity change → try_divide 100x), b-046 (premium share → window function), x-009 (GA incurred vs premium → ILIKE), x-029 (policies with claims LR → policy-level join), x-051 (GA vs non-GA premium share → try_divide 100x)

## Still failing (19 tuning-split, carried from earlier iterations)
a-020, a-024, a-049, a-059, a-062, a-065, b-009, b-022, x-006, x-015, x-016, x-019, x-021, x-022, x-027, x-030, x-033, x-037, x-040

## Files changed
* `ontology-metric-views/metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_loss_ratio.yml` — fix 1b/1c (Claim Population), fix 1d (Global Party ID)
* `ontology-metric-views/metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_claims.yml` — fix 1a (severity steering)
* `ontology-genie-agents/agents/marine_cargo_loss_ratio_agent.geniespace.json` — fix 9a (CASE instruction), fixes 10c, 10d (cross-view examples)
* `ontology-genie-agents/.rendered/marine_cargo_loss_ratio_agent.geniespace.json` — re-rendered
* `docs/tuning/accuracy_history.json` — iteration 4 entry appended
* `docs/tuning/iterations/04.md` — created
* `docs/tuning/tuning_plan_04.md` — marked applied with outcomes
* `docs/tuning/tuning_plan_05.md` — created (reverts R1-R3, one new cross-view example 10e)

## Assets changed
* register_metric_views job 80686041812712 run 489003531965180 (SUCCESS)
* Genie space 01f1fbcc79921411b404524104d7076b (redeployed)

## Notes for session 16 (iteration 5)
* tuning_plan_05.md focuses on reverting the harmful plan 04 comment changes (R1-R3) while keeping the helpful examples (10c, 10d) and instruction (9a). One new cross-view example (10e) for the premium + incurred by client pattern.
* The pattern is clear: explicit mention of business concepts in comments backfires. Minimal, negative-phrased comments work better.
* 8 regressions should largely recover from the reverts. 11 cross-view questions remain the largest group.
* x-015 is needs_review — benchmark defect candidate.
* Holdout gap is 2.63pp (over the 2.0pp tolerance but stable at 92.1%). If it drops, consider reverting agent-layer changes.
