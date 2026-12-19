# data-pipelines: marine_lr_v3_pipeline

Declarative Automation Bundle with one Lakeflow Spark Declarative Pipeline
(resource key `de_pipeline`, name `marine_lr_v3_pipeline`; in dev it deploys as
`[dev <short user name>] marine_lr_v3_pipeline`). Built from
`docs/design/pipeline_design.md` and the Gate 1 answers in `reviews/decisions.yaml`.

* Serverless, triggered (`continuous: false`), default publishing mode.
* All datasets are SQL materialized views over Delta source tables read as tables (no Auto Loader).
* Catalog and schema names are bundle variables (`catalog`, `transform_schema`,
  `published_schema`, `source_catalog`, `source_raw_schema`, `source_published_schema`)
  plus `fx_rate_type`, passed to the SQL through the pipeline `configuration` and
  used as `${name}`. Dev values come from `docs/plans/de_sources.json`; `prd` has no
  defaults on purpose.

## Layout

| Path | Contents |
| --- | --- |
| `databricks.yml` | bundle, variables, `dev` (development mode) and `prd` targets |
| `resources/de_pipeline.pipeline.yml` | the pipeline resource |
| `transformations/transform/*.sql` | transform tables and their quarantine tables |
| `transformations/published/*.sql` | published dimension, fact and aggregate tables |

## Commands

* `databricks bundle validate --strict --target dev`
* `databricks bundle deploy --target dev`
* `databricks bundle run de_pipeline --target dev`

## Tables per layer

Transform schema (`${catalog}.${transform_schema}`):

| Table | Grain / key | Source |
| --- | --- | --- |
| `fx_rate` | currency_code, rate_type, effective_date (all rate types) | raw.fx_rates |
| `policy` | policy_id | raw.pas_policy + published.claim_policy (pas_policy_id) |
| `client` | party_id (broker offices kept, flagged) | raw.client_party |
| `claim` | claim_id | published.loss_claims + policy + client + claims_stats_claim_lines |
| `claim_financial` | loss_claims_financial_detail_id (is_current lines) | published.loss_claims_financial_detail + claim + fx_rate |
| `<table>_quarantine` (5) | rejected source rows | same as the table |

Published schema (`${catalog}.${published_schema}`):

| Table | Grain / key | Fed by |
| --- | --- | --- |
| `dim_client` | client_party_id (broker offices excluded) | client |
| `dim_policy` | policy_id | policy, claim |
| `fct_premium` | policy_id | policy, claim, fx_rate (valuation date from claim_financial) |
| `fct_claim_financial` | loss_claims_financial_detail_id | claim_financial, claim |
| `loss_ratio_by_year_client` | underwriting_year x client_party_id x population | fct_premium, fct_claim_financial |

Pipeline-private temporary views: `<table>_prepared` (one per transform table),
`claim_lines_by_claim` and `policy_client`.

## Expectations and quarantine

Each transform table reads a `<table>_prepared` view that also computes
`_failed_expectations`, the names of the drop and fail rules a row breaks (a NULL
condition counts as broken). The table applies the expectations below; the
`<table>_quarantine` table holds the prepared rows with a non-empty
`_failed_expectations`, plus `_quarantined_at`. Warn rows are kept; a fail rule
stops the update.

