# Profile: crb_we_di_uat.published.loss_claims_financial_detail

* Rows: 447 | Size: n/a (materialized view) | Files: n/a | Figures: exact
* Grain: one row per claim financial line (claim x participation x currency; claim_party_role_relationship_id unique per row) | Primary key: loss_claims_financial_detail_id (verified by pattern C: 0 duplicate keys, 0 null keys) | Role: fact
* Update cadence: pipeline materialized view, last refresh 2026-12-10 21:16 (information_schema.tables.last_altered; DESCRIBE HISTORY not supported on materialized views)
* System: Claims and policy sources | Table type: MATERIALIZED_VIEW | Declared constraints: none
* Table comment: CECS-shaped native financials at claim + participation + currency grain; every current participation marked true. Synthetic test data. DRAFT — pending Eclipse/data-team confirmation of the documented rules.

## Columns
| column | type | null_rate | distinct | uniqueness_ratio | role | comment |
|---|---|---|---|---|---|---|
| loss_claims_financial_detail_id | bigint | 0.0 | 447 | 1.0 | key |  |
| loss_claims_financial_detail_key | string | 0.0 | 447 | 1.0 | key | sensitive (values withheld); avg length 33.5 |
| claim_id | bigint | 0.0 | 223 | 0.4989 | fk |  |
| claim_movement_settlement_id | bigint | 0.0 | 447 | 1.0 | fk |  |
| claim_party_role_relationship_id | bigint | 0.0 | 447 | 1.0 | fk |  |
| currency_code | string | 0.0 | 3 | 0.0067 | dimension | native (original) currency |
| error_details | string | 0.0 | 1 | 0.0022 | dimension | single value (empty string) |
| consistency_grade | string | 0.0 | 1 | 0.0022 | dimension | single value |
| incurred_claim | decimal(18,2) | 0.0 | 436 | 0.9754 | measure |  |
| incurred_medical | decimal(18,2) | 0.0 | 1 | 0.0022 | measure | single value |
| incurred_expense | decimal(18,2) | 0.0 | 81 | 0.1812 | measure |  |
| incurred_total | decimal(18,2) | 0.0 | 447 | 1.0 | measure |  |
| paid_claim | decimal(18,2) | 0.0 | 436 | 0.9754 | measure |  |
| paid_medical | decimal(18,2) | 0.0 | 1 | 0.0022 | measure | single value |
| paid_expense | decimal(18,2) | 0.0 | 78 | 0.1745 | measure |  |
| paid_total | decimal(18,2) | 0.0 | 447 | 1.0 | measure |  |
| outstanding_claim | decimal(18,2) | 0.0 | 5 | 0.0112 | measure |  |
| outstanding_medical | decimal(18,2) | 0.0 | 1 | 0.0022 | measure | single value |
| outstanding_expense | decimal(18,2) | 0.0 | 3 | 0.0067 | measure |  |
| outstanding_total | decimal(18,2) | 0.0 | 5 | 0.0112 | measure |  |
| recovered_claim | decimal(18,2) | 0.0 | 1 | 0.0022 | measure | single value |
| recovered_medical | decimal(18,2) | 0.0 | 1 | 0.0022 | measure | single value |
| recovered_expense | decimal(18,2) | 0.0 | 1 | 0.0022 | measure | single value |
| recovered_total | decimal(18,2) | 0.0 | 1 | 0.0022 | measure | single value |
| is_inconsistent | boolean | 0.0 | 1 | 0.0022 | dimension | single value |
| is_current | boolean | 0.0 | 1 | 0.0022 | dimension | single value |
| valued_as_of | date | 0.0 | 1 | 0.0022 | date | single value |
| etl_updated_date | timestamp | 0.0 | 1 | 0.0022 | date | single value |

## Value distributions

* `currency_code`: USD 167 (37.36%), GBP 154 (34.45%), EUR 126 (28.19%)
* `incurred_claim` min 0.00, max 12000000.00, avg 54916.57
* `incurred_expense` min 0.00, max 6000.00, avg 271.33
* `incurred_total` min 0.00, max 12006000.00, avg 55187.91; sum 24,668,994.00 (all currencies mixed)
* `paid_claim` min 0.00, max 12000000.00, avg 54764.45
* `paid_expense` min 0.00, max 6000.00, avg 266.86
* `paid_total` min 0.00, max 12006000.00, avg 55031.31; sum 24,598,994.00
* `outstanding_claim`: 0.00 443 (99.11%), 29400.00 1, 11400.00 1, 19600.00 1, 7600.00 1
* `outstanding_expense`: 0.00 443 (99.11%), 600.00 2, 400.00 2
* `outstanding_total`: 0.00 443 (99.11%), 30000.00 1, 12000.00 1, 20000.00 1, 8000.00 1; sum 70,000.00
* `incurred_medical`, `paid_medical`, `outstanding_medical`, `recovered_*`: 0.00 on all 447 rows
* `is_current`: True 447 (100.0%); `is_inconsistent`: False 447 (100.0%); `consistency_grade`: High 447 (100.0%)
* `valued_as_of`: 2026-12-10 447 (100.0%)
* `etl_updated_date`: single value 2026-12-10 21:16

## Keys and joins
| column | references | orphan_rate | verified_cardinality |
|---|---|---|---|
| claim_id | crb_we_di_uat.published.loss_claims.claim_id (join `financial_detail_to_loss_claims`) | 0.0 | many_to_one |
| currency_code, valued_as_of | crb_we_di_uat.raw.fx_rates.currency_code, effective_date (as-of, rate_type = 'ECLIPSE'; join `financial_detail_to_fx_rates_asof`) | 0.0 | many_to_one |

## Coded values

* `currency_code`: USD (167), GBP (154), EUR (126) — ISO 4217 codes
* `consistency_grade`: High (447) — meaning: not confirmed
* `is_inconsistent`: False (447) — meaning: not confirmed
* `is_current`: True (447) — meaning: not confirmed (table comment: every current participation marked true)

## Lineage

upstream_tables 2, downstream_tables 3, entity_types 3, last_seen 2026-12-18 19:39:38 (system.access.table_lineage, 90 days; counts only)

## Usage

queries_30d 43, users_30d 2 (system.query.history, word-boundary rlike).
Common join/filter columns (keyword extraction over 20 distinct query shapes, approximate): JOIN ... ON: claim_id, currency_code, valued_as_of; WHERE: claim_id, currency_code, is_current, valued_as_of

## Data quality flags

* `recovered_claim`, `recovered_medical`, `recovered_expense`, `recovered_total` are 0.00 on every row: net of recoveries equals gross on this data.
* `*_medical` columns are 0.00 on every row.
* `incurred_total = paid_total + outstanding_total` holds on all 447 rows (0 exceptions).
* Amounts are in native currency (3 currencies); summing across currencies without FX conversion is not meaningful.
* No participation-type column (participation grain without a type), no general average flag, no interest split.
* Single valuation date (2026-12-10): no development history.

## Materialization signals

* multi_join: loss ratio needs this table + loss_claims + claim_policy + pas_policy (4 tables), plus fx_rates for USD.
