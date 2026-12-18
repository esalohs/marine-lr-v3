# Inputs Report: marine_lr_v3 (marine_cargo_loss_ratio)

Written by session 01 (wave d0), build run 891704270186887. SDK `genie_ontology_modeled_knowledge_sdk` 0.1.8 (wheel from the `releases/0.1.8` volume). All checks were read-only.

## Config

`sdk_config.json`: `validate_config` returned 0 errors and 0 warnings. The temporary DE config (`de_sources.json` schemas as `source_schemas`) also returned 0 errors.

| Field | Value |
|---|---|
| domain_name | marine_cargo_loss_ratio |
| target_catalog | crb_we_marine_uat |
| target_schema | published_v3 |
| source_schemas (semantic layer) | crb_we_marine_uat.dev_ethan_lee_published_v3 (pipeline output, created later) |
| source_catalog_for_reads / source_schema_for_reads | crb_we_marine_uat / dev_ethan_lee_published_v3 |
| warehouse_id | 5515d771ccfdc65c |
| max_metric_views_per_agent | 30 |
| skills | crb_we_genie_build_waves_uat.ontology_sdk_v3: ontology_agent_curation, ontology_context_extraction, ontology_deep_eda, ontology_domain_research, ontology_mv_synthesis, ontology_tuning |
| pages_domain_id | domains/e65630db-b3ed-445e-8f73-c78ba9aa8eb8 |
| sdk_distribution | wheel |

Request (`de_sources.json`): marine cargo loss ratio by underwriting year, client and conveyance, gross and net of recoveries, in original currency and USD; general average claims tracked separately.

SDK skills: all six (`ontology-domain-research`, `ontology-context-extraction`, `ontology-deep-eda`, `ontology-mv-synthesis`, `ontology-agent-curation`, `ontology-tuning`) are in this session's skill list.

## Source tables

`expand_tables` on the `de_sources.json` sources returned 12 tables. `check_access` returned no problems, and `SELECT * ... LIMIT 0` succeeded on every table for the run-as user (ethan.lee@databricks.com).

### System: Claims and policy sources (schemas `crb_we_di_uat.raw`, `crb_we_di_uat.published`)

| Table | Columns | Type | Readable |
|---|---|---|---|
| crb_we_di_uat.published.claim_policy | 8 | MATERIALIZED_VIEW (pipeline) | yes |
| crb_we_di_uat.published.claims_stats_claim_lines | 18 | MATERIALIZED_VIEW (pipeline) | yes |
| crb_we_di_uat.published.claims_stats_policy_summary | 15 | MATERIALIZED_VIEW (pipeline) | yes |
| crb_we_di_uat.published.contract_check_results | 6 | MANAGED | yes |
| crb_we_di_uat.published.loss_claims | 24 | MATERIALIZED_VIEW (pipeline) | yes |
| crb_we_di_uat.published.loss_claims_financial_detail | 28 | MATERIALIZED_VIEW (pipeline) | yes |
| crb_we_di_uat.published.report_parse_results | 5 | MANAGED | yes |
| crb_we_di_uat.published.test_results | 8 | MANAGED | yes |
| crb_we_di_uat.raw.client_party | 4 | MANAGED | yes |
| crb_we_di_uat.raw.eclipse_loss | 47 | MANAGED | yes |
| crb_we_di_uat.raw.fx_rates | 4 | MANAGED | yes |
| crb_we_di_uat.raw.pas_policy | 10 | MANAGED | yes |

## Controls

| Control | Path | Readable | Format | Notes |
|---|---|---|---|---|
| client_incurred_claims (authoritative) | /Volumes/crb_we_marine_uat/controls/reconciliation/claims/incurred_by_client/ | yes | csv | 1 file: `client_incurred_claims_2026-12-10.csv` (10,372 bytes). Header: `client_id,underwriting_year,currency_code,incurred,paid,outstanding,as_of_date`; matches the declared keys and measures (plus `as_of_date`). Native currency; as_of 2026-12-10; tolerance relative 0.001, absolute 1.0 |

## Destination

Catalog `crb_we_marine_uat`: exists. Owner is the run-as user (ethan.lee@databricks.com), so `USE CATALOG` and `CREATE SCHEMA` are held through ownership (no explicit grants listed).

| Schema | Role | Status | Tables not made by a pipeline |
|---|---|---|---|
| crb_we_marine_uat.dev_ethan_lee_transform_v3 | transform_schema | does not exist, creatable | n/a |
| crb_we_marine_uat.dev_ethan_lee_published_v3 | published_schema and semantic_schema | does not exist, creatable | n/a |
| crb_we_marine_uat.published_v3 | `sdk_config.json` target_schema (metric views) | does not exist, creatable | n/a |

Warning (not an access problem): `sdk_config.json` `target_schema` is `published_v3`, while `de_sources.json` `destination.semantic_schema` is `dev_ethan_lee_published_v3`. The plan says metric views go to `target_schema`. If the dev bundle does not map `published_v3` to the dev-prefixed schema, metric views would land in a different schema from the published tables. The owner should confirm this in `project.yaml` (then rerun `init`), or confirm it is intended.

## Supplemental inputs

None: `sdk_config.json` has no `supplemental_volume_dirs` and no `dashboard_inputs`.

## Access problems

none

## Date

2026-12-18
