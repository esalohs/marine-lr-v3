-- Transform: policy. Grain: one row per policy, key policy_id.
-- Sources: raw.pas_policy, matched one-to-one to published.claim_policy on
-- claim_policy.pas_policy_id = pas_policy.policy_id.
-- Underwriting year = year(pas_policy.inception) (Gate 1 underwriting_year_basis).
-- Premium = pas_policy.gross_premium as recorded (Gate 1 premium_basis).
-- Client and insured name columns are not carried.

CREATE TEMPORARY VIEW policy_prepared AS
SELECT
  *,
  array_compact(array(
    CASE WHEN coalesce(policy_id IS NOT NULL, false) THEN NULL ELSE 'policy_id_not_null' END,
    CASE WHEN coalesce(gross_premium IS NOT NULL AND gross_premium >= 0, false) THEN NULL ELSE 'premium_present' END,
    CASE WHEN coalesce(inception <= expiration, false) THEN NULL ELSE 'dates_ordered' END,
    CASE WHEN coalesce(premium_currency_code IS NOT NULL, false) THEN NULL ELSE 'premium_currency_present' END
  )) AS _failed_expectations
FROM (
  SELECT
    p.policy_id,
    cp.claim_policy_id,
    upper(trim(p.policy_number)) AS policy_number,
    p.inception,
    p.expiration,
    year(p.inception) AS underwriting_year,
    cp.policy_effective_date,
    p.gross_premium,
    upper(trim(p.currency_code)) AS premium_currency_code,
    p.hereto_share_pct,
    upper(trim(p.risk_covered)) AS risk_covered
  FROM ${source_catalog}.${source_raw_schema}.pas_policy AS p
  LEFT JOIN ${source_catalog}.${source_published_schema}.claim_policy AS cp
    ON cp.pas_policy_id = p.policy_id
  QUALIFY row_number() OVER (PARTITION BY p.policy_id ORDER BY cp.claim_policy_id) = 1
);

CREATE OR REFRESH MATERIALIZED VIEW ${catalog}.${transform_schema}.policy (
  CONSTRAINT policy_id_not_null EXPECT (policy_id IS NOT NULL) ON VIOLATION FAIL UPDATE,
  CONSTRAINT premium_present EXPECT (gross_premium IS NOT NULL AND gross_premium >= 0) ON VIOLATION DROP ROW,
  CONSTRAINT premium_not_zero EXPECT (gross_premium <> 0),
  CONSTRAINT dates_ordered EXPECT (inception <= expiration) ON VIOLATION DROP ROW,
  CONSTRAINT premium_currency_present EXPECT (premium_currency_code IS NOT NULL) ON VIOLATION DROP ROW,
  CONSTRAINT claim_policy_matched EXPECT (claim_policy_id IS NOT NULL),
  CONSTRAINT underwriting_year_agrees EXPECT (year(inception) = year(policy_effective_date)),
  CONSTRAINT full_share EXPECT (hereto_share_pct = 100)
)
COMMENT 'One row per PAS policy with its claim_policy_id, underwriting year (year of inception) and gross premium as recorded. Key: policy_id.'
AS SELECT * EXCEPT (_failed_expectations) FROM policy_prepared;

CREATE OR REFRESH MATERIALIZED VIEW ${catalog}.${transform_schema}.policy_quarantine
COMMENT 'pas_policy rows rejected by a drop or fail rule of policy, with the rule names.'
AS SELECT *, current_timestamp() AS _quarantined_at
FROM policy_prepared
WHERE size(_failed_expectations) > 0;
