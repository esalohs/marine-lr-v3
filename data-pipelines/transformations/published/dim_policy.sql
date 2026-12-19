-- Published: dim_policy. Grain: one row per policy, key policy_id.
-- Fed by transform policy and transform claim. client_party_id comes from the
-- policy's claims; policies with no claims have a null client_party_id
-- (Gate 1 premium_client_attribution = unattributed_client_row).

CREATE TEMPORARY VIEW policy_client AS
SELECT
  policy_id,
  min(client_party_id) AS client_party_id,
  count(DISTINCT client_party_id) AS client_count,
  count(*) AS claim_count
FROM ${catalog}.${transform_schema}.claim
GROUP BY policy_id;

CREATE OR REFRESH MATERIALIZED VIEW ${catalog}.${published_schema}.dim_policy
COMMENT 'One row per policy with underwriting year (year of inception), period, premium currency and the insured client from its claims (null when the policy has no claims). Key: policy_id.'
AS
SELECT
  p.policy_id,
  p.policy_number,
  p.underwriting_year,
  p.inception,
  p.expiration,
  p.premium_currency_code,
  p.risk_covered,
  pc.client_party_id,
  pc.policy_id IS NOT NULL AS has_claims
FROM ${catalog}.${transform_schema}.policy AS p
LEFT JOIN policy_client AS pc
  ON p.policy_id = pc.policy_id;
