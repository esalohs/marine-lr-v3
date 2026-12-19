# Run notes: de_pipeline (session 25, wave d6)

* Build run 998160774028158, branch development (head 7877e85d), target dev.
* Pipeline `[dev ethan_lee] marine_lr_v3_pipeline`, id `2587879d-048b-41fd-98c3-cd9bb2d7d568` (created by this session's deploy).
* Final update: `c82c8949-66c7-43d0-b201-1fe80e2280eb`, state COMPLETED (about 81 s). Event log: 0 ERROR and 0 WARN events for this update.
* Budget: `runtime_targets.de_pipeline.stability` sets no `max_failed_records` / `max_dropped_records`, so no budget is enforced; designed counts are compared below for Gate 2.

## Rows per table (COUNT(*) after the update)

| Schema | Table | Rows |
|---|---|---|
| dev_ethan_lee_transform_v3 | policy | 219 |
| dev_ethan_lee_transform_v3 | client | 48 |
| dev_ethan_lee_transform_v3 | claim | 223 |
| dev_ethan_lee_transform_v3 | claim_financial | 447 |
| dev_ethan_lee_transform_v3 | fx_rate | 30,312 |
| dev_ethan_lee_transform_v3 | policy_quarantine | 0 |
| dev_ethan_lee_transform_v3 | client_quarantine | 0 |
| dev_ethan_lee_transform_v3 | claim_quarantine | 0 |
| dev_ethan_lee_transform_v3 | claim_financial_quarantine | 0 |
| dev_ethan_lee_transform_v3 | fx_rate_quarantine | 0 |
| dev_ethan_lee_published_v3 | dim_client | 45 |
| dev_ethan_lee_published_v3 | dim_policy | 219 |
| dev_ethan_lee_published_v3 | fct_premium | 219 |
| dev_ethan_lee_published_v3 | fct_claim_financial | 447 |
| dev_ethan_lee_published_v3 | loss_ratio_by_year_client | 216 |

Every designed column in docs/design/pipeline_design.md is present (checked against information_schema.columns). Source row counts in the design match (219 policies, 48 parties, 223 claims, 447 financial lines, 30,312 rates; dim_client 45 = 48 minus 3 broker offices).

## Expectations (flow_progress data_quality, this update)

All 32 design expectations reported; failed records 0 on every one, dropped records 0 on every flow. Designed "fails today" count is 0 for all 32, so there is no difference to note for Gate 2.

| Table | Expectation | Action (design) | Failed | Designed |
|---|---|---|---|---|
| policy | policy_id_not_null | fail | 0 | 0 |
| policy | premium_present | drop | 0 | 0 |
| policy | premium_not_zero | warn | 0 | 0 |
| policy | dates_ordered | drop | 0 | 0 |
| policy | premium_currency_present | drop | 0 | 0 |
| policy | claim_policy_matched | warn | 0 | 0 |
| policy | underwriting_year_agrees | warn | 0 | 0 |
| policy | full_share | warn | 0 | 0 |
| client | party_id_not_null | fail | 0 | 0 |
| client | broker_flag_present | drop | 0 | 0 |
| claim | claim_id_not_null | fail | 0 | 0 |
| claim | policy_matched | drop | 0 | 0 |
| claim | client_matched | drop | 0 | 0 |
| claim | client_not_broker_office | drop | 0 | 0 |
| claim | accident_date_present | drop | 0 | 0 |
| claim | closed_after_accident | warn | 0 | 0 |
| claim | accident_in_policy_period | warn | 0 | 0 |
| claim | source_consistent | warn | 0 | 0 |
| claim | status_present | warn | 0 | 0 |
| claim_financial | line_id_not_null | fail | 0 | 0 |
| claim_financial | claim_matched | drop | 0 | 0 |
| claim_financial | currency_present | drop | 0 | 0 |
| claim_financial | fx_rate_found | drop | 0 | 0 |
| claim_financial | incurred_present | drop | 0 | 0 |
| claim_financial | incurred_is_paid_plus_outstanding | warn | 0 | 0 |
| claim_financial | incurred_is_sum_of_parts | warn | 0 | 0 |
| claim_financial | amounts_not_negative | warn | 0 | 0 |
| claim_financial | source_consistent | warn | 0 | 0 |
| claim_financial | fx_rate_recent | warn | 0 | 0 |
| fx_rate | key_present | drop | 0 | 0 |
| fx_rate | rate_positive | drop | 0 | 0 |
| fx_rate | usd_is_one | warn | 0 | 0 |

No expectation was changed in this session.

## Spot checks against the design (for session 26 / Gate 2)

* fct_premium: sum gross_premium_usd 136,000,000 over 219 policies (design cross-check 136,000,000).
* fct_claim_financial: sum gross_incurred_usd 25,233,969.99 (design cross-check 25,233,969.99); native sums incurred 24,668,994.00, paid 24,598,994.00, outstanding 70,000.00 (control totals 24,668,994 / 24,598,994 / 70,000); 223 distinct claims.
* loss_ratio_by_year_client, summed by underwriting year: gross loss ratio 2021 0.4634, 2022 0.0350, 2023 0.0470, 2024 0.0653, 2025 0.0378 (all equal to the design test query). 2026: premium 1,000,000, incurred sums to 0 (design shows "none": no claims); per-row ratio values for 2026 not inspected here.

## Attempts

| n | Update | Result | Errors | Fix |
|---|---|---|---|---|
| 1 | c82c8949-66c7-43d0-b201-1fe80e2280eb | stable | none | none (no source change needed) |
