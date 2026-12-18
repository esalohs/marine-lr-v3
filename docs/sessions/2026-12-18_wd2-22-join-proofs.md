# Session 22 (wave d2): Cross-system join proofs

Build run 259842305386747, branch `development` (repos API: Git folder on `development`, head 24cb058). Mode edit + allow_execute. Read-only SQL on serverless; no Git, no DDL. SDK `genie_ontology_modeled_knowledge_sdk` 0.1.8 installed from the `releases/0.1.8` wheel (`__version__` 0.1.8).

## What was done

* Read the manifest session, plan 22, PROJECT_MEMORY, plan INDEX, `de_sources.json`, `inputs_report.md`, `docs/scope/proposed_scope.md` (session 20), `docs/reconciliation/controls/` (session 21) and the session 20 and 21 summaries.
* Candidate cross-system joins: none. `de_sources.json` declares one system, `Claims and policy sources` (schemas `crb_we_di_uat.raw` and `crb_we_di_uat.published`), and all 7 included tables belong to it. Every join the model needs is `within_system` and belongs to session 04.
* Re-checked the 7 included tables on the full data: `COUNT(*)`, distinct key count, null keys. The results match `proposed_scope.md`: claim_policy 219, claims_stats_claim_lines 449, loss_claims 223, loss_claims_financial_detail 447, client_party 48, fx_rates 30312, pas_policy 219. Every primary key is unique and has no nulls.
* Wrote `docs/joins/join_proofs.md`, which records that there are no cross-system joins, why, the table check and its SQL, and notes for session 23 and Gate 1.
* Wrote `docs/joins/joins.json` with 7 tables, `joins: []` and `produced_by.session` "22". The schema needs at least one table, so the 7 included tables are listed.

## Decisions and findings

* The project groups raw and published as one system, although the data has two origins: PAS (`raw.pas_policy`, the only premium source) and Eclipse claims (`published.loss_claims*`). If Gate 1 wants them treated as separate systems, it must change `project.yaml` `sources.systems`, rerun `init` and rerun d2. Session 22 would then prove the policy, client and FX joins as cross-system.
* Assumption: session 04 uses the same system name and the same grain, primary key and row counts for these tables. Session 04 runs in parallel, so its profiles were not available to compare.

## Files

* `docs/joins/join_proofs.md` (created)
* `docs/joins/joins.json` (created)

## Checks

* `genie_ontology_modeled_knowledge_sdk.joins.load("docs/joins/joins.json")`: pass (7 tables, 0 joins, one system)
* Every candidate cross-system join has a row with numbers and the query: pass (there are no candidates; one system)
* `many_to_many` notes: not applicable (no joins)
* No row-level values from sensitive columns: pass (counts only)
* joins.json has the same joins as join_proofs.md: pass (both have none)

## Requests

None. For session 23: there are no cross-system joins. Use session 04's within-system joins for the model, and add the one-system grouping to the Gate 1 confirm list.
