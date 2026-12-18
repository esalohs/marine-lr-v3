# Profile: crb_we_di_uat.published.loss_claims

* Rows: 223 | Size: n/a (materialized view) | Files: n/a | Figures: exact
* Grain: one row per claim | Primary key: claim_id (verified by pattern C: 0 duplicate keys, 0 null keys) | Role: dimension (claim entity; the many side of joins to claim_policy and client_party)
* Update cadence: pipeline materialized view, last refresh 2026-12-10 21:16 (information_schema.tables.last_altered; DESCRIBE HISTORY not supported on materialized views)
* System: Claims and policy sources | Table type: MATERIALIZED_VIEW | Declared constraints: none
* Table comment: One long-form claim per policy, with INSURED client_party_id rather than a broker office. Synthetic test data. DRAFT — pending Eclipse/data-team confirmation of the documented rules.

## Columns
| column | type | null_rate | distinct | uniqueness_ratio | role | comment |
|---|---|---|---|---|---|---|
| claim_id | bigint | 0.0 | 223 | 1.0 | key |  |
| claim_key | string | 0.0 | 223 | 1.0 | key | sensitive (values withheld); avg length 25.0 |
| lob_id | bigint | 0.0 | 1 | 0.0045 | fk | single value |
| loss_id | bigint | 0.0 | 223 | 1.0 | fk |  |
| claim_policy_id | bigint | 0.0 | 209 | 0.9372 | fk |  |
| risk_location_id | bigint | 0.0 | 2 | 0.009 | fk |  |
| client_party_id | bigint | 0.0 | 43 | 0.1928 | fk |  |
| data_source_instance_id | int | 0.0 | 1 | 0.0045 | fk | single value |
| claim_scope_code | string | 0.0 | 1 | 0.0045 | dimension | single value |
| carrier_claim_number | string | 0.0 | 223 | 1.0 | fk | sensitive (values withheld); avg length 24.5 |
| broker_claim_number | string | 0.0 | 223 | 1.0 | fk |  |
| claim_status_code | string | 0.0 | 2 | 0.009 | dimension |  |
| cause_of_loss_code | string | 0.0 | 1 | 0.0045 | dimension | single value |
| claimant_name | string | 1.0 | 0 | 0.0 | text | sensitive (values withheld); always null |
| coverage_type | string | 0.0 | 1 | 0.0045 | dimension | single value |
| description | string | 0.0 | 2 | 0.009 | text | sensitive (values withheld); avg length 32.0 |
| litigation_description | string | 1.0 | 0 | 0.0 | dimension | always null |
| error_details | string | 1.0 | 0 | 0.0 | dimension | always null |
| consistency_grade | string | 0.0 | 1 | 0.0045 | dimension | single value |
| is_inconsistent | boolean | 0.0 | 1 | 0.0045 | dimension | single value |
| is_litigation | boolean | 0.0 | 1 | 0.0045 | dimension | single value |
| accident_date | date | 0.0 | 5 | 0.0224 | date |  |
| close_date | date | 0.009 | 6 | 0.0269 | date |  |
| etl_updated_date | timestamp | 0.0 | 1 | 0.0045 | date | single value |

## Value distributions

* `lob_id`: 1 223 (100.0%)
* `risk_location_id`: 2 values, 112 (50.22%) and 111 (49.78%) rows (surrogate ids)
* `client_party_id` min 1, max 2039
* `data_source_instance_id`: 50000 223 (100.0%)
* `claim_scope_code`: MARINE_CARGO 223 (100.0%)
* `claim_status_code`: Closed 221 (99.1%), Open 2 (0.9%)
* `cause_of_loss_code`: CARGO_DAMAGE 223 (100.0%)
* `coverage_type`: Marine Cargo 223 (100.0%)
* `consistency_grade`: High 223 (100.0%)
* `is_inconsistent`: False 223 (100.0%)
* `is_litigation`: False 223 (100.0%)
* `accident_date`: 2025-02-15 46 (20.63%), 2024-02-15 46 (20.63%), 2023-02-15 45 (20.18%), 2021-02-15 43 (19.28%), 2022-02-15 43 (19.28%)
* `close_date`: 2023-05-15 45 (20.18%), 2025-05-15 45 (20.18%), 2024-05-15 44 (19.73%), 2021-05-15 43 (19.28%), 2022-05-15 43 (19.28%), null 2 (0.9%), 2026-01-15 1 (0.45%)
* `etl_updated_date`: single value 2026-12-10 21:16
* `claim_id`, `loss_id`, `claim_policy_id` are surrogate hash ids (64-bit range); min/max not meaningful.

## Keys and joins
| column | references | orphan_rate | verified_cardinality |
|---|---|---|---|
| claim_policy_id | crb_we_di_uat.published.claim_policy.claim_policy_id (join `loss_claims_to_claim_policy`) | 0.0 | many_to_one |
| client_party_id | crb_we_di_uat.raw.client_party.party_id (join `loss_claims_to_client_party`) | 0.0 | many_to_one |
| claim_id | referenced by crb_we_di_uat.published.loss_claims_financial_detail.claim_id (join `financial_detail_to_loss_claims`; unreferenced rate 0.0) | n/a (one side) | many_to_one (read from the other side) |
| broker_claim_number | referenced by crb_we_di_uat.published.claims_stats_claim_lines.broker_claim_number (join `claim_lines_to_loss_claims`; unreferenced rate 0.0) | n/a (one side) | many_to_one (read from the other side) |

## Coded values

* `claim_status_code`: Closed (221), Open (2) — meaning: not confirmed (glossary term Claim Status)
* `cause_of_loss_code`: CARGO_DAMAGE (223) — meaning: not confirmed (glossary term Cause of Loss)
* `claim_scope_code`: MARINE_CARGO (223) — meaning: not confirmed
* `coverage_type`: Marine Cargo (223) — meaning: not confirmed
* `data_source_instance_id`: 50000 (223) — meaning: not confirmed
* `consistency_grade`: High (223) — meaning: not confirmed
* `is_inconsistent`: False (223) — meaning: not confirmed
* `is_litigation`: False (223) — meaning: not confirmed

## Lineage

upstream_tables 4, downstream_tables 7, entity_types 3, last_seen 2026-12-18 19:40:26 (system.access.table_lineage, 90 days; counts only)

## Usage

queries_30d 49, users_30d 2 (system.query.history, word-boundary rlike).
Common join/filter columns (keyword extraction over 20 distinct query shapes, approximate): JOIN ... ON: claim_id, claim_policy_id, risk_location_id, client_party_id, broker_claim_number, claim_status_code, description; WHERE: claim_id, claim_policy_id, risk_location_id, client_party_id, broker_claim_number, claim_status_code, description

## Data quality flags

* `claimant_name`, `litigation_description`, `error_details` are always null.
* `close_date` null rate 0.009 (2 rows; 2 claims have status Open).
* No conveyance column (vessel, voyage, mode); `risk_location_id` has only 2 values.
* No general average flag; `cause_of_loss_code` and `coverage_type` are single-valued.
* 209 distinct claim_policy_id over 223 claims: up to 4 claims per policy.

## Materialization signals

* hot_table (top 2 of 7 by queries_30d)
