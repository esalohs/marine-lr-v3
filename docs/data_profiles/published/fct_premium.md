# Profile: crb_we_marine_uat.dev_ethan_lee_published_v3.fct_premium

* Rows: 219 | Size: not available (materialized view; DESCRIBE DETAIL returns EXPECT_TABLE_NOT_VIEW) | Files: not available | Figures: exact
* Grain: one row per policy (gross written premium) | Primary key: policy_id (verified by pattern C: 0 duplicate keys) | Role: fact
* Update cadence: pipeline-refreshed materialized view (de_pipeline, triggered); last write 2026-12-19 15:09 UTC (information_schema.tables.last_altered; DESCRIBE HISTORY is not supported on materialized views)

## Columns
| column | type | null_rate | distinct | uniqueness_ratio | role (key, fk, measure, dimension, date, text) | comment |
|---|---|---|---|---|---|---|
| policy_id | INT | 0.0 | 219 | 1.0 | key, fk | -> dim_policy (one_to_one) |
| underwriting_year | INT | 0.0 | 6 | 0.027 | dimension | |
| client_party_id | LONG | 0.0457 | 43 | 0.196 | fk | -> dim_client |
| premium_currency_code | STRING | 0.0 | 1 | 0.005 | dimension | |
| gross_premium | DECIMAL | 0.0 | 3 | 0.014 | measure (native) | Written premium in premium currency |
| gross_premium_usd | DECIMAL | 0.0 | 3 | 0.014 | measure (additive) | |
| fx_rate_type | STRING | 0.0 | 1 | 0.005 | dimension | |
| fx_rate_to_usd | DECIMAL | 0.0 | 1 | 0.005 | measure (rate, non-additive) | |
| fx_rate_date | DATE | 0.0 | 1 | 0.005 | date | |
| valuation_date | DATE | 0.0 | 1 | 0.005 | date | |
| policy_count | INT | 0.0 | 1 | 0.005 | measure (additive) | 1 per row |

## Value distributions
* underwriting_year: 2021 42, 2022 43, 2023 44, 2024 44, 2025 44, 2026 2.
* gross_premium: 500,000 on 214 policies, 1,000,000 on 4, 25,000,000 on 1; sum 136,000,000 (USD = native, rate 1.0).
* premium_currency_code: USD 219. fx_rate_type: ECLIPSE 219. fx_rate_to_usd: 1.0. fx_rate_date: 2026-11-30. valuation_date: 2026-12-10.
* policy_count: 1 on every row; sum 219.

## Keys and joins
| column | references | orphan_rate | verified_cardinality |
|---|---|---|---|
| policy_id | dim_policy.policy_id | 0.0 (D2: 0 unreferenced) | one_to_one |
| client_party_id | dim_client.client_party_id | 0.0 (10 null keys; D2: 2 of 45 unreferenced, 0.044) | many_to_one |

## Coded values
* premium_currency_code: USD 219. meaning: ISO 4217 currency code.
* fx_rate_type: ECLIPSE 219. meaning: not confirmed (rate source name).

## Lineage
upstream_tables 0, downstream_tables 0, last_seen none (system.access.table_lineage, last 90 days).

## Usage
queries_30d 1, users_30d 1. Common join/filter columns: skipped (usage sample not diverse: 1 distinct query shapes).

## Data quality flags
* client_party_id null on 10 policies (4.57%): an inner join to dim_client drops their premium; use a LEFT join.
* Premium is written (deposit/fixture) premium at one valuation date; there is no earned or adjusted-premium column, so loss ratio denominators are gross written premium.
* One policy carries 25,000,000 of 136,000,000 total premium (18%): ratios by client are dominated by it.

## Materialization signals
* hot_table (tie at the cut-off: every published table has 1 query in 30 days).
* multi_join: loss ratio needs fct_premium + fct_claim_financial.
