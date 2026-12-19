# Data Model Summary — marine_cargo_loss_ratio (published tables)

Scope: the 5 published materialized views in `crb_we_marine_uat.dev_ethan_lee_published_v3` (the `sdk_config.json` `source_schemas` entry) built by de_pipeline. Internal `__materialization_*` tables in the schema are pipeline internals and are not profiled. Sources and transform tables are profiled in `docs/data_profiles/` (session 04), not here. All figures exact (every table < 10M rows).

## Tables
| table | rows | grain | primary_key | role | profile |
|---|---|---|---|---|---|
| crb_we_marine_uat.dev_ethan_lee_published_v3.dim_client | 45 | one row per insured client party | client_party_id | dimension | [dim_client](dim_client.md) |
| crb_we_marine_uat.dev_ethan_lee_published_v3.dim_policy | 219 | one row per PAS policy | policy_id | dimension | [dim_policy](dim_policy.md) |
| crb_we_marine_uat.dev_ethan_lee_published_v3.fct_premium | 219 | one row per policy (gross written premium) | policy_id | fact | [fct_premium](fct_premium.md) |
| crb_we_marine_uat.dev_ethan_lee_published_v3.fct_claim_financial | 447 | one row per claim x participation x currency | loss_claims_financial_detail_id | fact | [fct_claim_financial](fct_claim_financial.md) |
| crb_we_marine_uat.dev_ethan_lee_published_v3.loss_ratio_by_year_client | 216 | one row per underwriting year x client x population | underwriting_year, client_party_id, population | fact (pre-aggregated) | [loss_ratio_by_year_client](loss_ratio_by_year_client.md) |

## Entity-relationship diagram
```mermaid
erDiagram
  DIM_CLIENT ||--o{ DIM_POLICY : "client_party_id = client_party_id"
  DIM_POLICY ||--|| FCT_PREMIUM : "policy_id = policy_id"
  DIM_CLIENT ||--o{ FCT_PREMIUM : "client_party_id = client_party_id"
  DIM_POLICY ||--o{ FCT_CLAIM_FINANCIAL : "policy_id = policy_id"
  DIM_CLIENT ||--o{ FCT_CLAIM_FINANCIAL : "client_party_id = client_party_id"
  DIM_CLIENT ||--o{ LOSS_RATIO_BY_YEAR_CLIENT : "client_party_id = client_party_id"
```

