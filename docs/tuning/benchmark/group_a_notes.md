# Benchmark group A notes (session 10a)

Date checked: 2026-12-19. Build run 355459997171461, wave 6. SDK genie_ontology_modeled_knowledge_sdk 0.1.8.

## Scope

* Group A is the first half of `ontology-metric-views/metric_views/manifest.json` by name. The manifest has 3 views, so group A takes the first 2: `mv_marine_cargo_loss_ratio_claims` and `mv_marine_cargo_loss_ratio_loss_ratio`. `mv_marine_cargo_loss_ratio_premium` is left to group B (10b). This split is an assumption.
* All questions are single-view, use id prefix `a-`, and use the `${target_catalog}.${target_schema}` tokens with `MEASURE()`. No `split` is pinned.
* Agent instructions were not read.

## Execution

Every `expected_sql` ran read-only through the Statement Execution API on warehouse `5515d771ccfdc65c`, with the tokens rendered to `crb_we_marine_uat.dev_ethan_lee_published_v3` (from `docs/registration/resolved_target.json`). Result: 68 of 68 SUCCEEDED.

| id | view | type | state | rows |
| --- | --- | --- | --- | --- |
| a-001 | claims | simple | SUCCEEDED | 1 |
| a-002 | claims | simple | SUCCEEDED | 1 |
| a-003 | claims | simple | SUCCEEDED | 1 |
| a-004 | claims | simple | SUCCEEDED | 1 |
| a-005 | claims | simple | SUCCEEDED | 1 |
| a-006 | claims | breakdown | SUCCEEDED | 5 |
| a-007 | claims | breakdown | SUCCEEDED | 5 |
| a-008 | claims | breakdown | SUCCEEDED | 2 |
| a-009 | claims | breakdown | SUCCEEDED | 3 |
| a-010 | claims | breakdown | SUCCEEDED | 2 |
| a-011 | claims | breakdown | SUCCEEDED | 2 |
| a-012 | claims | breakdown | SUCCEEDED | 3 |
| a-013 | claims | breakdown | SUCCEEDED | 10 |
| a-014 | claims | breakdown | SUCCEEDED | 1 |
| a-015 | claims | breakdown | SUCCEEDED | 5 |
| a-016 | claims | time | SUCCEEDED | 5 |
| a-017 | claims | time | SUCCEEDED | 1 |
| a-018 | claims | time | SUCCEEDED | 5 |
| a-019 | claims | time | SUCCEEDED | 1 |
| a-020 | claims | time | SUCCEEDED | 5 |
| a-021 | claims | filter | SUCCEEDED | 1 |
| a-022 | claims | filter | SUCCEEDED | 1 |
| a-023 | claims | filter | SUCCEEDED | 1 |
| a-024 | claims | filter | SUCCEEDED | 1 |
| a-025 | claims | filter | SUCCEEDED | 1 |
| a-026 | claims | filter | SUCCEEDED | 1 |
| a-027 | claims | filter | SUCCEEDED | 1 |
| a-028 | claims | filter | SUCCEEDED | 1 |
| a-029 | claims | ratio | SUCCEEDED | 5 |
| a-030 | claims | ratio | SUCCEEDED | 2 |
| a-031 | claims | ratio | SUCCEEDED | 1 |
| a-032 | claims | synonym | SUCCEEDED | 5 |
| a-033 | claims | synonym | SUCCEEDED | 1 |
| a-034 | claims | synonym | SUCCEEDED | 1 |
| a-035 | claims | synonym | SUCCEEDED | 5 |
| a-036 | claims | synonym | SUCCEEDED | 5 |
| a-037 | claims | edge | SUCCEEDED | 5 |
| a-038 | claims | edge | SUCCEEDED | 1 |
| a-039 | claims | edge | SUCCEEDED | 1 |
| a-040 | claims | edge | SUCCEEDED | 1 |
| a-041 | loss_ratio | simple | SUCCEEDED | 1 |
| a-042 | loss_ratio | simple | SUCCEEDED | 1 |
| a-043 | loss_ratio | simple | SUCCEEDED | 1 |
| a-044 | loss_ratio | simple | SUCCEEDED | 1 |
| a-045 | loss_ratio | breakdown | SUCCEEDED | 6 |
| a-046 | loss_ratio | breakdown | SUCCEEDED | 5 |
| a-047 | loss_ratio | breakdown | SUCCEEDED | 2 |
| a-048 | loss_ratio | breakdown | SUCCEEDED | 2 |
| a-049 | loss_ratio | breakdown | SUCCEEDED | 5 |
| a-050 | loss_ratio | time | SUCCEEDED | 6 |
| a-051 | loss_ratio | time | SUCCEEDED | 6 |
| a-052 | loss_ratio | time | SUCCEEDED | 6 |
| a-053 | loss_ratio | time | SUCCEEDED | 1 |
| a-054 | loss_ratio | filter | SUCCEEDED | 1 |
| a-055 | loss_ratio | filter | SUCCEEDED | 5 |
| a-056 | loss_ratio | filter | SUCCEEDED | 1 |
| a-057 | loss_ratio | filter | SUCCEEDED | 1 |
| a-058 | loss_ratio | ratio | SUCCEEDED | 6 |
| a-059 | loss_ratio | ratio | SUCCEEDED | 5 |
| a-060 | loss_ratio | ratio | SUCCEEDED | 5 |
| a-061 | loss_ratio | synonym | SUCCEEDED | 6 |
| a-062 | loss_ratio | synonym | SUCCEEDED | 5 |
| a-063 | loss_ratio | synonym | SUCCEEDED | 1 |
| a-064 | loss_ratio | synonym | SUCCEEDED | 1 |
| a-065 | loss_ratio | edge | SUCCEEDED | 1 |
| a-066 | loss_ratio | edge | SUCCEEDED | 1 |
| a-067 | loss_ratio | edge | SUCCEEDED | 6 |
| a-068 | loss_ratio | edge | SUCCEEDED | 1 |

## Coverage (group_a.yml only)

I ran `benchmark.coverage` on `docs/tuning/benchmark/group_a.yml` against the claims and loss_ratio YAMLs only, copied from `ontology-metric-views/metric_views/marine_cargo_loss_ratio/`.

* Total 68: claims 40 and loss_ratio 28. Both meet the minimum of 12 per view.
* Type mix: breakdown 15, filter 12, simple 9, synonym 9, time 9, edge 8, ratio 6.
* All 24 measures and all 21 dimensions across the two views are tagged at least once. No unknown tag names.
* Problems reported at file level are expected here, because they apply to the combined set: `68 questions; need at least 100`, `cross-view share 0.0% (0/68); need at least 25%`, and `question types not used: cross_view`. Group B (10b) and cross_view (10c) cover these at the wave 6 gate.

## Data caveats

* Underwriting year 2026 has premium but no claims in the loss_ratio view (a-066). The general average population has no premium (a-065).
* In the breakdowns by `Global Party ID` (a-015, a-049), null is a valid group for rows with no client attribution.
