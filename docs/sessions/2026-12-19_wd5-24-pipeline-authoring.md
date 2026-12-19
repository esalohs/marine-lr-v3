# Session wd5-24: pipeline authoring

* Session 24, wave d5, run 998160774028158, mode edit, branch development (head 2dbcfb7d, read-only).
* Plan: docs/plans/24_pipeline_authoring.md. Inputs: docs/design/pipeline_design.md, reviews/decisions.yaml, docs/plans/de_sources.json, source table schemas (readTable), docs/data_profiles/claims_stats_claim_lines.md.
* Skill: UC skill genie_build_session_runner could not be loaded; the workspace fallback SKILL.md was followed.

## Problems and root causes

* None blocking. `data-pipelines/` did not exist; this session creates it.

## Changes

* New bundle `data-pipelines/` (name `marine_lr_v3-data-pipelines`) with one pipeline: resource key `de_pipeline`, name `marine_lr_v3_pipeline` (dev: `[dev ethan_lee] marine_lr_v3_pipeline`), serverless, triggered, catalog `${var.catalog}`, default schema `${var.transform_schema}`.
* Variables: catalog, transform_schema, published_schema, source_catalog, source_raw_schema, source_published_schema, fx_rate_type (default ECLIPSE); dev values from de_sources.json, schemas built from `dev_${workspace.current_user.short_name}_..._v3`. prd target has no values.
* SQL materialized views: transform fx_rate, policy, client, claim, claim_financial, each with `<table>_quarantine` (`_failed_expectations`, `_quarantined_at`); published dim_client, dim_policy, fct_premium, fct_claim_financial, loss_ratio_by_year_client.
* All 32 design expectations implemented with their design actions (fail / drop / warn).
* README.md documents tables per layer, every expectation and each Gate 1 answer.

## Decisions and assumptions

* Quarantine uses a `<table>_prepared` temporary view computing the names of broken drop/fail rules (NULL condition counts as broken); the table applies the expectations, the quarantine selects rows with a non-empty array.
* Cross-table rules use left-join flag columns (`client_found`, `claim_found`, `client_is_broker_office`); helper columns stay in the transform tables.
* conveyance_proxy: when a claim has two locations, the value containing ' to ' (the route) is chosen; all values in `locations`.
* Premium USD conversion uses the ECLIPSE rate at the latest effective_date on or before max(claim_financial.valued_as_of); the design lists policy, claim and fx_rate as inputs, so reading claim_financial for the date is an addition.
* Unattributed premium: null client_party_id (per design), no dim_client row.
* fct_claim_financial.claim_count is 1 on the first line per claim; metric views should use COUNT(DISTINCT claim_id).
* Dedup to one row per key via QUALIFY row_number().
* A gitignored `data-pipelines/.databricks/bundle/dev/variable-overrides.json` holds the dev destination values (same as databricks.yml).

## Checks

* `bundle validate --strict --target dev` in data-pipelines: pass (Validation OK, run twice).
* Resolved config (`bundle validate --output json`): name `[dev ethan_lee] marine_lr_v3_pipeline`, catalog crb_we_marine_uat, schema dev_ethan_lee_transform_v3, serverless, continuous false, configuration values correct: pass.
* SQL not executed (no deploy or run in this session; session 25 runs it): skipped.

## Files

* data-pipelines/databricks.yml, .gitignore, README.md, resources/de_pipeline.pipeline.yml
* data-pipelines/transformations/transform/{fx_rate,policy,client,claim,claim_financial}.sql
* data-pipelines/transformations/published/{dim_client,dim_policy,fct_premium,fct_claim_financial,loss_ratio_by_year_client}.sql
* data-pipelines/.databricks/bundle/dev/variable-overrides.json (gitignored)

## Requests

* Session 25: deploy and run; check that `${name}` configuration substitution, temporary views and expectations resolve, and that quarantine counts match the expectation drop metrics.
