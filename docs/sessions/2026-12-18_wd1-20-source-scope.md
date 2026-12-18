# Session 20 (wave d1): Source inventory and scope proposal

Build run 9015116680431, branch `development` (confirmed from `.git/HEAD`), mode edit + allow_execute. Read-only SQL on serverless; no Git, no DDL, no SDK install needed.

## What was done

* Read `docs/inputs_report.md` (12 tables, one system), `docs/plans/de_sources.json` (request, controls), plan 20, `PROJECT_MEMORY.md`, plan INDEX and the session 01 summary. `reviews/decisions.yaml` does not exist, so no pinned `source_table_scope`.
* Profiled all 12 tables: column metadata from `crb_we_di_uat.information_schema` (tables, columns; scoped to schemas `raw`, `published`), `COUNT(*)`, distinct and null counts on id/key/number columns and on composite candidate keys, `MIN`/`MAX` of every date/timestamp column, `GROUP BY` counts on low-cardinality code columns, recovery sums, a general-average text count, a conveyance term search, and nil-claim policies by effective year.
* Skipped 5 pipeline-internal `__materialization_mat_*` tables (not in the inputs report).
* Wrote `docs/scope/proposed_scope.md`: 7 include (claim_policy, claims_stats_claim_lines, loss_claims, loss_claims_financial_detail, client_party, fx_rates, pas_policy), 5 exclude (claims_stats_policy_summary, contract_check_results, report_parse_results, test_results, eclipse_loss), each with a reason, plus a profiling-detail table and 7 open questions.

## Findings and decisions

* No conveyance attribute exists in any source table (single-valued risk/claim type columns; no conveyance terms in text). Open question 1.
* Recoveries are zero in both the published financial detail and raw Eclipse. Net of recoveries equals gross on this data. Open question 2.
* General average: no structured flag; 1 `interest = 'general average'` line in `claims_stats_claim_lines`, 14 raw movement rows (2 claims) mention it in the description. Open question 3.
* Premium is USD only (`pas_policy.currency_code` all USD). Open question 4.
* `eclipse_loss` excluded as a raw duplicate of the curated published claim tables, but it alone has `ParticipationType` and the GA text; Gate 1 may want it included (open questions 3 and 6).
* `claims_stats_policy_summary` excluded as a precomputed USD report output; suggested as a reconciliation cross-check.

## Files

* `docs/scope/proposed_scope.md` (created)

## Checks

* Every table in `docs/inputs_report.md` appears once with include/exclude and a reason (12 of 12): pass
* Every row count and key claim comes from a query run in this session: pass
* No row-level values from sensitive columns (only counts and code-column values): pass

## Requests

None. For session 23 / Gate 1: put the 7 open questions and the include/exclude list in the Gate 1 confirm list; session 21 should confirm the underwriting-year derivation used by the `client_incurred_claims` control.
