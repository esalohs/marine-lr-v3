# Session wd6-25: pipeline converge

* Session 25, wave d6, run 998160774028158, mode converge, branch development (Git folder head 7877e85d, read-only).
* Plan: docs/plans/plans/25_pipeline_converge.md. Inputs: session 24 summary, docs/design/pipeline_design.md, data-pipelines/ bundle.
* Skill: the UC skill genie_build_session_runner could not be loaded; the workspace fallback SKILL.md was followed.

## Problems and root causes

* None. Attempt 1 completed with no errors, so no source change was needed.

## What ran

* `bundle deploy --target dev` (data-pipelines): created pipelines.de_pipeline, id `2587879d-048b-41fd-98c3-cd9bb2d7d568`, name `[dev ethan_lee] marine_lr_v3_pipeline`.
* Update `c82c8949-66c7-43d0-b201-1fe80e2280eb` started through the Pipelines API (same effect as `bundle run de_pipeline`; avoids a blocking CLI call): COMPLETED in about 81 s; 0 ERROR and 0 WARN events.
* Temporary views, `${name}` configuration substitution and expectations all resolved (the update completed and every flow reported).

## Results

* All 15 designed tables exist (10 data tables, 5 quarantine tables) with every designed column. Rows: policy 219, client 48, claim 223, claim_financial 447, fx_rate 30,312, dim_client 45, dim_policy 219, fct_premium 219, fct_claim_financial 447, loss_ratio_by_year_client 216; all quarantine tables 0 rows.
* Expectations: 32 of 32 reported, 0 failed records each, 0 dropped records on every flow; the design's count is 0 for all 32, so nothing to note for Gate 2. No expectation changed.
* No budget is set (`stability` only sets soak_minutes 0).
* Spot checks match the design: premium USD 136,000,000; gross incurred USD 25,233,969.99; native incurred/paid/outstanding 24,668,994 / 24,598,994 / 70,000 (control totals); gross loss ratio by year 2021-2025 identical to the design test query. 2026 has incurred 0 in the aggregate (design shows "none"); session 26 may check the per-row ratio there.
* Details in data-pipelines/RUN_NOTES.md.

## Checks

* bundle deploy --target dev: pass.
* pipeline update COMPLETED, no error events: pass.
* designed tables/columns/rows > 0 (quarantine excepted): pass.
* bundle validate --strict --target dev: pass.

## Files and assets

* data-pipelines/RUN_NOTES.md (new).
* Pipeline 2587879d-048b-41fd-98c3-cd9bb2d7d568 and its 15 materialized views in crb_we_marine_uat.dev_ethan_lee_transform_v3 / dev_ethan_lee_published_v3.

## Requests

* None.
