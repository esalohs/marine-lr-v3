# Pipeline design: marine_lr_v3 (marine_cargo_loss_ratio)

Written by session 23 (wave d3), build run 259842305386747, 2026-12-18. This is Gate 1 round 1 (`reviews/gate1-design/round-1/`), so no earlier answers apply and `reviews/decisions.yaml` does not exist yet. Nothing below is built until Gate 1 is signed off. Every count comes from read-only SQL on serverless against the current data. All source tables say they hold synthetic test data.

Request (`docs/plans/de_sources.json`): marine cargo loss ratio by underwriting year, client and conveyance, gross and net of recoveries, in original currency and USD, with general average (GA) claims tracked separately.

Destination (`de_sources.json` `destination`): catalog `crb_we_marine_uat`, transform schema `dev_ethan_lee_transform_v3`, published schema `dev_ethan_lee_published_v3` (the metric views read from the published schema).

Inputs: `docs/scope/proposed_scope.md` (session 20: 7 tables included, 5 excluded), `docs/data_profiles/` and `docs/data_profiles/joins.json` (session 04: 8 within-system joins, all with 0 orphans), `docs/joins/` (session 22: no cross-system joins, because only one system is declared), `docs/reconciliation/controls/client_incurred_claims.md` (session 21).

## Source tables used

| Source | Rows | Used for |
|---|---|---|
| `crb_we_di_uat.raw.pas_policy` | 219 | the only source of premium (`gross_premium`, USD) and of policy inception and expiry |
| `crb_we_di_uat.published.claim_policy` | 219 | the claim-side policy bridge (`claim_policy_id` to `pas_policy_id` and `policy_number`) |
| `crb_we_di_uat.published.loss_claims` | 223 | claim grain: client (`client_party_id`), policy, dates, status |
| `crb_we_di_uat.published.loss_claims_financial_detail` | 447 | native-currency incurred, paid, outstanding and recovered amounts |
| `crb_we_di_uat.published.claims_stats_claim_lines` | 449 | the GA flag (`interest`) and the only conveyance candidate (`location`). Not summed as a measure |
| `crb_we_di_uat.raw.client_party` | 48 | client dimension; `is_broker_office` separates broker offices from clients |
| `crb_we_di_uat.raw.fx_rates` | 30,312 | converting to USD |

## Shared rules

* **Underwriting year** = `year(pas_policy.inception)`. This equals `year(claim_policy.policy_effective_date)` on all 219 policies (0 mismatches), and it is the rule that reproduces the control's `underwriting_year`. The choice is `underwriting_year_basis`.
* **Valuation date** = `loss_claims_financial_detail.valued_as_of`. It has one value (2026-12-10) on all 447 rows, the same as the control's `as_of`.
* **USD conversion** = native amount x `rate_to_usd` from `fx_rates` where `rate_type = 'ECLIPSE'`, using the latest `effective_date` on or before the valuation date. This is the as-of join session 04 measured (many_to_one, 0 orphans), and it is the rule in the existing `claims_stats_policy_summary` (`fx_rate_type` = ECLIPSE). Rates end on 2026-11-30, so every row uses the 2026-11-30 rate today: EUR 1.09, GBP 1.27, USD 1.00. The choice is `fx_rate_type`.
* **Gross incurred** = `incurred_total`. **Net incurred** = `incurred_total - recovered_total`. `recovered_total` is 0.00 on all 447 rows today, so net = gross (see the data gap `recoveries_source`).
* **General average flag** (claim level) = the claim has at least one `claims_stats_claim_lines` row with `interest = 'general average'`, joined on `broker_claim_number`. Today that is 1 line on 1 claim. The choice is `general_average_rule`.
* **Conveyance** = no source has a conveyance column. The only candidate is `claims_stats_claim_lines.location`, which has 2 values: a route (225 lines, 112 claims) and a terminal (224 lines, 112 claims). One claim has both. The design carries `location` as `conveyance_proxy` only if Gate 1 chooses that (`conveyance_source`).
* **Clients**: `loss_claims.client_party_id` joined to `client_party.party_id`. No claim has a broker office as its client (0 of 223).

## Transform tables (`crb_we_marine_uat.dev_ethan_lee_transform_v3`)

Each table rejects rows that fail a `drop` expectation into `<table>_quarantine` in the same schema. Each quarantine row has the source columns plus `_failed_expectations` (array of names) and `_quarantined_at`. `warn` rows are kept and counted. A `fail` expectation stops the update. The "Fails today" column is the number of source rows that fail the condition now, from the test queries in the round README (`#data-quality-budget`).

