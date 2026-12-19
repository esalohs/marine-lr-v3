-- Published: dim_client. Grain: one row per insured client, key client_party_id.
-- Fed by transform client; broker offices are excluded. Premium of policies
-- with no claims has a null client_party_id downstream (the unattributed client
-- row, Gate 1 premium_client_attribution = unattributed_client_row); it has no
-- dim_client row.

CREATE OR REFRESH MATERIALIZED VIEW ${catalog}.${published_schema}.dim_client
COMMENT 'Insured clients, broker offices excluded. Key: client_party_id.'
AS
SELECT
  party_id AS client_party_id,
  party_name AS client_name,
  global_party_id
FROM ${catalog}.${transform_schema}.client
WHERE NOT is_broker_office;
