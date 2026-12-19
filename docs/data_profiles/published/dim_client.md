# Profile: crb_we_marine_uat.dev_ethan_lee_published_v3.dim_client

* Rows: 45 | Size: not available (materialized view; DESCRIBE DETAIL returns EXPECT_TABLE_NOT_VIEW) | Files: not available | Figures: exact
* Grain: one row per insured client party | Primary key: client_party_id (verified by pattern C: 0 duplicate keys) | Role: dimension
* Update cadence: pipeline-refreshed materialized view (de_pipeline, triggered); last write 2026-12-19 15:09 UTC (information_schema.tables.last_altered; DESCRIBE HISTORY is not supported on materialized views)

## Columns
| column | type | null_rate | distinct | uniqueness_ratio | role (key, fk, measure, dimension, date, text) | comment |
|---|---|---|---|---|---|---|
| client_party_id | LONG | 0.0 | 45 | 1.0 | key | Synthetic party identifier |
| client_name | STRING | 0.0 | 45 | 1.0 | dimension (text) | sensitive (values withheld); avg length 28.6, so the reference-label exception does not apply |
| global_party_id | LONG | 0.0 | 44 | 0.978 | dimension (group key) | Global identifier linking approved name variants; two client_party_id values share one global_party_id |

## Value distributions
* client_party_id: min 1, max 2039.
* global_party_id: min 1001, max 2039.
* client_name: values withheld (sensitive).

## Keys and joins
| column | references | orphan_rate | verified_cardinality |
|---|---|---|---|
| client_party_id | referenced by dim_policy, fct_premium, fct_claim_financial, loss_ratio_by_year_client (client_party_id) | n/a (right side); 2 of 45 keys (0.044) unreferenced by every fact | many_to_one (from each fact) |

## Coded values
None (no code-like columns; no glossary `## Values from EDA` sections in docs/semantics/).

## Lineage
upstream_tables 0, downstream_tables 0, last_seen none (system.access.table_lineage, last 90 days).

## Usage
queries_30d 1, users_30d 1. Common join/filter columns: skipped (usage sample not diverse: 1 distinct query shapes).

## Data quality flags
* 2 clients are not referenced by any policy, premium or claim row; a count over dim_client (45) differs from distinct clients through the facts (43).
* global_party_id groups 45 parties into 44 global parties: client-level and global-party-level counts differ by 1.

## Materialization signals
* hot_table (tie at the cut-off: every published table has 1 query in 30 days).
