# Profile: crb_we_marine_uat.dev_ethan_lee_published_v3.loss_ratio_by_year_client

* Rows: 216 | Size: not available (materialized view; DESCRIBE DETAIL returns EXPECT_TABLE_NOT_VIEW) | Files: not available | Figures: exact
* Grain: one row per underwriting year x client x population (general average / non general average) | Primary key: underwriting_year, client_party_id, population (verified by pattern C: 0 duplicate keys; client_party_id may be null) | Role: fact (pre-aggregated)
* Update cadence: pipeline-refreshed materialized view (de_pipeline, triggered); last write 2026-12-19 15:09 UTC (information_schema.tables.last_altered; DESCRIBE HISTORY is not supported on materialized views)

## Columns
| column | type | null_rate | distinct | uniqueness_ratio | role (key, fk, measure, dimension, date, text) | comment |
|---|---|---|---|---|---|---|
| underwriting_year | INT | 0.0 | 6 | 0.028 | key, dimension | |
| client_party_id | LONG | 0.0278 | 43 | 0.199 | key, fk | -> dim_client; null for premium of policies without a client |
| population | STRING | 0.0 | 2 | 0.009 | key, dimension | |
| gross_incurred_usd | DECIMAL | 0.0 | 210 | 0.972 | measure (additive) | |
| net_incurred_usd | DECIMAL | 0.0 | 210 | 0.972 | measure (additive) | |
| gross_premium_usd | DECIMAL | 0.0 | 4 | 0.019 | measure (additive) | 0 on the general_average row |
| gross_loss_ratio | DECIMAL | 0.0046 | 209 | 0.968 | measure (ratio, non-additive) | |
| net_loss_ratio | DECIMAL | 0.0046 | 209 | 0.968 | measure (ratio, non-additive) | |
| claim_count | LONG | 0.0 | 5 | 0.023 | measure (additive) | |
| policy_count | LONG | 0.0 | 3 | 0.014 | measure (additive) | |

## Value distributions
* underwriting_year: 2021 42, 2022 42, 2023 44, 2024 44, 2025 43, 2026 1.
* population: non_general_average 215, general_average 1.
* claim_count: 1 on 202 rows, 0 on 6, 2 on 4, 3 on 3, 4 on 1; sum 223.
* policy_count: 1 on 211 rows, 2 on 4, 0 on 1; sum 219.
* Sums: gross_incurred_usd 25,233,969.99 (max 20,431,374.50); net_incurred_usd 25,233,969.99; gross_premium_usd 136,000,000 (max 25,000,000). These equal the fact table totals.
* gross_loss_ratio / net_loss_ratio: min 0.0, max 0.817255.

## Keys and joins
| column | references | orphan_rate | verified_cardinality |
|---|---|---|---|
| client_party_id | dim_client.client_party_id | 0.0 (6 null keys; D2: 2 of 45 unreferenced, 0.044) | many_to_one |

## Coded values
* population: non_general_average 215, general_average 1. meaning: general average claims split out as their own population (matches fct_claim_financial.is_general_average).

## Lineage
upstream_tables 0, downstream_tables 0, last_seen none (system.access.table_lineage, last 90 days).

## Usage
queries_30d 1, users_30d 1. Common join/filter columns: skipped (usage sample not diverse: 1 distinct query shapes).

## Data quality flags
* Ratio columns are per row: never SUM or AVG them. Recompute as SUM(incurred_usd) / SUM(gross_premium_usd) at the query grain.
* The single general_average row (2023) has gross_premium_usd 0 and policy_count 0 (premium sits on the non_general_average row), so its ratios are null; that is the 0.0046 null rate.
* 6 rows with null client_party_id (one per year 2021-2026) carry premium for the 10 policies without a client and no claims (claim_count 0).
* (underwriting_year, client_party_id) alone is not unique: 1 pair has both populations.
* Gross and net are identical (no recoveries in the data).

## Materialization signals
* hot_table (tie at the cut-off: every published table has 1 query in 30 days).
* Already a pre-aggregate of the loss ratio KPI; synthesis can design on the facts and use this table as a reconciliation check.
