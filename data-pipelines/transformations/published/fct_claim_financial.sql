-- Published: fct_claim_financial. Grain: one row per current financial line,
-- key loss_claims_financial_detail_id. Fed by transform claim_financial and claim.
-- gross_incurred is the headline loss; net_incurred = gross - recovered
-- (Gate 1 loss_basis = gross_headline_net_also).
-- claim_count is 1 on the first line of each claim and 0 on the others, so
-- SUM(claim_count) over whole claims equals COUNT(DISTINCT claim_id); use
-- COUNT(DISTINCT claim_id) when slicing by currency.

CREATE OR REFRESH MATERIALIZED VIEW ${catalog}.${published_schema}.fct_claim_financial
COMMENT 'Current claim financial lines with gross and net incurred, paid, outstanding and recovered in native currency and USD, with claim dimensions. Key: loss_claims_financial_detail_id.'
AS
SELECT
  f.loss_claims_financial_detail_id,
  f.claim_id,
  c.policy_id,
  c.underwriting_year,
  c.client_party_id,
  f.currency_code,
  c.is_general_average,
  c.conveyance_proxy,
  c.claim_status_code,
  c.accident_date,
  f.valued_as_of,
  f.fx_rate_type,
  f.fx_rate_date,
  f.fx_rate_to_usd,
  f.incurred_total AS gross_incurred,
  f.net_incurred_total AS net_incurred,
  f.paid_total AS paid,
  f.outstanding_total AS outstanding,
  f.recovered_total AS recovered,
  f.incurred_total_usd AS gross_incurred_usd,
  f.net_incurred_total_usd AS net_incurred_usd,
  f.paid_total_usd AS paid_usd,
  f.outstanding_total_usd AS outstanding_usd,
  f.recovered_total_usd AS recovered_usd,
  CASE
    WHEN row_number() OVER (PARTITION BY f.claim_id ORDER BY f.loss_claims_financial_detail_id) = 1 THEN 1
    ELSE 0
  END AS claim_count
FROM ${catalog}.${transform_schema}.claim_financial AS f
INNER JOIN ${catalog}.${transform_schema}.claim AS c
  ON f.claim_id = c.claim_id;