### policy

* Sources: `raw.pas_policy` joined one-to-one to `published.claim_policy` (`claim_policy.pas_policy_id = pas_policy.policy_id`; also `policy_number` = `policy_number`; both one_to_one with 0 orphans).
* Grain: one row per policy. Key: `policy_id`. Carries `claim_policy_id`, `policy_number`, `inception`, `expiration`, `underwriting_year`, `gross_premium`, `premium_currency_code`, `hereto_share_pct`, `risk_covered`.
* Cleaning: trim the code columns and make them upper case. The client and insured name columns are not carried; the client comes from `client_party`.
* Dedup: none needed (`policy_id` and `policy_number` are unique, 0 nulls). The pipeline still keeps one row per `policy_id`.
* Matching: `claim_policy` on `pas_policy_id` (0 orphans either way); `claim_policy_id` is null for no policy today.

| Expectation | Condition | Action | Fails today |
|---|---|---|---|
| policy_id_not_null | `policy_id IS NOT NULL` | fail | 0 |
| premium_present | `gross_premium IS NOT NULL AND gross_premium >= 0` | drop | 0 |
| premium_not_zero | `gross_premium <> 0` | warn | 0 |
| dates_ordered | `inception <= expiration` | drop | 0 |
| premium_currency_present | `premium_currency_code IS NOT NULL` | drop | 0 |
| claim_policy_matched | `claim_policy_id IS NOT NULL` | warn | 0 |
| underwriting_year_agrees | `year(inception) = year(policy_effective_date)` | warn | 0 |
| full_share | `hereto_share_pct = 100` | warn | 0 |

Quarantine: `policy_quarantine`.

### client

* Source: `raw.client_party`. Grain: one row per party. Key: `party_id`. Carries `party_id`, `global_party_id`, `is_broker_office`, and `party_name` (needed to label clients; the profile marks it as sensitive, so it is kept in the table but never printed in docs).
* Cleaning: trim `party_name`.
* Dedup: none needed (`party_id` unique). `global_party_id` has 47 distinct values over 48 rows, so it is not a key and is not used to join.
* Broker offices (3 of 48) stay in the table with `is_broker_office = true`. The published client dimension keeps clients only.

| Expectation | Condition | Action | Fails today |
|---|---|---|---|
| party_id_not_null | `party_id IS NOT NULL` | fail | 0 |
| broker_flag_present | `is_broker_office IS NOT NULL` | drop | 0 |

Quarantine: `client_quarantine`.

### claim

* Sources: `published.loss_claims`, matched to `transform.policy` on `claim_policy_id` (many_to_one, 0 orphans) and to `transform.client` on `client_party_id = party_id` (many_to_one, 0 orphans), and enriched with the GA flag and conveyance proxy from `published.claims_stats_claim_lines` on `broker_claim_number` (many_to_one, 0 orphans; all 223 claims have lines).
* Grain: one row per claim. Key: `claim_id`. Carries `claim_id`, `broker_claim_number`, `carrier_claim_number`, `policy_id`, `underwriting_year`, `client_party_id`, `accident_date`, `close_date`, `claim_status_code`, `coverage_type`, `is_general_average`, `conveyance_proxy` (if chosen; when a claim has both locations the pipeline keeps both in `locations` and sets `conveyance_proxy` to the route value). Free-text columns (description, claimant name, litigation description) are not carried.
* Dedup: none needed (`claim_id` unique, 0 nulls); the pipeline keeps one row per `claim_id`.

| Expectation | Condition | Action | Fails today |
|---|---|---|---|
| claim_id_not_null | `claim_id IS NOT NULL` | fail | 0 |
| policy_matched | `policy_id IS NOT NULL` | drop | 0 |
| client_matched | `client_party_id` found in `client` | drop | 0 |
| client_not_broker_office | `NOT is_broker_office` | drop | 0 |
| accident_date_present | `accident_date IS NOT NULL` | drop | 0 |
| closed_after_accident | `close_date IS NULL OR close_date >= accident_date` | warn | 0 |
| accident_in_policy_period | `accident_date BETWEEN inception AND expiration` | warn | 0 |
| source_consistent | `NOT is_inconsistent` | warn | 0 |
| status_present | `claim_status_code IS NOT NULL` | warn | 0 |

