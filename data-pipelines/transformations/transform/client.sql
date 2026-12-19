-- Transform: client. Grain: one row per party, key party_id.
-- Source: raw.client_party. Broker offices stay in this table (flagged);
-- the published dim_client and the claim rules exclude them.
-- party_name is sensitive: kept in the table, never printed in docs.

CREATE TEMPORARY VIEW client_prepared AS
SELECT
  *,
  array_compact(array(
    CASE WHEN coalesce(party_id IS NOT NULL, false) THEN NULL ELSE 'party_id_not_null' END,
    CASE WHEN coalesce(is_broker_office IS NOT NULL, false) THEN NULL ELSE 'broker_flag_present' END
  )) AS _failed_expectations
FROM (
  SELECT
    party_id,
    global_party_id,
    is_broker_office,
    trim(party_name) AS party_name
  FROM ${source_catalog}.${source_raw_schema}.client_party
  QUALIFY row_number() OVER (PARTITION BY party_id ORDER BY global_party_id) = 1
);

CREATE OR REFRESH MATERIALIZED VIEW ${catalog}.${transform_schema}.client (
  CONSTRAINT party_id_not_null EXPECT (party_id IS NOT NULL) ON VIOLATION FAIL UPDATE,
  CONSTRAINT broker_flag_present EXPECT (is_broker_office IS NOT NULL) ON VIOLATION DROP ROW
)
COMMENT 'One row per client party, broker offices flagged by is_broker_office. Key: party_id.'
AS SELECT * EXCEPT (_failed_expectations) FROM client_prepared;

CREATE OR REFRESH MATERIALIZED VIEW ${catalog}.${transform_schema}.client_quarantine
COMMENT 'client_party rows rejected by a drop or fail rule of client, with the rule names.'
AS SELECT *, current_timestamp() AS _quarantined_at
FROM client_prepared
WHERE size(_failed_expectations) > 0;
