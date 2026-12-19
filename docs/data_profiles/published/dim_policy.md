# Profile: crb_we_marine_uat.dev_ethan_lee_published_v3.dim_policy

* Rows: 219 | Size: not available (materialized view; DESCRIBE DETAIL returns EXPECT_TABLE_NOT_VIEW) | Files: not available | Figures: exact
* Grain: one row per PAS policy | Primary key: policy_id (verified by pattern C: 0 duplicate keys) | Role: dimension
* Update cadence: pipeline-refreshed materialized view (de_pipeline, triggered); last write 2026-12-19 15:09 UTC (information_schema.tables.last_altered; DESCRIBE HISTORY is not supported on materialized views)

## Columns
| column | type | null_rate | distinct | uniqueness_ratio | role (key, fk, measure, dimension, date, text) | comment |
|---|---|---|---|---|---|---|
| policy_id | INT | 0.0 | 219 | 1.0 | key | Synthetic PAS policy identifier |
| policy_number | STRING | 0.0 | 219 | 1.0 | key (business) | 8 characters; alternate unique key |
| underwriting_year | INT | 0.0 | 6 | 0.027 | dimension | |
| inception | DATE | 0.0 | 6 | 0.027 | date | Policy inception date |
| expiration | DATE | 0.0 | 6 | 0.027 | date | Inclusive expiry date |
| premium_currency_code | STRING | 0.0 | 1 | 0.005 | dimension | |
| risk_covered | STRING | 0.0 | 1 | 0.005 | dimension | |
| client_party_id | LONG | 0.0457 | 43 | 0.196 | fk | -> dim_client |
| has_claims | BOOLEAN | 0.0 | 2 | 0.009 | dimension (flag) | |

## Value distributions
* underwriting_year: 2021 42, 2022 43, 2023 44, 2024 44, 2025 44, 2026 2 (min 2021, max 2026).
* inception: 1 January of each underwriting year (2021-01-01 .. 2026-01-01); expiration: 31 December of the same year (2021-12-31 .. 2026-12-31). Annual policies aligned to the calendar year.
* premium_currency_code: USD 219 (100%).
* risk_covered: CARGO INTERNATIONAL 219 (100%).
* has_claims: true 209, false 10.
* policy_id: min 12021, max 500199. client_party_id: min 1, max 2039.

## Keys and joins
| column | references | orphan_rate | verified_cardinality |
|---|---|---|---|
| client_party_id | dim_client.client_party_id | 0.0 (10 rows have a null key and do not match; 0 non-null orphans) | many_to_one |
| policy_id | referenced by fct_premium (all 219) and fct_claim_financial (209; 10 policies unreferenced, 0.046) | n/a | many_to_one (from each fact) |

## Coded values
* premium_currency_code: USD 219. meaning: ISO 4217 currency code (single value).
* risk_covered: CARGO INTERNATIONAL 219. meaning: not confirmed.

## Lineage
upstream_tables 0, downstream_tables 0, last_seen none (system.access.table_lineage, last 90 days).

## Usage
queries_30d 1, users_30d 1. Common join/filter columns: skipped (usage sample not diverse: 1 distinct query shapes).

## Data quality flags
* client_party_id is null on 10 of 219 policies (4.57%); an inner join to dim_client drops them. Use a LEFT join (or an unknown-client bucket) so premium is not lost.
* 2026 has only 2 policies (an in-progress year); loss ratios for 2026 are immature.
* has_claims false on 10 policies: these are the 10 policies with no fct_claim_financial rows.

## Materialization signals
* hot_table (tie at the cut-off: every published table has 1 query in 30 days).