Quarantine: `claim_quarantine`.

### claim_financial

* Sources: `published.loss_claims_financial_detail` where `is_current` (all 447 rows today), matched to `transform.claim` on `claim_id` (many_to_one, 0 orphans) and to `transform.fx_rate` on `currency_code` as of `valued_as_of` (0 orphans).
* Grain: one row per claim financial line (claim x participation x currency). Key: `loss_claims_financial_detail_id`. Carries `claim_id`, `claim_party_role_relationship_id`, `currency_code`, `valued_as_of`, the incurred, paid, outstanding and recovered amounts (total, claim, medical, expense), `net_incurred_total` = `incurred_total - recovered_total`, `fx_rate_to_usd`, `fx_rate_date`, and the `_usd` version of each total.
* Dedup: keep `is_current` rows only, one row per `loss_claims_financial_detail_id` (unique today).

| Expectation | Condition | Action | Fails today |
|---|---|---|---|
| line_id_not_null | `loss_claims_financial_detail_id IS NOT NULL` | fail | 0 |
| claim_matched | `claim_id` found in `claim` | drop | 0 |
| currency_present | `currency_code IS NOT NULL` | drop | 0 |
| fx_rate_found | `fx_rate_to_usd IS NOT NULL AND fx_rate_to_usd > 0` | drop | 0 |
| incurred_present | `incurred_total IS NOT NULL` | drop | 0 |
| incurred_is_paid_plus_outstanding | `abs(incurred_total - (paid_total + outstanding_total)) <= 0.01` | warn | 0 |
| incurred_is_sum_of_parts | `abs(incurred_total - (incurred_claim + incurred_medical + incurred_expense)) <= 0.01` | warn | 0 |
| amounts_not_negative | `paid_total >= 0 AND outstanding_total >= 0 AND recovered_total >= 0` | warn | 0 |
| source_consistent | `NOT is_inconsistent` | warn | 0 |
| fx_rate_recent | `datediff(valued_as_of, fx_rate_date) <= 31` | warn | 0 (the gap is 10 days today) |

Quarantine: `claim_financial_quarantine`.

### fx_rate

* Source: `raw.fx_rates`. Grain: one row per currency x rate type x effective date. Key: (`currency_code`, `rate_type`, `effective_date`), unique today (0 duplicates). All four rate types are kept so the Gate 1 choice can be changed without a new source; the joins use the chosen type.

| Expectation | Condition | Action | Fails today |
|---|---|---|---|
| key_present | `currency_code IS NOT NULL AND rate_type IS NOT NULL AND effective_date IS NOT NULL` | drop | 0 |
| rate_positive | `rate_to_usd > 0` | drop | 0 |
| usd_is_one | `currency_code <> 'USD' OR rate_to_usd = 1` | warn | 0 |

Quarantine: `fx_rate_quarantine`.

### Not used as a transform input

* `claims_stats_claim_lines` amounts (`settled`, `outstanding`) are not summed. They hold the same money as `loss_claims_financial_detail` at a different grain: 224 claim x currency pairs, each equal within 1.00, total 24,668,994 in both. Summing both would double count.
* The excluded tables (session 20): `claims_stats_policy_summary` (kept only as a cross-check; see below), `contract_check_results`, `report_parse_results`, `test_results`, `raw.eclipse_loss`.

## Published tables (`crb_we_marine_uat.dev_ethan_lee_published_v3`)

### dim_client

* Grain: one row per client (not a broker office). Key: `client_party_id`.
* Dimensions: `client_party_id`, `client_name`, `global_party_id`.
* Fed by: `transform.client` (`NOT is_broker_office`).

### dim_policy

