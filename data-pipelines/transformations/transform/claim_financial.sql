-- Transform: claim_financial. Grain: one row per current financial line
-- (claim x participation x currency), key loss_claims_financial_detail_id.
-- Source: published.loss_claims_financial_detail where is_current, matched to
-- transform claim on claim_id and to transform fx_rate on currency_code.
-- USD conversion (Gate 1 fx_rate_type): native amount x rate_to_usd of
--   rate_type = ${fx_rate_type} at the latest effective_date <= valued_as_of.
-- Net incurred (Gate 1 loss_basis / recoveries_source = proceed_without):
--   incurred_total - recovered_total (recovered_total is 0 today, so net = gross).

CREATE TEMPORARY VIEW claim_financial_prepared AS
SELECT
  *,
  incurred_total * fx_rate_to_usd AS incurred_total_usd,
  net_incurred_total * fx_rate_to_usd AS net_incurred_total_usd,
  paid_total * fx_rate_to_usd AS paid_total_usd,
  outstanding_total * fx_rate_to_usd AS outstanding_total_usd,
  recovered_total * fx_rate_to_usd AS recovered_total_usd,
  array_compact(array(
    CASE WHEN coalesce(loss_claims_financial_detail_id IS NOT NULL, false) THEN NULL ELSE 'line_id_not_null' END,
    CASE WHEN coalesce(claim_found, false) THEN NULL ELSE 'claim_matched' END,
    CASE WHEN coalesce(currency_code IS NOT NULL, false) THEN NULL ELSE 'currency_present' END,
    CASE WHEN coalesce(fx_rate_to_usd IS NOT NULL AND fx_rate_to_usd > 0, false) THEN NULL ELSE 'fx_rate_found' END,
    CASE WHEN coalesce(incurred_total IS NOT NULL, false) THEN NULL ELSE 'incurred_present' END
  )) AS _failed_expectations
FROM (
  SELECT
    f.loss_claims_financial_detail_id,
    f.claim_id,
    f.claim_party_role_relationship_id,
    f.currency_code,
    f.valued_as_of,
    f.incurred_claim,
    f.incurred_medical,
    f.incurred_expense,
    f.incurred_total,
    f.paid_claim,
    f.paid_medical,
    f.paid_expense,
    f.paid_total,
    f.outstanding_claim,
    f.outstanding_medical,
    f.outstanding_expense,
    f.outstanding_total,
    f.recovered_claim,
    f.recovered_medical,
    f.recovered_expense,
    f.recovered_total,
    f.incurred_total - f.recovered_total AS net_incurred_total,
    '${fx_rate_type}' AS fx_rate_type,
    r.rate_to_usd AS fx_rate_to_usd,
    r.effective_date AS fx_rate_date,
    -- Helper columns used by the expectations below.
    c.claim_id IS NOT NULL AS claim_found,
    f.is_inconsistent
  FROM (
    SELECT
      * EXCEPT (currency_code),
      upper(trim(currency_code)) AS currency_code
    FROM ${source_catalog}.${source_published_schema}.loss_claims_financial_detail
    WHERE is_current
  ) AS f
  LEFT JOIN ${catalog}.${transform_schema}.claim AS c
    ON f.claim_id = c.claim_id
  LEFT JOIN ${catalog}.${transform_schema}.fx_rate AS r
    ON r.currency_code = f.currency_code
    AND r.rate_type = '${fx_rate_type}'
    AND r.effective_date <= f.valued_as_of
  QUALIFY row_number() OVER (
    PARTITION BY f.loss_claims_financial_detail_id
    ORDER BY r.effective_date DESC NULLS LAST, f.etl_updated_date DESC
  ) = 1
);

CREATE OR REFRESH MATERIALIZED VIEW ${catalog}.${transform_schema}.claim_financial (
  CONSTRAINT line_id_not_null EXPECT (loss_claims_financial_detail_id IS NOT NULL) ON VIOLATION FAIL UPDATE,
  CONSTRAINT claim_matched EXPECT (claim_found) ON VIOLATION DROP ROW,
  CONSTRAINT currency_present EXPECT (currency_code IS NOT NULL) ON VIOLATION DROP ROW,
  CONSTRAINT fx_rate_found EXPECT (fx_rate_to_usd IS NOT NULL AND fx_rate_to_usd > 0) ON VIOLATION DROP ROW,
  CONSTRAINT incurred_present EXPECT (incurred_total IS NOT NULL) ON VIOLATION DROP ROW,
  CONSTRAINT incurred_is_paid_plus_outstanding EXPECT (abs(incurred_total - (paid_total + outstanding_total)) <= 0.01),
  CONSTRAINT incurred_is_sum_of_parts EXPECT (abs(incurred_total - (incurred_claim + incurred_medical + incurred_expense)) <= 0.01),
  CONSTRAINT amounts_not_negative EXPECT (paid_total >= 0 AND outstanding_total >= 0 AND recovered_total >= 0),
  CONSTRAINT source_consistent EXPECT (NOT is_inconsistent),
  CONSTRAINT fx_rate_recent EXPECT (datediff(valued_as_of, fx_rate_date) <= 31)
)
COMMENT 'Current claim financial lines in native currency with net incurred and USD conversion at the ECLIPSE rate as of valued_as_of. Key: loss_claims_financial_detail_id.'
AS SELECT * EXCEPT (_failed_expectations) FROM claim_financial_prepared;

CREATE OR REFRESH MATERIALIZED VIEW ${catalog}.${transform_schema}.claim_financial_quarantine
COMMENT 'loss_claims_financial_detail rows rejected by a drop or fail rule of claim_financial, with the rule names.'
AS SELECT *, current_timestamp() AS _quarantined_at
FROM claim_financial_prepared
WHERE size(_failed_expectations) > 0;
