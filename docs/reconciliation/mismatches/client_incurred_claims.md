# Mismatches: client_incurred_claims

Session 26 (wave d7), build run 998160774028158, 2026-12-19. Counts only, no row values.

Mismatch groups: 0.

* Keys mismatched on incurred, paid or outstanding: 0 of 220.
* Keys missing in published: 0. Keys missing in the control: 0.
* Largest key difference: 0.00 on every measure.

Causes checked and ruled out (counts from this session):

* Quarantined rows: 0 in every quarantine table, so no rows were removed before publishing.
* Unmatched joins: 0 published rows with a null client, underwriting year or currency.
* Currency: compared in native currency; per-currency incurred totals agree for EUR, GBP and USD.
* Timing: all 447 published rows are valued as of 2026-12-10, the control `as_of`.
* Rule choice: the Gate 1 rule (client_party_id, policy inception year, native claim currency, current financial rows) reproduces every key.

SQL: `docs/reconciliation/results.md`.