* Grain: one row per policy. Key: `policy_id`.
* Dimensions: `policy_number`, `underwriting_year`, `inception`, `expiration`, `premium_currency_code`, `risk_covered`, `client_party_id` (from the policy's claims; null for policies with no claims, see `premium_client_attribution`), `has_claims`.
* Fed by: `transform.policy`, `transform.claim`.

### fct_premium

* Grain: one row per policy. Key: `policy_id`.
* Measures: `gross_premium` (original currency, USD today), `gross_premium_usd`, and `policy_count`.
* Dimensions: `underwriting_year`, `client_party_id`, `premium_currency_code`.
* Fed by: `transform.policy`, `transform.claim` (client), `transform.fx_rate` (premium conversion; all policies are USD today, rate 1).

### fct_claim_financial

* Grain: one row per claim financial line (claim x participation x currency). Key: `loss_claims_financial_detail_id`.
* Measures (original currency and `_usd`): `gross_incurred`, `net_incurred`, `paid`, `outstanding`, `recovered`; plus `claim_count` as a distinct count of `claim_id`.
* Dimensions: `claim_id`, `policy_id`, `underwriting_year`, `client_party_id`, `currency_code`, `is_general_average`, `conveyance_proxy`, `claim_status_code`, `accident_date`, `valued_as_of`, `fx_rate_type`, `fx_rate_date`.
* Fed by: `transform.claim_financial`, `transform.claim`.

### loss_ratio_by_year_client

* Grain: underwriting year x client x population (`general_average` or `non_general_average`). Key: (`underwriting_year`, `client_party_id`, `population`).
* Measures: `gross_incurred_usd`, `net_incurred_usd`, `gross_premium_usd`, `gross_loss_ratio` = `gross_incurred_usd / gross_premium_usd`, `net_loss_ratio`, `claim_count`, `policy_count`.
* Premium is counted once per policy, in the `non_general_average` row (premium is not split by population). Ratios are only additive through their numerator and denominator; the metric views recompute them.
* Fed by: `fct_premium`, `fct_claim_financial`.

Original-currency loss ratio is not published as a ratio: premium is USD only, so a EUR or GBP numerator has no same-currency denominator (data gap `premium_original_currency`). Original-currency incurred is published.

## Authoritative controls

### client_incurred_claims

* Control: `/Volumes/crb_we_marine_uat/controls/reconciliation/claims/incurred_by_client/`, 220 rows, keys (`client_id`, `underwriting_year`, `currency_code`), measures incurred, paid, outstanding in native currency, as of 2026-12-10, tolerance relative 0.001 or absolute 1.0.
* Rule that reproduces it: from `fct_claim_financial`, group by `client_party_id`, `underwriting_year`, `currency_code` and sum `gross_incurred`, `paid` and `outstanding` in original currency. The test query used the same rule on the sources: `loss_claims` joined to `claim_policy` (`year(policy_effective_date)`) and to `loss_claims_financial_detail` (`is_current`).
* Result of the test query (this session):

| | Control | Test query | Within tolerance |
|---|---|---|---|
| Key combinations | 220 | 220 (220 matched) | yes |
| incurred | 24,668,994 | 24,668,994.00 | 220 of 220 rows |
| paid | 24,598,994 | 24,598,994.00 | 220 of 220 rows |
| outstanding | 70,000 | 70,000.00 | 220 of 220 rows |
| Largest incurred difference on a row | | 0.0 | |

* **Within tolerance: yes**, exactly. Gate 2 checks the same rule on the built `fct_claim_financial`.

### Cross-check (not a control)

`published.claims_stats_policy_summary` (excluded as a source) totals 25,233,969.99 USD incurred and 136,000,000 USD premium over 219 policies with rate type ECLIPSE. The design's rules give the same totals: 25,233,969.99 USD incurred (EUR 1,225,526 to 1,335,823.34; GBP 1,683,995 to 2,138,673.65; USD 21,759,473) and 136,000,000 premium.

## Loss ratio with the recommended choices (test query)

Gross incurred USD (ECLIPSE, 2026-11-30 rate) over gross premium, by underwriting year:

| Underwriting year | Policies | Gross premium USD | Gross incurred USD | Gross loss ratio |
|---|---|---|---|---|
| 2021 | 42 | 45,500,000 | 21,085,658.35 | 0.4634 |
| 2022 | 43 | 22,000,000 | 770,771.35 | 0.0350 |
| 2023 | 44 | 22,500,000 | 1,057,959.44 | 0.0470 |
| 2024 | 44 | 22,500,000 | 1,468,494.77 | 0.0653 |
| 2025 | 44 | 22,500,000 | 851,086.08 | 0.0378 |
| 2026 | 2 | 1,000,000 | none | none |

Net loss ratio equals gross today (recoveries are 0).

## Open choices and gaps (answered at Gate 1)

See `reviews/gate1-design/round-1/questions.yaml`: source table scope, system grouping, underwriting year basis, loss basis, premium basis, FX rate type, GA rule, conveyance source, client attribution of premium, and the data gaps for recoveries, conveyance, adjusted premium and original-currency premium.
