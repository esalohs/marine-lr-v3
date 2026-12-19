# Session 12 — Wave 8: Tuning Iteration 1 (MV-First)

**Date:** 2026-12-19
**Run ID:** 355459997171461
**Branch:** development
**Mode:** edit (allow_execute, allow_deploy)
**SDK:** 0.1.8

## Outcome

Tuning iteration 1 completed. Applied tuning_plan_01.md (MV-first): metric view comment improvements and one agent instruction. Tuning accuracy improved from 65.4% to 80.8% (+15.4pp, 20 questions fixed). Holdout unchanged at 94.7%.

| Split | Baseline | After Iter 1 | Delta |
|---|---|---|---|
| Tuning | 65.4% (85/130) | 80.8% (105/130) | +15.4pp |
| Holdout | 94.7% (36/38) | 94.7% (36/38) | 0.0pp |
| **Overall** | **72.0% (121/168)** | **83.9% (141/168)** | **+11.9pp** |

Asymptote not reached (1 of 3 required iterations applied). Threshold: 3.46pp.

## Changes applied (MV-first ladder order)

### Step 1: Comments (metric view)
* **loss_ratio view comment**: ratio measures are fractions, use MEASURE() directly, do not recompute, do not multiply by 100; view includes all years with premium including 2026 with 0 claims.
* **claims view comment**: only years with claims appear; to combine with premium, aggregate each view separately and LEFT JOIN on the shared key (Underwriting Year, Client Party ID, etc.).
* **premium view comment**: same cross-view join guidance; start from premium side.
* **Gross Loss Ratio measure comment**: fraction (0.42 = 42%); use directly.
* **Net Loss Ratio measure comment**: fraction; use directly.
* **Claim Frequency measure comment**: rate, not percentage; use directly.
* **Claim Population dimension comment**: exact filter values, group by for population splits.

### Step 6: New dimension (metric view)
* **Inception Year** on premium view: `YEAR(policy.inception)`, verified identical to Underwriting Year on all 219 premium rows.

### Step 9: Agent instruction
* Added: "For top-N or largest/biggest/most questions, order by the measure descending and use LIMIT N; do not use RANK() or other window functions, which return extra rows on ties."
* Exhaustion record: 8 questions classified as query-generation pattern, steps 1-8 inapplicable.

## Deploys
* `ontology-metric-views` bundle: validate --strict OK, deploy dev OK (source-linked, 0 files uploaded).
* `register_metric_views` job 80686041812712: run 683857186016837 SUCCESS.
* `ontology-genie-agents` bundle: validate --strict OK, deploy dev OK (1 resource changed: Genie space 01f1fbcc79921411b404524104d7076b).
* Render --check: rc 0, 3 identifiers resolve.

## Evaluation
* Eval run: 01f1fbda0e401551b9cddd22daa4a9d9 (started 2026-12-19T18:28:58Z, ~31 min)
* 2 questions flagged needs_review (x-015, x-043).
* 0 unit mismatches.

## Remaining failures (25 tuning-split)

| Category | Count | Key IDs |
|---|---|---|
| Cross-view join | 10 | x-027, x-022, x-013, x-021, x-029, x-033, x-006, x-016, x-012, x-043 |
| Wrong view/measure | 5 | a-006, a-020, b-009, b-010, x-037 |
| Extra/missing columns | 5 | a-068, b-022, b-034, b-042, x-038 |
| Ordering/interpretation | 3 | b-041, b-038, a-062 |
| Needs review | 2 | x-015, x-043 |

Note: some questions appear in two categories (x-043 is both cross-view and needs_review).

## Regressions
* a-006 and a-020: previously passing, now failing with EXTRA_ROWS. Likely caused by view comment mentioning "2026 with 0 claims" — Genie may now include an extra row or column. Classified as wrong-view in plan_02.
* No other regressions detected (all 20 newly passing questions were baseline failures).

## Files changed
* `ontology-metric-views/metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_loss_ratio.yml` — comments updated
* `ontology-metric-views/metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_claims.yml` — comment updated
* `ontology-metric-views/metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_premium.yml` — comment updated, Inception Year dimension added
* `ontology-genie-agents/agents/marine_cargo_loss_ratio_agent.geniespace.json` — top-N instruction added
* `ontology-genie-agents/.rendered/marine_cargo_loss_ratio_agent.geniespace.json` — re-rendered
* `docs/tuning/accuracy_history.json` — iteration 1 entry appended
* `docs/tuning/iterations/01.md` — created
* `docs/tuning/tuning_plan_01.md` — marked applied with outcomes
* `docs/tuning/tuning_plan_02.md` — created

## Assets changed
* register_metric_views job 80686041812712 run 683857186016837 (SUCCESS)
* Genie space 01f1fbcc79921411b404524104d7076b (redeployed)

## Notes for session 13 (iteration 2)
* The existing agent instruction "always recompute ratios... using MEASURE()" conflicts with the new measure comments. Plan_02 fix 9b proposes revising it.
* 2 regressions (a-006, a-020) should be investigated — may need a more precise view comment.
* Cross-view example SQL (plan_02 fix 10a/10b) will be the first step-10 changes; exhaustion records are in the plan.