| Table | Rule | Condition | Action |
| --- | --- | --- | --- |
| policy | policy_id_not_null | `policy_id IS NOT NULL` | fail |
| policy | premium_present | `gross_premium IS NOT NULL AND gross_premium >= 0` | drop |
| policy | premium_not_zero | `gross_premium <> 0` | warn |
| policy | dates_ordered | `inception <= expiration` | drop |
| policy | premium_currency_present | `premium_currency_code IS NOT NULL` | drop |
| policy | claim_policy_matched | `claim_policy_id IS NOT NULL` | warn |
| policy | underwriting_year_agrees | `year(inception) = year(policy_effective_date)` | warn |
| policy | full_share | `hereto_share_pct = 100` | warn |
| client | party_id_not_null | `party_id IS NOT NULL` | fail |
| client | broker_flag_present | `is_broker_office IS NOT NULL` | drop |
| claim | claim_id_not_null | `claim_id IS NOT NULL` | fail |
| claim | policy_matched | `policy_id IS NOT NULL` | drop |
| claim | client_matched | `client_found` (left join to client found a row) | drop |
| claim | client_not_broker_office | `NOT client_is_broker_office` | drop |
| claim | accident_date_present | `accident_date IS NOT NULL` | drop |
| claim | closed_after_accident | `close_date IS NULL OR close_date >= accident_date` | warn |
| claim | accident_in_policy_period | `accident_date BETWEEN policy_inception AND policy_expiration` | warn |
| claim | source_consistent | `NOT is_inconsistent` | warn |
| claim | status_present | `claim_status_code IS NOT NULL` | warn |
| claim_financial | line_id_not_null | `loss_claims_financial_detail_id IS NOT NULL` | fail |
| claim_financial | claim_matched | `claim_found` (left join to claim found a row) | drop |
| claim_financial | currency_present | `currency_code IS NOT NULL` | drop |
| claim_financial | fx_rate_found | `fx_rate_to_usd IS NOT NULL AND fx_rate_to_usd > 0` | drop |
| claim_financial | incurred_present | `incurred_total IS NOT NULL` | drop |
| claim_financial | incurred_is_paid_plus_outstanding | `abs(incurred_total - (paid_total + outstanding_total)) <= 0.01` | warn |
| claim_financial | incurred_is_sum_of_parts | `abs(incurred_total - (incurred_claim + incurred_medical + incurred_expense)) <= 0.01` | warn |
| claim_financial | amounts_not_negative | `paid_total >= 0 AND outstanding_total >= 0 AND recovered_total >= 0` | warn |
| claim_financial | source_consistent | `NOT is_inconsistent` | warn |
| claim_financial | fx_rate_recent | `datediff(valued_as_of, fx_rate_date) <= 31` | warn |
| fx_rate | key_present | `currency_code, rate_type, effective_date IS NOT NULL` | drop |
| fx_rate | rate_positive | `rate_to_usd > 0` | drop |
| fx_rate | usd_is_one | `currency_code <> 'USD' OR rate_to_usd = 1` | warn |

Cross-table rules (client_matched, claim_matched, policy_matched) are evaluated
on flag columns from left joins, because expectations cannot hold subqueries.
The helper columns (`client_found`, `client_is_broker_office`, `policy_inception`,
`policy_expiration`, `claim_found`, `is_inconsistent`, `policy_effective_date`)
stay in the transform tables so the rules can be read off the data.

## Gate 1 answers and how they are implemented

| Decision | Answer | Implementation |
| --- | --- | --- |
| source_table_scope | 7 tables | only pas_policy, claim_policy, loss_claims, loss_claims_financial_detail, claims_stats_claim_lines, client_party, fx_rates are read |
| system_grouping | one_system | no system dimension; all rows in one population set |
| underwriting_year_basis | policy_inception_year | `policy.underwriting_year = year(pas_policy.inception)`, carried to claim and the facts |
| loss_basis | gross_headline_net_also | `gross_incurred(_usd)` and `net_incurred(_usd)` in fct_claim_financial; `gross_loss_ratio` and `net_loss_ratio` |
| recoveries_source | proceed_without | `net_incurred_total = incurred_total - recovered_total` from the source (recovered is 0, so net = gross) |
| premium_basis | gross_premium_as_recorded | `pas_policy.gross_premium` as `gross_premium` |
| adjusted_premium_source | proceed_without | no adjusted premium column |
| premium_original_currency | proceed_without | premium in `premium_currency_code` as recorded, plus `gross_premium_usd` |
| fx_rate_type | ECLIPSE | variable `fx_rate_type`; rate at the latest `effective_date <= valued_as_of` (claims) or the valuation date (premium); `fx_rate_type`, `fx_rate_date` kept |
| general_average_rule | claim_with_ga_interest_line | `claim.is_general_average` = a claims_stats_claim_lines row with `interest = 'general average'` on broker_claim_number; `population` in loss_ratio_by_year_client |
| conveyance_source | location_as_proxy | `claim.conveyance_proxy` from claim-line `location` (route value when both exist), all values in `locations` |
| conveyance_data | proceed_without | no conveyance table |
| premium_client_attribution | unattributed_client_row | policies with no claims get a null `client_party_id` in dim_policy, fct_premium and loss_ratio_by_year_client |
| client_incurred_claims_reproduced | accept | fct_claim_financial grouped by client_party_id, underwriting_year, currency_code, summing gross_incurred, paid, outstanding reproduces the control |

## Notes

* `claim_count` in fct_claim_financial is 1 on the first line of each claim; use
  `COUNT(DISTINCT claim_id)` when slicing by currency.
* `party_name` / `client_name` are sensitive: kept in the tables, never printed in docs.
* Code columns (`policy_number`, `premium_currency_code`, `risk_covered`, fx `currency_code`,
  `rate_type`) are trimmed and upper-cased.
