# Cross-view benchmark notes (session 10c)

File: docs/tuning/benchmark/cross_view.yml. 52 questions, ids x-001 to x-052. Every question joins two or more metric views.

To run the SQL, the tokens were filled in from docs/registration/resolved_target.json: `${target_catalog}` became `crb_we_marine_uat` and `${target_schema}` became `dev_ethan_lee_published_v3`. Each statement ran read-only on SQL warehouse 5515d771ccfdc65c on 2026-12-19.

SDK: genie_ontology_modeled_knowledge_sdk `__version__` 0.1.8.

## Statement state per question (state, rows returned)

| id | state | rows |
| --- | --- | --- |
| x-001 | SUCCEEDED | 6 |
| x-002 | SUCCEEDED | 6 |
| x-003 | SUCCEEDED | 1 |
| x-004 | SUCCEEDED | 6 |
| x-005 | SUCCEEDED | 6 |
| x-006 | SUCCEEDED | 6 |
| x-007 | SUCCEEDED | 6 |
| x-008 | SUCCEEDED | 1 |
| x-009 | SUCCEEDED | 6 |
| x-010 | SUCCEEDED | 6 |
| x-011 | SUCCEEDED | 1 |
| x-012 | SUCCEEDED | 6 |
| x-013 | SUCCEEDED | 6 |
| x-014 | SUCCEEDED | 5 |
| x-015 | SUCCEEDED | 0 |
| x-016 | SUCCEEDED | 43 |
| x-017 | SUCCEEDED | 2 |
| x-018 | SUCCEEDED | 6 |
| x-019 | SUCCEEDED | 6 |
| x-020 | SUCCEEDED | 2 |
| x-021 | SUCCEEDED | 6 |
| x-022 | SUCCEEDED | 2 |
| x-023 | SUCCEEDED | 3 |
| x-024 | SUCCEEDED | 1 |
| x-025 | SUCCEEDED | 10 |
| x-026 | SUCCEEDED | 1 |
| x-027 | SUCCEEDED | 1 |
| x-028 | SUCCEEDED | 1 |
| x-029 | SUCCEEDED | 2 |
| x-030 | SUCCEEDED | 3 |
| x-031 | SUCCEEDED | 1 |
| x-032 | SUCCEEDED | 6 |
| x-033 | SUCCEEDED | 1 |
| x-034 | SUCCEEDED | 3 |
| x-035 | SUCCEEDED | 6 |
| x-036 | SUCCEEDED | 6 |
| x-037 | SUCCEEDED | 1 |
| x-038 | SUCCEEDED | 1 |
| x-039 | SUCCEEDED | 6 |
| x-040 | SUCCEEDED | 1 |
| x-041 | SUCCEEDED | 6 |
| x-042 | SUCCEEDED | 1 |
| x-043 | SUCCEEDED | 6 |
| x-044 | SUCCEEDED | 6 |
| x-045 | SUCCEEDED | 0 |
| x-046 | SUCCEEDED | 6 |
| x-047 | SUCCEEDED | 6 |
| x-048 | SUCCEEDED | 1 |
| x-049 | SUCCEEDED | 43 |
| x-050 | SUCCEEDED | 5 |
| x-051 | SUCCEEDED | 2 |
| x-052 | SUCCEEDED | 1 |

Zero-row results are expected answers:
* x-015: every client with premium has at least one claim.
* x-045: no client has claims without matching premium.

## Data behaviour worth knowing for grading
* There are no claims for underwriting year 2026 (premium 1M USD, 2 policies). Joins keep the premium side, so 2026 shows zero incurred.
* Total recoveries are 0 USD (x-011). Outstanding loss in USD is 0 for 2021 and 2022 (x-005), but GBP claims carry 20,000 of native-currency outstanding (x-034). Answers should not assume zero reserves everywhere.
* All premium is in USD. The native-currency comparison (x-030) therefore returns null premium for EUR and GBP.
* In the loss_ratio view, 2023 General Average has a null ratio.
* Client Attribution splits premium into Attributed 131M and Unattributed 5M. x-017 shows the premium and loss_ratio views agree on this split.

## benchmark.coverage on this file alone
Run against ontology-metric-views/metric_views: total 52, cross_view 52 (share 1.0).

Type mix: breakdown 11, cross_view 12, edge 7, filter 6, ratio 7, simple 1, synonym 2, time 6. Every QUESTION_TYPES type is used.

Questions per view: claims 47, loss_ratio 12, premium 49. Every measure and dimension of all three views is tagged at least once.

The only problem reported is "52 questions; need at least 100". This is a combined-set gate: 10a and 10b add the single-view files, and the gate checks all three together.
