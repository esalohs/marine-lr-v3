# Session 21 (wave d1): Reconciliation control profiling

Build run 9015116680431, branch `development` (repos API: Git folder on `development`, head 14bfc83). Mode edit + allow_execute. Read-only SQL (`read_files`, `SELECT`); no Git, no DDL, no writes to Unity Catalog.

## What was done

* Profiled the one declared control, `client_incurred_claims` (authoritative, CSV, as_of 2026-12-10): 1 file, 220 rows, clean parse (0 rescued rows). The composite key (client_id, underwriting_year, currency_code) is unique with no nulls. All declared keys and measures exist. Totals: incurred 24,668,994, paid 24,598,994, outstanding 70,000 (mixed native currency). `incurred = paid + outstanding` holds on every row.
* Mapped the keys to source columns, with match rates and SQL. client_id maps to `published.loss_claims.client_party_id` (43/43) and `raw.client_party.party_id` (43/43). underwriting_year maps to the year of `published.claim_policy.policy_effective_date` (5/5). currency_code maps to `published.loss_claims_financial_detail.currency_code` (3/3).
* Composite check: the published path (loss_claims + claim_policy + current loss_claims_financial_detail rows, summing incurred_total, paid_total and outstanding_total) matched 220/220 control rows. All three measures were within tolerance on every row, with a maximum incurred difference of 0.0. `raw.eclipse_loss` does not reproduce the control under any key mapping tried.

## Decisions and findings

* Recommended reconciliation rule for the design: the published claims path above, at native currency with `is_current` rows. The valuation date (`valued_as_of` = 2026-12-10) matches the control's as_of.
* Concentration: client 1 has 86% of incurred and underwriting year 2021 has 85%.
* `raw.pas_policy.currency_code` matches only 1 of 3 control currencies. Policy currency differs from claim currency, so do not use it as the currency key.

## Files

* `docs/reconciliation/controls/client_incurred_claims.md` (created)
* `docs/reconciliation/controls/README.md` (created)

## Checks

* One profile per declared control (1 of 1): pass
* Every declared key and measure present in the file: pass
* Each key mapping has a match rate and its query: pass
* Only totals and counts recorded (no row-level client values): pass

## Requests

None.
