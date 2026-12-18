## Entity-relationship diagram

Generated from joins.json. Interactive version with measures and SQL: [erd.html](erd.html).
```mermaid
erDiagram
  CLAIM_POLICY {
    key claim_policy_id PK
  }
  CLAIMS_STATS_CLAIM_LINES {
    key broker_claim_number PK
    key interest PK
    key kind PK
    key currency_code PK
  }
  LOSS_CLAIMS {
    key claim_id PK
  }
  LOSS_CLAIMS_FINANCIAL_DETAIL {
    key loss_claims_financial_detail_id PK
  }
  CLIENT_PARTY {
    key party_id PK
  }
  FX_RATES {
    key currency_code PK
    key rate_type PK
    key effective_date PK
  }
  PAS_POLICY {
    key policy_id PK
  }
  LOSS_CLAIMS }o--|| CLAIM_POLICY : "claim_policy_id = claim_policy_id"
  LOSS_CLAIMS }o--|| CLIENT_PARTY : "client_party_id = party_id"
  LOSS_CLAIMS_FINANCIAL_DETAIL }o--|| LOSS_CLAIMS : "claim_id = claim_id"
  CLAIM_POLICY ||--|| PAS_POLICY : "pas_policy_id = policy_id"
  CLAIM_POLICY ||--|| PAS_POLICY : "policy_number = policy_number"
  CLAIMS_STATS_CLAIM_LINES }o--|| LOSS_CLAIMS : "broker_claim_number = broker_claim_number"
  CLAIMS_STATS_CLAIM_LINES }o--|| PAS_POLICY : "policy_number = policy_number"
  LOSS_CLAIMS_FINANCIAL_DETAIL }o--|| FX_RATES : "currency_code = currency_code"
```
