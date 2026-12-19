# Session G1 (wave d4): Record Gate 1 answers, round 1

Build run 998160774028158, branch `development` (Git folder at c4539b5, wave d4 sync up to date).

## Outcome
Gate 1 round 1 (`reviews/gate1-design/round-1/questions.yaml`) is complete and signed off (`approve: true`, ethan.lee@databricks.com, 2026-12-19). Recorded all 14 answers in the new ledger `reviews/decisions.yaml`. Before this run the ledger did not exist, so no earlier decision needed `supersedes`.

## Decisions recorded (all match the recommendation)
* source_table_scope: 7 tables included (pas_policy, claim_policy, loss_claims, loss_claims_financial_detail, claims_stats_claim_lines, client_party, fx_rates). 5 excluded (claims_stats_policy_summary, contract_check_results, report_parse_results, test_results, eclipse_loss).
* system_grouping: one_system. The round has no cross_system_joins question because docs/joins/joins.json has 0 cross-system joins.
* underwriting_year_basis: policy_inception_year. loss_basis: gross_headline_net_also. premium_basis: gross_premium_as_recorded. fx_rate_type: ECLIPSE.
* general_average_rule: claim_with_ga_interest_line. conveyance_source: location_as_proxy. premium_client_attribution: unattributed_client_row.
* Data gaps recoveries_source, adjusted_premium_source, premium_original_currency and conveyance_data: proceed_without. The requests to their owners stay open, as the sign-off comment says.
* Finding client_incurred_claims_reproduced: accept.

## Checks
* Branch is development, not main: pass.
* The sheet validates against review_questions.schema.json (SDK 0.1.8): pass.
* Completeness: every confirm_list item answered, every choice answer is one of its options, no data_gap is `provided` without a location, the finding is answered, and sign_off has approve/answered_by/answered_on: pass.
* Ledger read back from disk validates against decisions.schema.json (`erd._ledger_problems` returns []): pass.
* The ledger has one entry per answered question (14 of 14, same order as the sheet): pass.

## Notes
* No joins.json was edited (plan G task 2).
* I made no Git commands, deploys or SQL. The SDK wheel 0.1.8 was installed only in the scratch Python session, for validation.
* Requests: none.
