# Profile: crb_we_di_uat.published.claim_policy

* Rows: 219 | Size: n/a (materialized view) | Files: n/a | Figures: exact
* Grain: one row per policy (claim-side policy bridge) | Primary key: claim_policy_id (verified by pattern C: 0 duplicate keys, 0 null keys) | Role: bridge
* Update cadence: pipeline materialized view, last refresh 2026-12-10 21:16 (information_schema.tables.last_altered; DESCRIBE HISTORY not supported on materialized views)
* System: Claims and policy sources | Table type: MATERIALIZED_VIEW | Declared constraints: none
* Table comment: Policy register including explicit nil-claim years from PAS. Synthetic test data. DRAFT — pending Eclipse/data-team confirmation of the documented rules.

## Columns
| column | type | null_rate | distinct | uniqueness_ratio | role | comment |
|---|---|---|---|---|---|---|
| claim_policy_id | bigint | 0.0 | 219 | 1.0 | key |  |
| claim_policy_key | string | 0.0 | 219 | 1.0 | key | sensitive (values withheld); avg length 36.0 |
| pas_policy_id | bigint | 0.0 | 219 | 1.0 | fk |  |
| policy_number | string | 0.0 | 219 | 1.0 | fk |  |
| placement_id | string | 0.0 | 44 | 0.2009 | fk |  |
| policy_effective_date | date | 0.0 | 6 | 0.0274 | date |  |
| policy_expiration_date | date | 0.0 | 6 | 0.0274 | date |  |
| etl_updated_date | timestamp | 0.0 | 1 | 0.0046 | date | single value |

## Value distributions

* `pas_policy_id` min 12021, max 500199
* `placement_id` (top 10 of 44): 94004 5 (2.28%), 95010 5 (2.28%), 95013 5 (2.28%), 95015 5 (2.28%), 95007 5 (2.28%), 95009 5 (2.28%), 95006 5 (2.28%), 95012 5 (2.28%), 95014 5 (2.28%), 95004 5 (2.28%)
* `policy_effective_date`: 2025-01-01 44 (20.09%), 2023-01-01 44 (20.09%), 2024-01-01 44 (20.09%), 2022-01-01 43 (19.63%), 2021-01-01 42 (19.18%), 2026-01-01 2 (0.91%)
* `policy_expiration_date`: 2025-12-31 44 (20.09%), 2023-12-31 44 (20.09%), 2024-12-31 44 (20.09%), 2022-12-31 43 (19.63%), 2021-12-31 42 (19.18%), 2026-12-31 2 (0.91%)
* `etl_updated_date`: single value 2026-12-10 21:16 (219 rows)
* `claim_policy_id` is a surrogate hash id (64-bit range); min/max not meaningful.

## Keys and joins
| column | references | orphan_rate | verified_cardinality |
|---|---|---|---|
| claim_policy_id | referenced by crb_we_di_uat.published.loss_claims.claim_policy_id (join `loss_claims_to_claim_policy`; unreferenced rate 0.0457) | n/a (one side) | many_to_one (read from the other side) |
| pas_policy_id | crb_we_di_uat.raw.pas_policy.policy_id (join `claim_policy_to_pas_policy`) | 0.0 | one_to_one |
| policy_number | crb_we_di_uat.raw.pas_policy.policy_number (join `claim_policy_to_pas_policy_by_number`) | 0.0 | one_to_one |

## Coded values

none

## Lineage

upstream_tables 1, downstream_tables 4, entity_types 3, last_seen 2026-12-18 19:40:26 (system.access.table_lineage, 90 days; counts only)

## Usage

queries_30d 42, users_30d 2 (system.query.history, word-boundary rlike).
Common join/filter columns (keyword extraction over 20 distinct query shapes, approximate): JOIN ... ON: claim_policy_id, pas_policy_id; WHERE: claim_policy_id, pas_policy_id

## Data quality flags

* 10 of 219 policies (0.0457) have no claim in loss_claims (nil-claim policy years, expected).

## Materialization signals

none (row count far below the 10M large_table threshold)
