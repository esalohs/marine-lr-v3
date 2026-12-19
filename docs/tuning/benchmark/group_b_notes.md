# Benchmark notes: view group B (session 10b)

Build run 355459997171461, wave 6. Date checked: 2026-12-19.

## Views in group B

`manifest.json` lists 3 metric views by name. Group B is the second half, taken as `manifest[n//2:]` (2 of 3), so the middle view is covered by group B whichever way session 10a rounds:

* `mv_marine_cargo_loss_ratio_loss_ratio`: 24 questions (b-001 to b-024)
* `mv_marine_cargo_loss_ratio_premium`: 24 questions (b-025 to b-048)

If 10a also covers `mv_marine_cargo_loss_ratio_loss_ratio`, that view just gets more questions. Ids do not overlap because they use different prefixes (`a-`, `b-`).

## expected_sql runs

Each `expected_sql` was rendered (`${target_catalog}` = `crb_we_marine_uat`, `${target_schema}` = `dev_ethan_lee_published_v3`, from `docs/registration/resolved_target.json`). It was then run read-only through the Statement Execution API on warehouse `5515d771ccfdc65c`. The SQL was read back from the committed file for this run. Result: 48 of 48 SUCCEEDED.

| id | state | statement_id | rows |
|---|---|---|---|
| b-001 | SUCCEEDED | 01f1fbce-7434-1669-add8-2ed0b8c374bd | 1 |
| b-002 | SUCCEEDED | 01f1fbce-749e-1781-99e1-f4e8b3b617e5 | 6 |
| b-003 | SUCCEEDED | 01f1fbce-74f0-1ef7-93c4-9cabb9d51689 | 10 |
| b-004 | SUCCEEDED | 01f1fbce-753f-150c-87ef-d76563bde003 | 1 |
| b-005 | SUCCEEDED | 01f1fbce-7595-1364-b584-fb83af83fd3a | 1 |
| b-006 | SUCCEEDED | 01f1fbce-7630-14e7-91ca-29cd672e9283 | 1 |
| b-007 | SUCCEEDED | 01f1fbce-76aa-1fc4-aa51-33192556776d | 6 |
| b-008 | SUCCEEDED | 01f1fbce-76f8-1f88-97d6-5542cefa4e06 | 6 |
| b-009 | SUCCEEDED | 01f1fbce-774b-1c50-9ce9-ba8b03c85b37 | 2 |
| b-010 | SUCCEEDED | 01f1fbce-77c0-1c0c-949e-711835f89dc1 | 1 |
| b-011 | SUCCEEDED | 01f1fbce-7828-1983-81f0-363dfd4b6fdb | 1 |
| b-012 | SUCCEEDED | 01f1fbce-7887-1a61-806d-2811837fed3c | 1 |
| b-013 | SUCCEEDED | 01f1fbce-78d8-10af-8cf1-db72735d6815 | 2 |
| b-014 | SUCCEEDED | 01f1fbce-7933-1afe-8e18-262fe3ab00c1 | 1 |
| b-015 | SUCCEEDED | 01f1fbce-7988-1a76-b191-c6117a547765 | 6 |
| b-016 | SUCCEEDED | 01f1fbce-7a00-1d3b-b773-8d45cbdc5bba | 5 |
| b-017 | SUCCEEDED | 01f1fbce-7a4f-15f1-a6d3-23a2fee50c76 | 10 |
| b-018 | SUCCEEDED | 01f1fbce-7a99-176d-b155-38d39ffd66f4 | 1 |
| b-019 | SUCCEEDED | 01f1fbce-7b12-1b4c-9b46-4761c0fcd93d | 6 |
| b-020 | SUCCEEDED | 01f1fbce-7b82-123a-8a4a-c312bafd05cb | 1 |
| b-021 | SUCCEEDED | 01f1fbce-7bd7-1f6e-8dc7-1eb381058eda | 1 |
| b-022 | SUCCEEDED | 01f1fbce-7c27-1100-be80-7c0599bb35b8 | 2 |
| b-023 | SUCCEEDED | 01f1fbce-7c76-1c81-9646-ae549ab406d3 | 2 |
| b-024 | SUCCEEDED | 01f1fbce-7cc4-1880-ae14-58ac38bde180 | 6 |
| b-025 | SUCCEEDED | 01f1fbce-7d48-1106-9463-ba33e6c77c4d | 1 |
| b-026 | SUCCEEDED | 01f1fbce-7d9a-11e5-9f73-ade53694f98a | 1 |
| b-027 | SUCCEEDED | 01f1fbce-7e02-1d9d-8b1c-f78b4e7c124a | 1 |
| b-028 | SUCCEEDED | 01f1fbce-7e54-1581-b642-5a3a26b3b56b | 6 |
| b-029 | SUCCEEDED | 01f1fbce-7ea8-12fe-820c-65940594ce67 | 1 |
| b-030 | SUCCEEDED | 01f1fbce-7ef6-1760-bf75-218f44c08635 | 1 |
| b-031 | SUCCEEDED | 01f1fbce-7f49-12bf-ba62-c8bd8d6f609d | 1 |
| b-032 | SUCCEEDED | 01f1fbce-7fb4-112d-9a89-85425245ea4d | 6 |
| b-033 | SUCCEEDED | 01f1fbce-800b-120f-817f-2197aea27126 | 1 |
| b-034 | SUCCEEDED | 01f1fbce-805a-1738-8001-1850010e547b | 5 |
| b-035 | SUCCEEDED | 01f1fbce-80a9-1ad4-ad44-e4f00516cfda | 5 |
| b-036 | SUCCEEDED | 01f1fbce-80f4-1837-99da-6a4452faa770 | 1 |
| b-037 | SUCCEEDED | 01f1fbce-8147-17a5-84b5-f043d3415fed | 1 |
| b-038 | SUCCEEDED | 01f1fbce-8191-14af-9bc7-244e8646ca4b | 1 |
| b-039 | SUCCEEDED | 01f1fbce-81de-1c82-8767-0010bead13c1 | 1 |
| b-040 | SUCCEEDED | 01f1fbce-8230-1d09-9a28-dd06f9ffc720 | 10 |
| b-041 | SUCCEEDED | 01f1fbce-827d-1e53-b842-bdf388d2544b | 10 |
| b-042 | SUCCEEDED | 01f1fbce-82cb-1a4e-a46f-2e82777e08b5 | 10 |
| b-043 | SUCCEEDED | 01f1fbce-8316-18be-8853-86e53fb2ce45 | 6 |
| b-044 | SUCCEEDED | 01f1fbce-8364-1419-8574-8e2c0e4e88f0 | 1 |
| b-045 | SUCCEEDED | 01f1fbce-83c8-1565-ab1c-437049f925a0 | 1 |
| b-046 | SUCCEEDED | 01f1fbce-841e-13de-88bc-4a4912edf6ab | 1 |
| b-047 | SUCCEEDED | 01f1fbce-846f-1995-90be-aef91f5ece82 | 1 |
| b-048 | SUCCEEDED | 01f1fbce-84d2-14a9-a34d-c2ab079eb479 | 6 |

## Coverage on this file only

Installed SDK wheel 0.1.8: `benchmark.load_questions(group_b.yml)` and `benchmark.coverage(questions, [loss_ratio.yml, premium.yml])`.

* 48 questions; per view: loss_ratio 24, premium 24 (minimum 12 each).
* Every measure (13) and dimension (18) of the two views is tagged at least once.
* Type mix: breakdown 9, edge 6, filter 7, ratio 7, simple 7, synonym 5, time 7.
* This file on its own still has the problems the combined set must fix: "48 questions; need at least 100", "cross-view share 0.0%" and "question types not used: cross_view". These problems are expected: the wave gate checks the combined set (group_a + group_b + cross_view). The claims view and cross-view questions come from sessions 10a and 10c.

## Data notes for reviewers

* The general average population has no premium, so its loss ratio is null (b-010). Underwriting year 2026 has premium and no claims, so its loss ratio is 0 (b-011, b-044).
* All premium is in USD with one risk covered (`CARGO INTERNATIONAL`) and a single valuation date (2026-12-10), so the b-029, b-030, b-038 and b-045 answers are single-row.
* b-047 (missing inception date) returns 0. It tests null handling.
