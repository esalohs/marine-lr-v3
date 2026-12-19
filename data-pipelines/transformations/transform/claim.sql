-- Transform: claim. Grain: one row per claim, key claim_id.
-- Sources: published.loss_claims, matched to transform policy on
-- claim_policy_id, to transform client on client_party_id = party_id, and
-- enriched from published.claims_stats_claim_lines on broker_claim_number.
-- General average (Gate 1 general_average_rule = claim_with_ga_interest_line):
--   a claim is GA when it has a claim line with interest = 'general average'.
-- Conveyance (Gate 1 conveyance_source = location_as_proxy): the claim-line
--   location is carried as conveyance_proxy; when a claim has both a route and a
--   terminal location, the route value (a value containing ' to ') is used and
--   both values are kept in locations.
-- Free-text columns (description, litigation_description, claimant_name) are not carried.

CREATE TEMPORARY VIEW claim_lines_by_claim AS
SELECT
  broker_claim_number,
  bool_or(interest = 'general average') AS is_general_average,
  array_sort(collect_set(trim(location))) AS locations
FROM ${source_catalog}.${source_published_schema}.claims_stats_claim_lines
GROUP BY broker_claim_number;

CREATE TEMPORARY VIEW claim_prepared AS
SELECT
  *,
  array_compact(array(
    CASE WHEN coalesce(claim_id IS NOT NULL, false) THEN NULL ELSE 'claim_id_not_null' END,
    CASE WHEN coalesce(policy_id IS NOT NULL, false) THEN NULL ELSE 'policy_matched' END,
    CASE WHEN coalesce(client_found, false) THEN NULL ELSE 'client_matched' END,
    CASE WHEN coalesce(NOT client_is_broker_office, false) THEN NULL ELSE 'client_not_broker_office' END,
    CASE WHEN coalesce(accident_date IS NOT NULL, false) THEN NULL ELSE 'accident_date_present' END
  )) AS _failed_expectations
FROM (
  SELECT
    lc.claim_id,
    lc.broker_claim_number,
    lc.carrier_claim_number,
    p.policy_id,
    p.underwriting_year,
    lc.client_party_id,
    lc.accident_date,
    lc.close_date,
    trim(lc.claim_status_code) AS claim_status_code,
    trim(lc.coverage_type) AS coverage_type,
    coalesce(l.is_general_average, false) AS is_general_average,
    CASE
      WHEN size(l.locations) > 1
        THEN coalesce(try_element_at(filter(l.locations, x -> x LIKE '% to %'), 1), try_element_at(l.locations, 1))
      ELSE try_element_at(l.locations, 1)
    END AS conveyance_proxy,
    coalesce(l.locations, CAST(array() AS ARRAY<STRING>)) AS locations,
    -- Helper columns used by the expectations below.
    p.inception AS policy_inception,
    p.expiration AS policy_expiration,
    c.party_id IS NOT NULL AS client_found,
    c.is_broker_office AS client_is_broker_office,
    lc.is_inconsistent
  FROM ${source_catalog}.${source_published_schema}.loss_claims AS lc
  LEFT JOIN ${catalog}.${transform_schema}.policy AS p
    ON lc.claim_policy_id = p.claim_policy_id
  LEFT JOIN ${catalog}.${transform_schema}.client AS c
    ON lc.client_party_id = c.party_id
  LEFT JOIN claim_lines_by_claim AS l
    ON lc.broker_claim_number = l.broker_claim_number
  QUALIFY row_number() OVER (PARTITION BY lc.claim_id ORDER BY lc.etl_updated_date DESC) = 1
);

CREATE OR REFRESH MATERIALIZED VIEW ${catalog}.${transform_schema}.claim (
  CONSTRAINT claim_id_not_null EXPECT (claim_id IS NOT NULL) ON VIOLATION FAIL UPDATE,
  CONSTRAINT policy_matched EXPECT (policy_id IS NOT NULL) ON VIOLATION DROP ROW,
  CONSTRAINT client_matched EXPECT (client_found) ON VIOLATION DROP ROW,
  CONSTRAINT client_not_broker_office EXPECT (NOT client_is_broker_office) ON VIOLATION DROP ROW,
  CONSTRAINT accident_date_present EXPECT (accident_date IS NOT NULL) ON VIOLATION DROP ROW,
  CONSTRAINT closed_after_accident EXPECT (close_date IS NULL OR close_date >= accident_date),
  CONSTRAINT accident_in_policy_period EXPECT (accident_date BETWEEN policy_inception AND policy_expiration),
  CONSTRAINT source_consistent EXPECT (NOT is_inconsistent),
  CONSTRAINT status_present EXPECT (claim_status_code IS NOT NULL)
)
COMMENT 'One row per claim with its policy, underwriting year, insured client, general average flag and conveyance proxy (claim-line location). Key: claim_id.'
AS SELECT * EXCEPT (_failed_expectations) FROM claim_prepared;

CREATE OR REFRESH MATERIALIZED VIEW ${catalog}.${transform_schema}.claim_quarantine
COMMENT 'loss_claims rows rejected by a drop or fail rule of claim, with the rule names.'
AS SELECT *, current_timestamp() AS _quarantined_at
FROM claim_prepared
WHERE size(_failed_expectations) > 0;
