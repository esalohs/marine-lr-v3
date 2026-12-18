# Gate 1 (design), round 1: marine_lr_v3

Written by session 23 (wave d3), build run 259842305386747, 2026-12-18. This is the first round: there are no earlier answers and `reviews/decisions.yaml` does not exist yet.

Please answer every question in [questions.yaml](questions.yaml) (each answer starts as `null`), fill in `sign_off`, then commit, push and run `wtw-agentic-de continue`. `approve: true` starts building the pipeline (wave d4). `approve: false` runs another design round with your answers.

The full design is in [docs/design/pipeline_design.md](../../../docs/design/pipeline_design.md). Every number below comes from read-only SQL on the current data (serverless, this session). The source tables say they hold synthetic test data. Values from name and description columns are not shown.

## Summary

* The request: marine cargo loss ratio by underwriting year, client and conveyance, gross and net of recoveries, in original currency and USD, with general average (GA) claims tracked separately.
* The design uses 7 source tables and builds 5 transform tables (policy, client, claim, claim_financial, fx_rate, each with a quarantine table) and 5 published tables (dim_client, dim_policy, fct_premium, fct_claim_financial, loss_ratio_by_year_client).
* The authoritative control `client_incurred_claims` is reproduced exactly: 220 of 220 rows, incurred 24,668,994, paid 24,598,994, outstanding 70,000, largest row difference 0.0 ([control](#control-client-incurred-claims)).
* No data quality expectation fails on today's data ([data quality budget](#data-quality-budget)).
* What the data cannot do yet: there is no conveyance column, recoveries are all 0 (so net = gross), premium is USD only, and only one premium figure exists per policy (no adjusted premium). These are the data gaps below.

## Source table scope

Session 20 proposed 7 tables to include and 5 to exclude ([docs/scope/proposed_scope.md](../../../docs/scope/proposed_scope.md)).

| Table | Rows | Recommended | Why |
|---|---|---|---|
| `crb_we_di_uat.raw.pas_policy` | 219 | include | only source of premium and policy inception (underwriting year) |
| `crb_we_di_uat.published.claim_policy` | 219 | include | policy bridge from claims to `pas_policy` |
| `crb_we_di_uat.published.loss_claims` | 223 | include | claim grain: client, policy, dates, status |
| `crb_we_di_uat.published.loss_claims_financial_detail` | 447 | include | native incurred, paid, outstanding, recovered |
| `crb_we_di_uat.published.claims_stats_claim_lines` | 449 | include | GA split (`interest`) and the only conveyance candidate (`location`); its amounts are not summed |
| `crb_we_di_uat.raw.client_party` | 48 | include | client dimension, broker office flag |
| `crb_we_di_uat.raw.fx_rates` | 30,312 | include | USD conversion |
| `crb_we_di_uat.published.claims_stats_policy_summary` | 219 | exclude | a finished report (USD, policy grain); used only as a cross-check |
| `crb_we_di_uat.published.contract_check_results` | 54 | exclude | upstream pipeline checks, no business data |
| `crb_we_di_uat.published.report_parse_results` | 4 | exclude | cached document parsing results |
| `crb_we_di_uat.published.test_results` | 2,007 | exclude | upstream test evidence |
| `crb_we_di_uat.raw.eclipse_loss` | 4,553 | exclude | raw movement history; the published claim tables are the curated layer, and its totals do not reproduce the control |

## System grouping

The project declares one system, "Claims and policy sources" (`crb_we_di_uat.raw` and `crb_we_di_uat.published`), so every join is within one system and session 22 found no cross-system joins ([docs/joins/join_proofs.md](../../../docs/joins/join_proofs.md)). The data has two origins: PAS (`raw.pas_policy`, premium) and Eclipse claims (`published.loss_claims*`). The joins between them (claim_policy to pas_policy on `pas_policy_id` and on `policy_number`) are one-to-one with 0 orphans either way, and the underwriting year agrees on all 219 policies. Keeping one system changes nothing in the design. Splitting them means changing `project.yaml` `sources.systems`, rerunning `wtw-agentic-de init` and rerunning wave d2, so session 22 proves the policy, client and FX joins as cross-system.

## Joins

There is no `cross_system_joins` question this round: `docs/joins/joins.json` has 0 joins (one system), and the answer sheet cannot hold an empty list. The diagram shows the 8 joins session 04 measured, all within one system, all with 0 orphan rows. The diagram shows them as not reviewed.

Interactive version with the measures and SQL behind each edge: [erd.html](erd.html).

```mermaid
erDiagram
  CLAIM_POLICY {
    key claim_policy_id PK
  }
  CLAIMS_STATS_CLAIM_LINES {
    key broker_claim_number PK
    key interest PK
    key kind PK
    key currency_code PK
  }
  LOSS_CLAIMS {
    key claim_id PK
  }
  LOSS_CLAIMS_FINANCIAL_DETAIL {
    key loss_claims_financial_detail_id PK
  }
  CLIENT_PARTY {
    key party_id PK
  }
  FX_RATES {
    key currency_code PK
    key rate_type PK
    key effective_date PK
  }
  PAS_POLICY {
    key policy_id PK
  }
  LOSS_CLAIMS }o--|| CLAIM_POLICY : "claim_policy_id = claim_policy_id"
  LOSS_CLAIMS }o--|| CLIENT_PARTY : "client_party_id = party_id"
  LOSS_CLAIMS_FINANCIAL_DETAIL }o--|| LOSS_CLAIMS : "claim_id = claim_id"
  CLAIM_POLICY ||--|| PAS_POLICY : "pas_policy_id = policy_id"
  CLAIM_POLICY ||--|| PAS_POLICY : "policy_number = policy_number"
  CLAIMS_STATS_CLAIM_LINES }o--|| LOSS_CLAIMS : "broker_claim_number = broker_claim_number"
  CLAIMS_STATS_CLAIM_LINES }o--|| PAS_POLICY : "policy_number = policy_number"
  LOSS_CLAIMS_FINANCIAL_DETAIL }o--|| FX_RATES : "currency_code = currency_code"
```

The design uses every join except `claims_stats_claim_lines` to `pas_policy` (it reaches the policy through `loss_claims`). The `claims_stats_claim_lines` amounts are not summed: they hold the same money as `loss_claims_financial_detail` at a different grain (224 claim x currency pairs, each equal within 1.00, total 24,668,994 in both).

## Underwriting year basis

There is no underwriting year column. The design uses `year(pas_policy.inception)`, which equals `year(claim_policy.policy_effective_date)` on all 219 policies, and is the rule that reproduces the control's `underwriting_year` (220 of 220 rows). Policies by underwriting year: 2021: 42, 2022: 43, 2023: 44, 2024: 44, 2025: 44, 2026: 2. The other option is accident year (`year(loss_claims.accident_date)`), which would put a claim in a different year from its premium. Every accident date falls in its policy period today (0 outside).

## Loss basis

Gross incurred = `incurred_total`. Net incurred = `incurred_total - recovered_total`. `recovered_total` (and its claim, medical and expense parts) is 0.00 on all 447 financial rows, so net = gross on this data. Session 20 also found the recovery columns in `raw.eclipse_loss` sum to 0. The design publishes both, so the request ("gross and net") is met in form, but the two numbers will not differ until a source of recoveries exists.

## Premium basis

`pas_policy.gross_premium` is the only premium figure: one value per policy, no deposit or adjusted premium split, no declarations. Total 136,000,000 USD over 219 policies; by underwriting year 2021: 45,500,000; 2022: 22,000,000; 2023: 22,500,000; 2024: 22,500,000; 2025: 22,500,000; 2026: 1,000,000. One policy has a premium of 25,000,000 (it makes 2021 roughly double the other years). `hereto_share_pct` is 100 on every policy. The domain context says open covers adjust against declared values at year end, so `gross_premium` may be a deposit, not the final premium; the design labels it "gross premium as recorded in PAS".

## Premium currency

`pas_policy.currency_code` is USD on all 219 policies, while claims are in EUR (126 financial rows), GBP (154) and USD (167). A loss ratio in original currency would divide a EUR or GBP loss by a USD premium. The design publishes original-currency incurred amounts, but loss ratios in USD only.

## FX rate type

`raw.fx_rates` has 4 rate types (ECLIPSE, CLOSE, CRRNT, AVG) for EUR, GBP and USD, daily up to 2026-11-30, with no duplicate keys and no missing or non-positive rates. The design uses ECLIPSE at the latest date on or before the valuation date (2026-12-10), which is 2026-11-30 for every row today. That is the rule in the existing `claims_stats_policy_summary`, and it gives the same totals (25,233,969.99 USD incurred). Latest rates per type at 2026-11-30:

| Rate type | EUR to USD | GBP to USD |
|---|---|---|
| ECLIPSE | 1.09 | 1.27 |
| CLOSE | 1.09109 | 1.27127 |
| CRRNT | 1.09218 | 1.27254 |
| AVG | 1.08782 | 1.26746 |

With ECLIPSE: EUR 1,225,526 becomes 1,335,823.34 USD, GBP 1,683,995 becomes 2,138,673.65 USD, total incurred 25,233,969.99 USD.

## General average

No claim or financial table has a GA flag (`ClaimType` and coverage are single-valued). `claims_stats_claim_lines.interest` has `cargo` (223 claim lines on 222 claims), `expenses` (2 claim lines, 223 fee lines), and `general average` (1 claim line, settled 91,000, on 1 claim). Session 20 also found GA mentioned in the `raw.eclipse_loss` description text on 14 movement rows across 2 claims. The design flags a claim as GA when it has a `general average` interest line (1 claim, total incurred 92,000 across its lines today), and publishes GA and non-GA as separate populations. The other options: flag by description text (needs `raw.eclipse_loss` and text matching), or split only the GA interest amount instead of the whole claim.

## Conveyance

No table has a conveyance column (vessel, voyage, sea, air, road, storage location). `pas_policy.risk_covered` and the claim coverage columns have one value each. The only candidate is `claims_stats_claim_lines.location`, which has 2 values: a route (225 lines on 112 claims) and a terminal (224 lines on 112 claims); 1 claim has both. A route versus a terminal is close to transit versus storage, but it is not a vessel or voyage. The design can carry `location` as `conveyance_proxy`, or leave conveyance out until the source provides it.

## Premium client attribution

Claims carry the client (`loss_claims.client_party_id`, 43 clients, all matched to `client_party`, none a broker office). Policies do not: `pas_policy` has only a client name column, with 4 distinct values against 43 client ids. Each policy with claims has exactly one client across its claims, so the design takes the policy's client from its claims. The 10 policies with no claims (5,000,000 premium; 2 of them are the 2026 policies) then have no client. Options: report that premium as "unattributed client" (loss ratio by client leaves it out; by year it is included), or leave those policies out of client-level premium, or wait for a client id on the policy source.

## Control client incurred claims

Control `client_incurred_claims` (authoritative; `/Volumes/crb_we_marine_uat/controls/reconciliation/claims/incurred_by_client/`, as of 2026-12-10, tolerance relative 0.001 or absolute 1.0). Rule: client = `loss_claims.client_party_id`, underwriting year = `year(claim_policy.policy_effective_date)`, currency = `loss_claims_financial_detail.currency_code`, current rows, sum of `incurred_total`, `paid_total`, `outstanding_total`.

| | Control | Test query | Rows within tolerance |
|---|---|---|---|
| Rows (key combinations) | 220 | 220, all matched | |
| incurred | 24,668,994 | 24,668,994.00 | 220 of 220 |
| paid | 24,598,994 | 24,598,994.00 | 220 of 220 |
| outstanding | 70,000 | 70,000.00 | 220 of 220 |

```sql
WITH c AS (SELECT CAST(client_id AS BIGINT) cid, underwriting_year uy, currency_code ccy, incurred, paid, outstanding
           FROM read_files('/Volumes/crb_we_marine_uat/controls/reconciliation/claims/incurred_by_client/', format => 'csv', header => true)),
     s AS (SELECT lc.client_party_id cid, year(cp.policy_effective_date) uy, f.currency_code ccy,
                  SUM(f.incurred_total) inc, SUM(f.paid_total) paid, SUM(f.outstanding_total) os
           FROM crb_we_di_uat.published.loss_claims lc
           JOIN crb_we_di_uat.published.claim_policy cp ON lc.claim_policy_id = cp.claim_policy_id
           JOIN crb_we_di_uat.published.loss_claims_financial_detail f ON f.claim_id = lc.claim_id AND f.is_current
           GROUP BY ALL)
SELECT count(*) ctl_rows, count(s.cid) matched,
       count_if(abs(c.incurred - s.inc) <= greatest(1.0, 0.001 * abs(c.incurred))) incurred_ok,
       count_if(abs(c.paid - s.paid) <= greatest(1.0, 0.001 * abs(c.paid))) paid_ok,
       count_if(abs(c.outstanding - s.os) <= greatest(1.0, 0.001 * abs(c.outstanding))) outstanding_ok
FROM c LEFT JOIN s ON c.cid = s.cid AND c.uy = s.uy AND c.ccy = s.ccy;
```

Loss ratio with the recommended choices (gross incurred USD over gross premium): 2021: 0.4634, 2022: 0.0350, 2023: 0.0470, 2024: 0.0653, 2025: 0.0378, 2026: no claims.

## Data quality budget

Each transform table has expectations (full list in [pipeline_design.md](../../../docs/design/pipeline_design.md)). Rows failing a `drop` expectation go to `<table>_quarantine`; `warn` rows are kept and counted; `fail` stops the update. Rows each `warn` and `drop` expectation fails on today's data:

| Table | Expectation | Action | Fails today |
|---|---|---|---|
| policy | premium_present | drop | 0 |
| policy | premium_not_zero | warn | 0 |
| policy | dates_ordered | drop | 0 |
| policy | premium_currency_present | drop | 0 |
| policy | claim_policy_matched | warn | 0 |
| policy | underwriting_year_agrees | warn | 0 |
| policy | full_share | warn | 0 |
| client | broker_flag_present | drop | 0 |
| claim | policy_matched | drop | 0 |
| claim | client_matched | drop | 0 |
| claim | client_not_broker_office | drop | 0 |
| claim | accident_date_present | drop | 0 |
| claim | closed_after_accident | warn | 0 |
| claim | accident_in_policy_period | warn | 0 |
| claim | source_consistent | warn | 0 |
| claim | status_present | warn | 0 |
| claim_financial | claim_matched | drop | 0 |
| claim_financial | currency_present | drop | 0 |
| claim_financial | fx_rate_found | drop | 0 |
| claim_financial | incurred_present | drop | 0 |
| claim_financial | incurred_is_paid_plus_outstanding | warn | 0 |
| claim_financial | incurred_is_sum_of_parts | warn | 0 |
| claim_financial | amounts_not_negative | warn | 0 |
| claim_financial | source_consistent | warn | 0 |
| claim_financial | fx_rate_recent | warn | 0 |
| fx_rate | key_present | drop | 0 |
| fx_rate | rate_positive | drop | 0 |
| fx_rate | usd_is_one | warn | 0 |

Totals: failed = warn + drop rows = **0**; dropped = drop rows = **0**.

The owner can make these a hard limit on the pipeline wave by setting `build.pipeline_budget: {max_failed_records: 0, max_dropped_records: 0}` in `project.yaml` and rerunning `wtw-agentic-de init` before `continue`. Without it the counts are reported, not enforced. With a budget of 0, any new bad row in the sources fails the pipeline wave.
