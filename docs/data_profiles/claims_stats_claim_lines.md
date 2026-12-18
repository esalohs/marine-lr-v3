# Profile: crb_we_di_uat.published.claims_stats_claim_lines

* Rows: 449 | Size: n/a (materialized view) | Files: n/a | Figures: exact
* Grain: one row per claim line: broker claim x interest x kind x currency | Primary key: broker_claim_number, interest, kind, currency_code (verified by pattern C: 0 duplicate keys, 0 null keys) | Role: fact
* Update cadence: pipeline materialized view, last refresh 2026-12-10 21:16 (information_schema.tables.last_altered; DESCRIBE HISTORY not supported on materialized views)
* System: Claims and policy sources | Table type: MATERIALIZED_VIEW | Declared constraints: none
* Table comment: Report-ready interest/kind/currency lines using Appendix C; use the TVF for a requested as-at date. Synthetic test data. DRAFT — pending Eclipse/data-team confirmation of the documented rules.

## Columns
| column | type | null_rate | distinct | uniqueness_ratio | role | comment |
|---|---|---|---|---|---|---|
| policy_number | string | 0.0 | 209 | 0.4655 | fk |  |
| policy_inception | date | 0.0 | 5 | 0.0111 | date |  |
| policy_expiration | date | 0.0 | 5 | 0.0111 | date |  |
| client_name | string | 0.0 | 4 | 0.0089 | text | sensitive (values withheld, conservatively: name column); avg length 17.2 |
| insured_name | string | 0.0 | 43 | 0.0958 | text | sensitive (values withheld); avg length 28.2 |
| hereto_share_pct | decimal(9,4) | 0.0 | 1 | 0.0022 | measure | single value |
| risk_covered | string | 0.0 | 1 | 0.0022 | dimension | single value |
| broker_claim_number | string | 0.0 | 223 | 0.4967 | key |  |
| claim_status | string | 0.0 | 2 | 0.0045 | dimension |  |
| loss_date | date | 0.0 | 5 | 0.0111 | date |  |
| location | string | 0.0 | 2 | 0.0045 | dimension | possible conveyance/voyage hint |
| description | string | 0.0 | 2 | 0.0045 | text | sensitive (values withheld); avg length 32.0 |
| source_client_name | string | 0.0 | 45 | 0.1002 | text | sensitive (values withheld, conservatively: name column); avg length 23.2 |
| interest | string | 0.0 | 3 | 0.0067 | key |  |
| kind | string | 0.0 | 2 | 0.0045 | key |  |
| currency_code | string | 0.0 | 3 | 0.0067 | key |  |
| settled | decimal(19,4) | 0.0 | 265 | 0.5902 | measure |  |
| outstanding | decimal(19,4) | 0.0 | 4 | 0.0089 | measure |  |

## Value distributions

* `policy_inception`: 2024-01-01 93 (20.71%), 2025-01-01 92 (20.49%), 2023-01-01 90 (20.04%), 2021-01-01 88 (19.6%), 2022-01-01 86 (19.15%)
* `policy_expiration`: 2024-12-31 93 (20.71%), 2025-12-31 92 (20.49%), 2023-12-31 90 (20.04%), 2021-12-31 88 (19.6%), 2022-12-31 86 (19.15%)
* `hereto_share_pct`: 100.0000 449 (100.0%)
* `risk_covered`: CARGO INTERNATIONAL 449 (100.0%)
* `claim_status`: Closed 443 (98.66%), Open 6 (1.34%)
* `loss_date`: 2024-02-15 93 (20.71%), 2025-02-15 92 (20.49%), 2023-02-15 90 (20.04%), 2021-02-15 88 (19.6%), 2022-02-15 86 (19.15%)
* `location`: Canada to Finland 225 (50.11%), Fictional Harbour Terminal 224 (49.89%)
* `interest`: expenses 225 (50.11%), cargo 223 (49.67%), general average 1 (0.22%)
* `kind`: Claim 226 (50.33%), Fee 223 (49.67%)
* `currency_code`: USD 168 (37.42%), GBP 155 (34.52%), EUR 126 (28.06%)
* `settled` min 0.0000, max 20000000.0000, avg 54786.18
* `outstanding`: 0.0000 445 (99.11%), 1000.0000 2 (0.45%), 49000.0000 1 (0.22%), 19000.0000 1 (0.22%); max 49000.0000

## Keys and joins
| column | references | orphan_rate | verified_cardinality |
|---|---|---|---|
| broker_claim_number | crb_we_di_uat.published.loss_claims.broker_claim_number (join `claim_lines_to_loss_claims`) | 0.0 | many_to_one |
| policy_number | crb_we_di_uat.raw.pas_policy.policy_number (join `claim_lines_to_pas_policy`) | 0.0 | many_to_one |

## Coded values

* `interest`: expenses (225), cargo (223), general average (1) — meaning: not confirmed (glossary term General Average; the only structured GA marker in the included tables)
* `kind`: Claim (226), Fee (223) — meaning: not confirmed
* `claim_status`: Closed (443), Open (6) — meaning: not confirmed (glossary term Claim Status)
* `location`: Canada to Finland (225), Fictional Harbour Terminal (224) — meaning: not confirmed (a route vs a storage location; candidate conveyance source for Gate 1)
* `risk_covered`: CARGO INTERNATIONAL (449) — meaning: not confirmed
* `currency_code`: USD (168), GBP (155), EUR (126) — ISO 4217 codes

## Lineage

upstream_tables 2, downstream_tables 1, entity_types 3, last_seen 2026-12-18 19:38:59 (system.access.table_lineage, 90 days; counts only)

## Usage

queries_30d 4, users_30d 1 (system.query.history, word-boundary rlike).
Common join/filter columns: skipped (usage sample not diverse: 4 distinct query shapes)

## Data quality flags

* `hereto_share_pct` has a single value (100.0000).
* Same claims as loss_claims_financial_detail at a different grain (interest x kind x currency): use for the GA/interest split, not as a second measure source (double counting).
* Policy inception covers 2021-2025 only (209 policies with claims); the 10 nil-claim policies are not here.

## Materialization signals

* fan_out: up to 4 lines per claim and 8 per policy; summing policy-level values through this table double counts.
