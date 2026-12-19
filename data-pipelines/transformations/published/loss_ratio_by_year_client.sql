-- Published: loss_ratio_by_year_client.
-- Grain: underwriting_year x client_party_id x population
--   (population = 'general_average' | 'non_general_average').
-- Fed by fct_premium and fct_claim_financial (one system, Gate 1 system_grouping).
-- Premium is counted once per policy, in the non_general_average row; premium
-- of policies with no claims sits on the null client_party_id row (unattributed).
-- Ratios are USD incurred / USD gross premium; null where premium is 0 or absent.

CREATE OR REFRESH MATERIALIZED VIEW ${catalog}.${published_schema}.loss_ratio_by_year_client
COMMENT 'Gross and net loss ratio (USD) by underwriting year, client and general average population. Premium sits on the non_general_average row.'
AS
WITH claims AS (
  SELECT
    underwriting_year,
    client_party_id,
    CASE WHEN is_general_average THEN 'general_average' ELSE 'non_general_average' END AS population,
    sum(gross_incurred_usd) AS gross_incurred_usd,
    sum(net_incurred_usd) AS net_incurred_usd,
    count(DISTINCT claim_id) AS claim_count
  FROM ${catalog}.${published_schema}.fct_claim_financial
  GROUP BY ALL
),
premium AS (
  SELECT
    underwriting_year,
    client_party_id,
    'non_general_average' AS population,
    sum(gross_premium_usd) AS gross_premium_usd,
    sum(policy_count) AS policy_count
  FROM ${catalog}.${published_schema}.fct_premium
  GROUP BY ALL
),
joined AS (
  SELECT
    coalesce(c.underwriting_year, p.underwriting_year) AS underwriting_year,
    coalesce(c.client_party_id, p.client_party_id) AS client_party_id,
    coalesce(c.population, p.population) AS population,
    coalesce(c.gross_incurred_usd, 0) AS gross_incurred_usd,
    coalesce(c.net_incurred_usd, 0) AS net_incurred_usd,
    coalesce(p.gross_premium_usd, 0) AS gross_premium_usd,
    coalesce(c.claim_count, 0) AS claim_count,
    coalesce(p.policy_count, 0) AS policy_count
  FROM claims AS c
  FULL OUTER JOIN premium AS p
    ON c.underwriting_year <=> p.underwriting_year
    AND c.client_party_id <=> p.client_party_id
    AND c.population = p.population
)
SELECT
  underwriting_year,
  client_party_id,
  population,
  gross_incurred_usd,
  net_incurred_usd,
  gross_premium_usd,
  try_divide(gross_incurred_usd, gross_premium_usd) AS gross_loss_ratio,
  try_divide(net_incurred_usd, gross_premium_usd) AS net_loss_ratio,
  claim_count,
  policy_count
FROM joined;
