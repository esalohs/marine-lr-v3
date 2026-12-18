# Proposed Source Scope: marine_lr_v3 (marine_cargo_loss_ratio)

Written by session 20 (wave d1), build run 9015116680431. Read-only SQL on serverless (`information_schema.tables` / `columns`, `COUNT(*)`, `COUNT(DISTINCT ...)`, null counts, `MIN`/`MAX` of date columns, `GROUP BY` counts on low-cardinality code columns). No row-level values from sensitive columns (names, descriptions, claim numbers) are shown.

Request (`docs/plans/de_sources.json`): marine cargo loss ratio by underwriting year, client and conveyance, gross and net of recoveries, in original currency and USD; general average claims tracked separately.

`reviews/decisions.yaml` does not exist yet, so no `source_table_scope` answer is pinned; every table below is a proposal for Gate 1.

Tables come from `docs/inputs_report.md` (12 tables). Pipeline-internal tables in `crb_we_di_uat.published` (5 `__materialization_mat_*` tables backing the materialized views) were skipped as the plan requires; they are not in the inputs report.

Column legend: `rows` = `COUNT(*)` today; `keys` = columns (or column sets) that are unique and non-null over all rows, as queried; `last modified` = `information_schema.tables.last_altered`.

## System: Claims and policy sources (`crb_we_di_uat.raw`, `crb_we_di_uat.published`)

| table | layer | rows | keys | recommended | reason |
|---|---|---|---|---|---|
| crb_we_di_uat.published.claim_policy | published (MV) | 219 | `claim_policy_id`, `claim_policy_key`, `pas_policy_id`, `policy_number` (each unique) | include | Policy bridge: maps `loss_claims.claim_policy_id` to `pas_policy_id` / `policy_number` and carries policy effective dates (underwriting year); includes nil-claim policy years |
| crb_we_di_uat.published.claims_stats_claim_lines | published (MV) | 449 | (`broker_claim_number`, `interest`, `kind`, `currency_code`) | include | Only structured source of the `interest` split (`cargo`, `expenses`, `general average`) needed to track general average separately; native-currency settled/outstanding lines. Overlaps `loss_claims_financial_detail` (same claims, different grain): use for the GA split, not as a second measure source |
| crb_we_di_uat.published.claims_stats_policy_summary | published (MV) | 219 | `policy_number` | exclude | Pre-computed report output (policy grain, USD only, ECLIPSE rate, single valuation date 2026-12-10) including `loss_ratio`; duplicates measures the pipeline will derive from the detail tables. Keep as a cross-check for reconciliation, not as a source |
| crb_we_di_uat.published.contract_check_results | published (managed) | 54 | (`run_id`, `table_name`, `check_name`) | exclude | Upstream pipeline QA evidence (contract checks); no business measures or dimensions |
| crb_we_di_uat.published.loss_claims | published (MV) | 223 | `claim_id`, `claim_key`, `loss_id`, `carrier_claim_number`, `broker_claim_number` (each unique) | include | Claim grain fact/dimension: `client_party_id` (insured client), `claim_policy_id`, accident/close dates, status, coverage; joins financials to policy and client |
| crb_we_di_uat.published.loss_claims_financial_detail | published (MV) | 447 | `loss_claims_financial_detail_id`, `loss_claims_financial_detail_key`, `claim_movement_settlement_id`, `claim_party_role_relationship_id` (each unique) | include | Native-currency incurred/paid/outstanding/recovered (claim, medical, expense, total) per claim + participation + currency: core measures for gross and net of recoveries in original currency |
| crb_we_di_uat.published.report_parse_results | published (managed) | 4 | `scenario`, `input_hash` (each unique) | exclude | Cached `ai_parse_document` results for upstream test reports; not business data |
| crb_we_di_uat.published.test_results | published (managed) | 2007 | (`run_id`, `scenario`, `check_name`) | exclude | Upstream test/fixture evidence; not business data |
| crb_we_di_uat.raw.client_party | raw | 48 | `party_id` (`global_party_id` 47 distinct, not unique) | include | Client dimension for `loss_claims.client_party_id`; `is_broker_office` (3 true, 45 false) lets the pipeline keep insured clients and drop broker offices. No curated duplicate exists |
| crb_we_di_uat.raw.eclipse_loss | raw | 4553 | `LossId`, `LossKey` (each unique; movement grain: 447 distinct `CarrierClaimNumber`) | exclude | Raw Eclipse movement history; the published `loss_claims` and `loss_claims_financial_detail` are the curated layer with the needed columns (prefer most curated). Flagged duplicate across layers. See open questions 3 and 6 (participation type and GA text exist only here) |
| crb_we_di_uat.raw.fx_rates | raw | 30312 | (`currency_code`, `rate_type`, `effective_date`) | include | Only source for USD conversion: 3 currencies (USD, GBP, EUR) x 4 rate types (ECLIPSE, CLOSE, CRRNT, AVG), daily 2020-01-01 to 2026-11-30 |
| crb_we_di_uat.raw.pas_policy | raw | 219 | `policy_id`, `policy_number` (each unique) | include | Only source of `gross_premium` (loss ratio denominator), inception/expiration (underwriting year), client and insured names, `hereto_share_pct`. No curated table carries premium in original form |

