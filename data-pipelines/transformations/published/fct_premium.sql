-- Published: fct_premium. Grain: one row per policy, key policy_id.
-- Fed by transform policy, claim (client via dim_policy logic) and fx_rate.
-- Premium = gross premium as recorded (Gate 1 premium_basis; no adjusted
-- premium or original-currency premium source, Gate 1 proceed_without).
-- USD: rate_type = ${fx_rate_type} at the latest effective_date on or before the
-- valuation date (max valued_as_of of transform claim_financial).
-- Policies with no claims have a null client_party_id (unattributed client row).

CREATE OR REFRESH MATERIALIZED VIEW ${catalog}.${published_schema}.fct_premium
COMMENT 'Gross premium as recorded per policy, in premium currency and USD (ECLIPSE rate at the valuation date). Key: policy_id.'
AS
WITH valuation AS (
  SELECT coalesce(max(valued_as_of), current_date()) AS valuation_date
  FROM ${catalog}.${transform_schema}.claim_financial
)
SELECT
  p.policy_id,
  p.underwriting_year,
  pc.client_party_id,
  p.premium_currency_code,
  p.gross_premium,
  p.gross_premium * r.rate_to_usd AS gross_premium_usd,
  '${fx_rate_type}' AS fx_rate_type,
  r.rate_to_usd AS fx_rate_to_usd,
  r.effective_date AS fx_rate_date,
  v.valuation_date,
  1 AS policy_count
FROM ${catalog}.${transform_schema}.policy AS p
CROSS JOIN valuation AS v
LEFT JOIN policy_client AS pc
  ON p.policy_id = pc.policy_id
LEFT JOIN ${catalog}.${transform_schema}.fx_rate AS r
  ON r.currency_code = p.premium_currency_code
  AND r.rate_type = '${fx_rate_type}'
  AND r.effective_date <= v.valuation_date
QUALIFY row_number() OVER (PARTITION BY p.policy_id ORDER BY r.effective_date DESC NULLS LAST) = 1;
