# Profile: crb_we_marine_uat.dev_ethan_lee_published_v3.fct_claim_financial

* Rows: 447 | Size: not available (materialized view; DESCRIBE DETAIL returns EXPECT_TABLE_NOT_VIEW) | Files: not available | Figures: exact
* Grain: one row per claim financial detail (claim x participation x currency) | Primary key: loss_claims_financial_detail_id (verified by pattern C: 0 duplicate keys) | Role: fact
* Update cadence: pipeline-refreshed materialized view (de_pipeline, triggered); last write 2026-12-19 15:09 UTC (information_schema.tables.last_altered; DESCRIBE HISTORY is not supported on materialized views)

## Columns
| column | type | null_rate | distinct | uniqueness_ratio | role (key, fk, measure, dimension, date, text) | comment |
|---|---|---|---|---|---|---|
| loss_claims_financial_detail_id | LONG | 0.0 | 447 | 1.0 | key | Stable surrogate for claim + participation + currency |
| claim_id | LONG | 0.0 | 223 | 0.499 | key (claim, degenerate dimension) | Claim surrogate; not unique (see grain notes) |
| policy_id | INT | 0.0 | 209 | 0.468 | fk | -> dim_policy |
| underwriting_year | INT | 0.0 | 5 | 0.011 | dimension | Matches dim_policy.underwriting_year on every row |
| client_party_id | LONG | 0.0 | 43 | 0.096 | fk | -> dim_client; insured party, never a broker office; matches dim_policy.client_party_id on every row |
| currency_code | STRING | 0.0 | 3 | 0.007 | dimension | Native claim currency |
| is_general_average | BOOLEAN | 0.0 | 2 | 0.004 | dimension (flag) | General average population split |
| conveyance_proxy | STRING | 0.0 | 2 | 0.004 | dimension | Conveyance grouping (voyage or storage location) |
| claim_status_code | STRING | 0.0 | 2 | 0.004 | dimension | |
| accident_date | DATE | 0.0 | 5 | 0.011 | date | Incident date |
| valued_as_of | DATE | 0.0 | 1 | 0.002 | date | Valuation date of the current rebuild |
| fx_rate_type | STRING | 0.0 | 1 | 0.002 | dimension | |
| fx_rate_date | DATE | 0.0 | 1 | 0.002 | date | Latest daily rate on/before as_at |
| fx_rate_to_usd | DECIMAL | 0.0 | 3 | 0.007 | measure (rate, non-additive) | USD per one native unit |
| gross_incurred | DECIMAL | 0.0 | 447 | 1.0 | measure (native) | Not additive across currencies |
| net_incurred | DECIMAL | 0.0 | 447 | 1.0 | measure (native) | Not additive across currencies |
| paid | DECIMAL | 0.0 | 447 | 1.0 | measure (native) | Not additive across currencies |
| outstanding | DECIMAL | 0.0 | 5 | 0.011 | measure (native) | Not additive across currencies |
| recovered | DECIMAL | 0.0 | 1 | 0.002 | measure (native) | All 0 |
| gross_incurred_usd | DECIMAL | 0.0 | 447 | 1.0 | measure (additive) | |
| net_incurred_usd | DECIMAL | 0.0 | 447 | 1.0 | measure (additive) | |
| paid_usd | DECIMAL | 0.0 | 447 | 1.0 | measure (additive) | |
| outstanding_usd | DECIMAL | 0.0 | 5 | 0.011 | measure (additive) | |
| recovered_usd | DECIMAL | 0.0 | 1 | 0.002 | measure (additive) | All 0 |
| claim_count | INT | 0.0 | 2 | 0.004 | measure (additive) | 1 on exactly one row per claim; sum = distinct claims |

## Value distributions
* underwriting_year: 2021 88, 2022 86, 2023 90, 2024 91, 2025 92 (no 2026 rows).
* currency_code: USD 167, GBP 154, EUR 126. fx_rate_to_usd per currency: USD 1.00, GBP 1.27, EUR 1.09 (one rate per currency).
* is_general_average: false 445, true 2 (1 claim).
* conveyance_proxy: Canada to Finland 226, Fictional Harbour Terminal 221.
* claim_status_code: Closed 443, Open 4.
* accident_date: 15 February of each year 2021-2025 (2021-02-15 .. 2025-02-15).
* valued_as_of: 2026-12-10 (all rows). fx_rate_type: ECLIPSE (all rows). fx_rate_date: 2026-11-30 (all rows).
* claim_count: 0 on 224 rows, 1 on 223 rows; sum 223.
* Native sums: gross_incurred 24,668,994.00 (min 0, max 12,006,000); net_incurred 24,668,994.00; paid 24,598,994.00; outstanding 70,000.00 (max 30,000); recovered 0.
* USD sums: gross_incurred_usd 25,233,969.99; net_incurred_usd 25,233,969.99; paid_usd 25,158,569.99; outstanding_usd 75,400.00; recovered_usd 0.
* General average: 1 claim, gross_incurred_usd 92,000; non-general-average: 222 claims, 25,141,969.99.

## Keys and joins
| column | references | orphan_rate | verified_cardinality |
|---|---|---|---|
| policy_id | dim_policy.policy_id | 0.0 (D2: 10 of 219 policies unreferenced, 0.046) | many_to_one |
| client_party_id | dim_client.client_party_id | 0.0 (D2: 2 of 45 clients unreferenced, 0.044) | many_to_one |

Grain notes: rows per claim_id are 2 for 221 claims, 1 for 1 claim, 4 for 1 claim. (claim_id, currency_code) is not unique (223 duplicated pairs), so the participation component is part of the grain.

## Coded values
* currency_code: USD 167, GBP 154, EUR 126. meaning: ISO 4217 currency codes.
* claim_status_code: Closed 443, Open 4. meaning: claim open/closed status (from the values).
* fx_rate_type: ECLIPSE 447. meaning: not confirmed (rate source name).
* conveyance_proxy: Canada to Finland 226, Fictional Harbour Terminal 221. meaning: voyage route or storage location used as the conveyance grouping.

## Lineage
upstream_tables 0, downstream_tables 0, last_seen none (system.access.table_lineage, last 90 days).

## Usage
queries_30d 1, users_30d 1. Common join/filter columns: skipped (usage sample not diverse: 1 distinct query shapes).

## Data quality flags
* Count claims with `SUM(claim_count)` or `COUNT(DISTINCT claim_id)`, never `COUNT(*)` (447 rows vs 223 claims).
* Native-currency measures mix USD, GBP and EUR: aggregate only the `_usd` columns across currencies.
* recovered / recovered_usd are 0 on every row, so gross and net incurred are identical in this data; the gross vs net choice does not change results yet.
* Single valuation snapshot (valued_as_of 2026-12-10) and single FX date: no development history in this table.
* General average is 1 claim (2 rows); track it as its own population (is_general_average).

## Materialization signals
* hot_table (tie at the cut-off: every published table has 1 query in 30 days).
* multi_join: loss ratio needs fct_claim_financial + fct_premium (+ dim_client / dim_policy).
