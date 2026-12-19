-- Transform: fx_rate. Grain: one row per (currency_code, rate_type, effective_date).
-- Source: raw.fx_rates. All four rate types are kept; consumers filter on
-- rate_type (Gate 1 fx_rate_type = ECLIPSE).

CREATE TEMPORARY VIEW fx_rate_prepared AS
SELECT
  *,
  array_compact(array(
    CASE WHEN coalesce(currency_code IS NOT NULL AND rate_type IS NOT NULL AND effective_date IS NOT NULL, false) THEN NULL ELSE 'key_present' END,
    CASE WHEN coalesce(rate_to_usd > 0, false) THEN NULL ELSE 'rate_positive' END
  )) AS _failed_expectations
FROM (
  SELECT
    upper(trim(currency_code)) AS currency_code,
    upper(trim(rate_type)) AS rate_type,
    effective_date,
    rate_to_usd
  FROM ${source_catalog}.${source_raw_schema}.fx_rates
  QUALIFY row_number() OVER (
    PARTITION BY upper(trim(currency_code)), upper(trim(rate_type)), effective_date
    ORDER BY rate_to_usd DESC
  ) = 1
);

CREATE OR REFRESH MATERIALIZED VIEW ${catalog}.${transform_schema}.fx_rate (
  CONSTRAINT key_present EXPECT (currency_code IS NOT NULL AND rate_type IS NOT NULL AND effective_date IS NOT NULL) ON VIOLATION DROP ROW,
  CONSTRAINT rate_positive EXPECT (rate_to_usd > 0) ON VIOLATION DROP ROW,
  CONSTRAINT usd_is_one EXPECT (currency_code <> 'USD' OR rate_to_usd = 1)
)
COMMENT 'Daily FX rates to USD, all rate types. Key: currency_code, rate_type, effective_date.'
AS SELECT * EXCEPT (_failed_expectations) FROM fx_rate_prepared;

CREATE OR REFRESH MATERIALIZED VIEW ${catalog}.${transform_schema}.fx_rate_quarantine
COMMENT 'fx_rates rows rejected by a drop or fail rule of fx_rate, with the rule names.'
AS SELECT *, current_timestamp() AS _quarantined_at
FROM fx_rate_prepared
WHERE size(_failed_expectations) > 0;
