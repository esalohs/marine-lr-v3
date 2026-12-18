# Profile: crb_we_di_uat.raw.fx_rates

* Rows: 30312 | Size: 26484 | Files: 8 | Figures: exact
* Grain: one row per currency x rate type x effective date | Primary key: currency_code, rate_type, effective_date (verified by pattern C: 0 duplicate keys, 0 null keys) | Role: reference
* Update cadence: static load: 2 data commits (CREATE OR REPLACE TABLE, WRITE) on 2026-12-10 21:15 (DESCRIBE HISTORY, maintenance ignored); last_altered 2026-12-10 22:03
* System: Claims and policy sources | Table type: MANAGED | Declared constraints: none
* Table comment: Source-aligned synthetic fx_rates. All source grains and original fields retained. Synthetic test data. DRAFT — pending Eclipse/data-team confirmation of the documented rules.

## Columns
| column | type | null_rate | distinct | uniqueness_ratio | role | comment |
|---|---|---|---|---|---|---|
| currency_code | string | 0.0 | 3 | 0.0001 | key |  |
| rate_type | string | 0.0 | 4 | 0.0001 | key |  |
| effective_date | date | 0.0 | 2526 | 0.0833 | key | daily |
| rate_to_usd | decimal(19,8) | 0.0 | 9 | 0.0003 | measure | multiply native amount to get USD |

## Value distributions

* `currency_code`: USD 10104 (33.33%), GBP 10104 (33.33%), EUR 10104 (33.33%)
* `rate_type`: ECLIPSE 7578 (25.0%), CLOSE 7578 (25.0%), CRRNT 7578 (25.0%), AVG 7578 (25.0%)
* `effective_date` min 2020-01-01, max 2026-11-30
* `rate_to_usd`: 1.00000000 10104 (33.33%), 1.08782000 2526 (8.33%), 1.09000000 2526 (8.33%), 1.09218000 2526 (8.33%), 1.27000000 2526 (8.33%), 1.26746000 2526 (8.33%), 1.09109000 2526 (8.33%), 1.27254000 2526 (8.33%), 1.27127000 2526 (8.33%); min 1.0, max 1.27254

## Keys and joins
| column | references | orphan_rate | verified_cardinality |
|---|---|---|---|
| currency_code, effective_date (as-of, rate_type = 'ECLIPSE') | referenced by crb_we_di_uat.published.loss_claims_financial_detail.currency_code, valued_as_of (join `financial_detail_to_fx_rates_asof`; unreferenced currency rate 0.0) | n/a (one side) | many_to_one (read from the other side) |

## Coded values

* `currency_code`: USD (10104), GBP (10104), EUR (10104) — ISO 4217 codes
* `rate_type`: ECLIPSE (7578), CLOSE (7578), CRRNT (7578), AVG (7578) — meaning: not confirmed (claims_stats_policy_summary uses ECLIPSE)

## Lineage

upstream_tables 0, downstream_tables 3, entity_types 3, last_seen 2026-12-18 19:38:50 (system.access.table_lineage, 90 days; counts only)

## Usage

queries_30d 42, users_30d 2 (system.query.history, word-boundary rlike).
Common join/filter columns (keyword extraction over 20 distinct query shapes, approximate): JOIN ... ON: currency_code, rate_type, effective_date, rate_to_usd; WHERE: currency_code, rate_type, effective_date, rate_to_usd

## Data quality flags

* Rates end 2026-11-30, before the claims valuation date 2026-12-10: the as-of lookup picks 2026-11-30 for every financial row.
* Each currency/rate type has one constant rate over the whole period (9 distinct rate values = 1 USD + 2 currencies x 4 rate types): synthetic data.

## Materialization signals

none (row count far below the 10M large_table threshold)
