# Cross-System Join Proofs: marine_lr_v3 (marine_cargo_loss_ratio)

Written by session 22 (wave d2), build run 259842305386747, 2026-12-18. Read-only SQL on serverless. No row-level values from sensitive columns.

## Result: no cross-system joins

`docs/plans/de_sources.json` declares one source system, **Claims and policy sources** (schemas `crb_we_di_uat.raw` and `crb_we_di_uat.published`). All 7 tables that `docs/scope/proposed_scope.md` includes belong to it, so no pair of included tables comes from different systems. There are no candidate cross-system joins to prove. `docs/joins/joins.json` therefore lists the 7 tables and an empty `joins` array.

Every join the conformed model needs is between tables of this one system, so `scope: within_system`. Session 04 proves those joins in `docs/data_profiles/data_model_summary.md` and `docs/data_profiles/joins.json`.

| left | right | keys | normalisation | match_rate | left_orphans | right_orphans | cardinality | query_used |
|---|---|---|---|---|---|---|---|---|
| (none: one source system) | | | | | | | | |

## Included tables (checked in this session)

Row counts and key uniqueness are exact, on the full tables. They match `proposed_scope.md`.

| table | system | rows | primary key (unique, non-null) |
|---|---|---|---|
| crb_we_di_uat.published.claim_policy | Claims and policy sources | 219 | claim_policy_id |
| crb_we_di_uat.published.claims_stats_claim_lines | Claims and policy sources | 449 | (broker_claim_number, interest, kind, currency_code) |
| crb_we_di_uat.published.loss_claims | Claims and policy sources | 223 | claim_id |
| crb_we_di_uat.published.loss_claims_financial_detail | Claims and policy sources | 447 | loss_claims_financial_detail_id |
| crb_we_di_uat.raw.client_party | Claims and policy sources | 48 | party_id |
| crb_we_di_uat.raw.fx_rates | Claims and policy sources | 30312 | (currency_code, rate_type, effective_date) |
| crb_we_di_uat.raw.pas_policy | Claims and policy sources | 219 | policy_id |

Query used, per table (key list varies by row):

```sql
SELECT COUNT(*) AS n,
       COUNT(DISTINCT <key columns>) AS distinct_keys,
       SUM(CASE WHEN <every key column> IS NOT NULL THEN 0 ELSE 1 END) AS null_keys
FROM <table>;
```

Result: `distinct_keys = n` and `null_keys = 0` for all 7 tables.

## Notes for the design (session 23) and Gate 1

* The raw and published schemas are grouped as one system in `project.yaml`, although the data has two origins: the policy administration system (`raw.pas_policy`, the only premium source) and Eclipse claims (`published.loss_claims*`, `published.claim_policy`). The joins between them (policy bridge `claim_policy` to `pas_policy`; `loss_claims.client_party_id` to `client_party.party_id`; claim currency to `fx_rates`) are within-system joins measured by session 04. If the owners want PAS and Eclipse treated as separate systems, Gate 1 should change `project.yaml` `sources.systems`, rerun `init`, and rerun wave `d2`; this session would then prove those joins as cross-system.
* Session 21 already mapped the control keys to source columns (`docs/reconciliation/controls/client_incurred_claims.md`); those mappings are control-to-source, not table-to-table joins, and are not repeated here.
* No candidate data gaps from cross-system joins.