## Joins
| left | right | keys | verified_cardinality | orphan_rate | query_used |
|---|---|---|---|---|---|
| crb_we_marine_uat.dev_ethan_lee_published_v3.dim_policy | crb_we_marine_uat.dev_ethan_lee_published_v3.dim_client | client_party_id = client_party_id | many_to_one | 0.0 | WITH l AS (SELECT client_party_id AS k, count(*) AS n FROM crb_we_marine_uat.dev_ethan_lee_published_v3.dim_policy GROUP BY client_party_id), r AS (SELECT client_party_id AS k, count(*) AS n FROM crb_we_marine_uat.dev_ethan_lee_published_v3.dim_client GROUP BY client_party_id) SELECT max(l.n) AS max_left_rows_per_key, max(r.n) AS max_right_rows_per_key, count(*) AS matched_keys FROM l JOIN r ON l.k = r.k |
| crb_we_marine_uat.dev_ethan_lee_published_v3.fct_premium | crb_we_marine_uat.dev_ethan_lee_published_v3.dim_policy | policy_id = policy_id | one_to_one | 0.0 | WITH l AS (SELECT policy_id AS k, count(*) AS n FROM crb_we_marine_uat.dev_ethan_lee_published_v3.fct_premium GROUP BY policy_id), r AS (SELECT policy_id AS k, count(*) AS n FROM crb_we_marine_uat.dev_ethan_lee_published_v3.dim_policy GROUP BY policy_id) SELECT max(l.n) AS max_left_rows_per_key, max(r.n) AS max_right_rows_per_key, count(*) AS matched_keys FROM l JOIN r ON l.k = r.k |
| crb_we_marine_uat.dev_ethan_lee_published_v3.fct_premium | crb_we_marine_uat.dev_ethan_lee_published_v3.dim_client | client_party_id = client_party_id | many_to_one | 0.0 | WITH l AS (SELECT client_party_id AS k, count(*) AS n FROM crb_we_marine_uat.dev_ethan_lee_published_v3.fct_premium GROUP BY client_party_id), r AS (SELECT client_party_id AS k, count(*) AS n FROM crb_we_marine_uat.dev_ethan_lee_published_v3.dim_client GROUP BY client_party_id) SELECT max(l.n) AS max_left_rows_per_key, max(r.n) AS max_right_rows_per_key, count(*) AS matched_keys FROM l JOIN r ON l.k = r.k |
| crb_we_marine_uat.dev_ethan_lee_published_v3.fct_claim_financial | crb_we_marine_uat.dev_ethan_lee_published_v3.dim_policy | policy_id = policy_id | many_to_one | 0.0 | WITH l AS (SELECT policy_id AS k, count(*) AS n FROM crb_we_marine_uat.dev_ethan_lee_published_v3.fct_claim_financial GROUP BY policy_id), r AS (SELECT policy_id AS k, count(*) AS n FROM crb_we_marine_uat.dev_ethan_lee_published_v3.dim_policy GROUP BY policy_id) SELECT max(l.n) AS max_left_rows_per_key, max(r.n) AS max_right_rows_per_key, count(*) AS matched_keys FROM l JOIN r ON l.k = r.k |
| crb_we_marine_uat.dev_ethan_lee_published_v3.fct_claim_financial | crb_we_marine_uat.dev_ethan_lee_published_v3.dim_client | client_party_id = client_party_id | many_to_one | 0.0 | WITH l AS (SELECT client_party_id AS k, count(*) AS n FROM crb_we_marine_uat.dev_ethan_lee_published_v3.fct_claim_financial GROUP BY client_party_id), r AS (SELECT client_party_id AS k, count(*) AS n FROM crb_we_marine_uat.dev_ethan_lee_published_v3.dim_client GROUP BY client_party_id) SELECT max(l.n) AS max_left_rows_per_key, max(r.n) AS max_right_rows_per_key, count(*) AS matched_keys FROM l JOIN r ON l.k = r.k |
| crb_we_marine_uat.dev_ethan_lee_published_v3.loss_ratio_by_year_client | crb_we_marine_uat.dev_ethan_lee_published_v3.dim_client | client_party_id = client_party_id | many_to_one | 0.0 | WITH l AS (SELECT client_party_id AS k, count(*) AS n FROM crb_we_marine_uat.dev_ethan_lee_published_v3.loss_ratio_by_year_client GROUP BY client_party_id), r AS (SELECT client_party_id AS k, count(*) AS n FROM crb_we_marine_uat.dev_ethan_lee_published_v3.dim_client GROUP BY client_party_id) SELECT max(l.n) AS max_left_rows_per_key, max(r.n) AS max_right_rows_per_key, count(*) AS matched_keys FROM l JOIN r ON l.k = r.k |

Pattern G results (max_left_rows_per_key / max_right_rows_per_key / matched_keys), pattern D null-key rows and pattern D2 unreferenced right keys:

| join | G result | null left keys | non-null orphans (D) | unreferenced right keys (D2) |
|---|---|---|---|---|
| dim_policy -> dim_client | 5 / 1 / 43 | 10 of 219 | 0 | 2 of 45 (0.044) |
| fct_premium -> dim_policy | 1 / 1 / 219 | 0 | 0 | 0 of 219 (0.0) |
| fct_premium -> dim_client | 5 / 1 / 43 | 10 of 219 | 0 | 2 of 45 (0.044) |
| fct_claim_financial -> dim_policy | 8 / 1 / 209 | 0 | 0 | 10 of 219 (0.046) |
| fct_claim_financial -> dim_client | 34 / 1 / 43 | 0 | 0 | 2 of 45 (0.044) |
| loss_ratio_by_year_client -> dim_client | 6 / 1 / 43 | 6 of 216 | 0 | 2 of 45 (0.044) |