Summary: 7 include, 5 exclude.

### Profiling detail (from queries)

| table | columns | last modified | date columns: range |
|---|---|---|---|
| published.claim_policy | 8 | 2026-12-10 21:16 | policy_effective_date 2021-01-01..2026-01-01; policy_expiration_date 2021-12-31..2026-12-31; etl_updated_date 2026-12-10 (single value) |
| published.claims_stats_claim_lines | 18 | 2026-12-10 21:16 | policy_inception 2021-01-01..2025-01-01; policy_expiration 2021-12-31..2025-12-31; loss_date 2021-02-15..2025-02-15 |
| published.claims_stats_policy_summary | 15 | 2026-12-10 21:16 | policy_inception 2021-01-01..2026-01-01; valuation_date 2026-12-10 (single value) |
| published.contract_check_results | 6 | 2026-12-11 17:53 | checked_at 2026-12-10 (single value) |
| published.loss_claims | 24 | 2026-12-10 21:16 | accident_date 2021-02-15..2025-02-15; close_date 2021-05-15..2026-01-15 |
| published.loss_claims_financial_detail | 28 | 2026-12-10 21:16 | valued_as_of 2026-12-10 (single value); `is_current` true on all 447 rows |
| published.report_parse_results | 5 | 2026-12-11 00:52 | parsed_at 2026-12-10 |
| published.test_results | 8 | 2026-12-11 17:53 | tested_at 2026-12-10 |
| raw.client_party | 4 | 2026-12-11 00:52 | none |
| raw.eclipse_loss | 47 | 2026-12-10 22:03 | PolicyInception 2021-01-01..2025-01-01; IncidentDate 2021-02-15..2025-02-15; MovementDate 2021-03-01..2026-01-15; IncidentEndDate, CATStartdate, CATEnddate all null |
| raw.fx_rates | 4 | 2026-12-10 22:03 | effective_date 2020-01-01..2026-11-30 |
| raw.pas_policy | 10 | 2026-12-10 22:03 | inception 2021-01-01..2026-01-01; expiration 2021-12-31..2026-12-31 |

All table comments say "Synthetic test data. DRAFT, pending Eclipse/data-team confirmation of the documented rules."

Cardinality notes (queried): `loss_claims` has 223 claims over 209 distinct `claim_policy_id` and 43 distinct `client_party_id`; `loss_claims_financial_detail` has 223 distinct `claim_id` and 224 distinct (`claim_id`, `currency_code`) pairs, so at least one claim has amounts in two currencies; `claim_policy` / `pas_policy` have 219 policies, 209 of them with at least one `loss_claims` row; the 10 nil-claim policies by effective year are 2021: 1, 2022: 2, 2023: 2, 2024: 1, 2025: 2, 2026: 2 (both 2026 policies have no claims).

## Open questions

1. **Conveyance**: no table has a conveyance column (sea, air, road, rail, vessel). `pas_policy.risk_covered` has one value (`CARGO INTERNATIONAL`), `eclipse_loss.RiskCode` has one distinct value, `ClaimType` / `ClassOfBusiness` / `coverage_type` are single-valued (Cargo / Marine Cargo), and no row of `eclipse_loss` description or location text matches conveyance terms. Where should conveyance come from?
2. **Recoveries**: `loss_claims_financial_detail.recovered_total` sums to 0.00 (incurred_total 24,668,994.00), and `eclipse_loss` RecoverySalvage + RecoverySubrogation + RecoveryIndemnity sums to 0. "Net of recoveries" will equal gross on this data unless another source exists.
3. **General average**: there is no structured GA flag in the claim or financial tables. `claims_stats_claim_lines.interest = 'general average'` has 1 line; `eclipse_loss.ClaimDescription` mentions general average on 14 movement rows across 2 claims (`ClaimType` is always `Cargo`). Confirm the GA rule (interest line, description text, or a new attribute).
4. **Premium currency**: `pas_policy.currency_code` is `USD` on all 219 policies, so loss ratio in original currency has a USD-only denominator. Is premium in original currency available elsewhere?
5. **FX rate type**: `fx_rates` has ECLIPSE, CLOSE, CRRNT and AVG. `claims_stats_policy_summary` uses ECLIPSE on/before valuation. Confirm the rate type and date rule for USD conversion.
6. **Participation**: `eclipse_loss.ParticipationType` (UW 2280, Consortium 1141, Pool 1132 rows) exists only in the excluded raw table; `loss_claims_financial_detail` is at participation grain but has no participation-type column. If loss ratio must be split or filtered by participation, include `eclipse_loss` too.
7. **Underwriting year**: no explicit underwriting-year column; propose deriving it from policy inception (`pas_policy.inception` / `claim_policy.policy_effective_date`). The control `client_incurred_claims` is keyed on `underwriting_year`, so session 21 / Gate 1 should confirm the same derivation.
