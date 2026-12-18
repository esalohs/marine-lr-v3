# Profile: crb_we_di_uat.raw.client_party

* Rows: 48 | Size: 1978 | Files: 1 | Figures: exact
* Grain: one row per party (client or broker office) | Primary key: party_id (verified by pattern C: 0 duplicate keys, 0 null keys) | Role: dimension
* Update cadence: static load: 2 data commits (CREATE OR REPLACE TABLE, WRITE) on 2026-12-10 21:15 (DESCRIBE HISTORY, maintenance ignored); last_altered 2026-12-11 00:52
* System: Claims and policy sources | Table type: MANAGED | Declared constraints: none
* Table comment: Source-aligned synthetic client_party. All source grains and original fields retained. Synthetic test data. DRAFT — pending Eclipse/data-team confirmation of the documented rules.

## Columns
| column | type | null_rate | distinct | uniqueness_ratio | role | comment |
|---|---|---|---|---|---|---|
| party_id | bigint | 0.0 | 48 | 1.0 | key |  |
| global_party_id | bigint | 0.0 | 47 | 0.9792 | fk | not unique: two party_id share one global_party_id |
| party_name | string | 0.0 | 48 | 1.0 | text | sensitive (values withheld); avg length 28.1 |
| is_broker_office | boolean | 0.0 | 2 | 0.0417 | dimension |  |

## Value distributions

* `party_id` min 1, max 9003
* `global_party_id` min 1001, max 9003
* `is_broker_office`: False 45 (93.75%), True 3 (6.25%)

## Keys and joins
| column | references | orphan_rate | verified_cardinality |
|---|---|---|---|
| party_id | referenced by crb_we_di_uat.published.loss_claims.client_party_id (join `loss_claims_to_client_party`; unreferenced rate 0.1042) | n/a (one side) | many_to_one (read from the other side) |

## Coded values

* `is_broker_office`: False (45), True (3) — meaning: not confirmed (name suggests True = broker office, not an insured client)

## Lineage

upstream_tables 0, downstream_tables 11, entity_types 3, last_seen 2026-12-18 19:39:08 (system.access.table_lineage, 90 days; counts only)

## Usage

queries_30d 8, users_30d 1 (system.query.history, word-boundary rlike).
Common join/filter columns (keyword extraction over 8 distinct query shapes, approximate): JOIN ... ON: party_id, party_name, is_broker_office; WHERE: party_id, party_name, is_broker_office

## Data quality flags

* 5 of 48 parties (0.1042) are not referenced by any claim (includes broker offices).
* `global_party_id` is not unique (47 distinct over 48 rows): do not use it as a client key without dedup.

## Materialization signals

none (row count far below the 10M large_table threshold)
