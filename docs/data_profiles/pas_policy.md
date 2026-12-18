# Profile: crb_we_di_uat.raw.pas_policy

* Rows: 219 | Size: 4113 | Files: 1 | Figures: exact
* Grain: one row per policy (policy administration record, carries gross premium) | Primary key: policy_id (verified by pattern C: 0 duplicate keys, 0 null keys) | Role: fact (premium at policy grain)
* Update cadence: static load: 2 data commits (CREATE OR REPLACE TABLE, WRITE) on 2026-12-10 21:15 (DESCRIBE HISTORY, maintenance ignored); last_altered 2026-12-10 22:03
* System: Claims and policy sources | Table type: MANAGED | Declared constraints: none
* Table comment: Source-aligned synthetic pas_policy. All source grains and original fields retained. Synthetic test data. DRAFT — pending Eclipse/data-team confirmation of the documented rules.

## Columns
| column | type | null_rate | distinct | uniqueness_ratio | role | comment |
|---|---|---|---|---|---|---|
| policy_id | int | 0.0 | 219 | 1.0 | key |  |
| policy_number | string | 0.0 | 219 | 1.0 | key | alternate unique key |
| inception | date | 0.0 | 6 | 0.0274 | date | candidate underwriting year source |
| expiration | date | 0.0 | 6 | 0.0274 | date |  |
| insured_name | string | 0.0 | 44 | 0.2009 | text | sensitive (values withheld); avg length 28.9 |
| client_name | string | 0.0 | 4 | 0.0183 | text | sensitive (values withheld, conservatively: name column); avg length 17.9 |
| risk_covered | string | 0.0 | 1 | 0.0046 | dimension | single value |
| hereto_share_pct | decimal(9,4) | 0.0 | 1 | 0.0046 | measure | single value |
| gross_premium | decimal(19,4) | 0.0 | 3 | 0.0137 | measure | loss ratio denominator |
| currency_code | string | 0.0 | 1 | 0.0046 | dimension | single value |

## Value distributions

* `inception`: 2025-01-01 44 (20.09%), 2023-01-01 44 (20.09%), 2024-01-01 44 (20.09%), 2022-01-01 43 (19.63%), 2021-01-01 42 (19.18%), 2026-01-01 2 (0.91%)
* `expiration`: 2025-12-31 44 (20.09%), 2023-12-31 44 (20.09%), 2024-12-31 44 (20.09%), 2022-12-31 43 (19.63%), 2021-12-31 42 (19.18%), 2026-12-31 2 (0.91%)
* `risk_covered`: CARGO INTERNATIONAL 219 (100.0%)
* `hereto_share_pct`: 100.0000 219 (100.0%)
* `gross_premium`: 500000.0000 214 (97.72%), 1000000.0000 4 (1.83%), 25000000.0000 1 (0.46%); min 500000, max 25000000, avg 621004.57
* `currency_code`: USD 219 (100.0%)
* `policy_id` min 12021, max 500199

## Keys and joins
| column | references | orphan_rate | verified_cardinality |
|---|---|---|---|
| policy_id | referenced by crb_we_di_uat.published.claim_policy.pas_policy_id (join `claim_policy_to_pas_policy`; unreferenced rate 0.0) | n/a (one side) | one_to_one (read from the other side) |
| policy_number | referenced by crb_we_di_uat.published.claim_policy.policy_number (join `claim_policy_to_pas_policy_by_number`; unreferenced rate 0.0) | n/a (one side) | one_to_one (read from the other side) |
| policy_number | referenced by crb_we_di_uat.published.claims_stats_claim_lines.policy_number (join `claim_lines_to_pas_policy`; unreferenced rate 0.0457) | n/a (one side) | many_to_one (read from the other side) |

## Coded values

* `risk_covered`: CARGO INTERNATIONAL (219) — meaning: not confirmed
* `currency_code`: USD (219) — ISO 4217 code

## Lineage

upstream_tables 0, downstream_tables 15, entity_types 3, last_seen 2026-12-18 19:38:48 (system.access.table_lineage, 90 days; counts only)

## Usage

queries_30d 48, users_30d 2 (system.query.history, word-boundary rlike).
Common join/filter columns (keyword extraction over 20 distinct query shapes, approximate): JOIN ... ON: policy_id, inception, gross_premium, currency_code; WHERE: policy_id, inception, gross_premium, currency_code

## Data quality flags

* `hereto_share_pct` has a single value (100.0000): share adjustment has no effect on this data.
* `currency_code` is USD on every policy: premium is available in USD only (no original-currency premium).
* `gross_premium` has one outlier policy at 25,000,000 (all others 500,000 or 1,000,000).
* No deposit vs adjusted premium distinction (single `gross_premium` column).

## Materialization signals

* hot_table (top 2 of 7 by queries_30d)
* fan_out: premium is at policy grain; joining it to claims (many_to_one from the claim side) and summing premium would double count.