orphan_rate counts non-null keys with no match. Null keys never match: use LEFT joins from the facts so premium on the 10 client-less policies is kept. The same 2 dim_client keys are unreferenced by every table. fct_claim_financial.underwriting_year and client_party_id equal dim_policy's on every joined row (0 mismatches). No direct join between fct_claim_financial and fct_premium: combine them at a shared grain (underwriting_year, client_party_id or policy_id) after aggregating each, never row to row (fan_out).

Declared constraints: none (information_schema.table_constraints returns no rows for the schema).

## Materialization candidates
| table_or_join | signals | suggested dimensions | note |
|---|---|---|---|
| fct_claim_financial + fct_premium (loss ratio) | multi_join, hot_table | underwriting_year, client_party_id, is_general_average | Aggregate each fact to the grain first, then divide; loss_ratio_by_year_client is the pipeline's version of this and can serve as a reconciliation check |
| fct_claim_financial -> dim_policy | fan_out when read from dim_policy (up to 8 rows per policy) | underwriting_year | Count claims with SUM(claim_count) or COUNT(DISTINCT claim_id) |
| all 5 tables | hot_table (tie: 1 query each in 30 days, so every table is at the cut-off) | | Small tables (<= 447 rows): no large_table signal |

## Data quality flags
| table | column | issue | impact on metric views |
|---|---|---|---|
| dim_policy, fct_premium | client_party_id | null on 10 of 219 policies (4.57%) | LEFT join to dim_client; label nulls as unknown client or premium (500,000 x 10 rows of the 136,000,000 total) is lost |
| loss_ratio_by_year_client | client_party_id | null on 6 rows (the client-less premium, claim_count 0) | Same as above |
| fct_claim_financial | claim_id | 447 rows for 223 claims (2 rows per claim for 221 claims) | Claim count = SUM(claim_count) or COUNT(DISTINCT claim_id), not COUNT(*) |
| fct_claim_financial | gross_incurred, paid, outstanding, recovered | native currency (USD, GBP, EUR mixed) | Sum only the `_usd` columns across currencies |
| fct_claim_financial | recovered, recovered_usd | 0 on every row | Gross and net incurred are identical in this data |
| loss_ratio_by_year_client | gross_loss_ratio, net_loss_ratio | per-row ratios; null on the one general_average row (premium 0) | Never SUM/AVG ratios; recompute SUM(incurred_usd) / SUM(gross_premium_usd) |
| fct_premium | gross_premium | one policy holds 25,000,000 of 136,000,000 | Client-level ratios dominated by one policy |
| dim_policy, fct_premium | underwriting_year | 2026 has 2 policies and no claims | Immature year; filter or flag in year comparisons |
| fct_claim_financial, fct_premium | valued_as_of, valuation_date, fx_rate_date | single snapshot (2026-12-10; FX 2026-11-30) | No development or as-of history; no earned or adjusted premium column |
| dim_client | client_name | sensitive (values withheld) | Do not expose values in sample questions |

## Not available
* DESCRIBE DETAIL and DESCRIBE HISTORY: EXPECT_TABLE_NOT_VIEW (all 5 tables are materialized views). Size and file count not reported; cadence from information_schema.tables.last_altered (2026-12-19 15:09 UTC, the de_pipeline update).
* system.access.table_lineage: query ran; 0 upstream / 0 downstream entries in the last 90 days for every table.
* system.query.history: query ran; 1 query by 1 user per table in 30 days, so join/filter extraction skipped (1 distinct query shape).
