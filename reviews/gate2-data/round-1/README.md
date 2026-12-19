# Gate 2 (data), round 1: marine_lr_v3

Written by session 26 (wave d7), build run 998160774028158, 2026-12-19. Answer sheet: `questions.yaml` in this folder. Fill in every `answer` and `sign_off`, commit, push, then run `wtw-agentic-de continue`.

The published tables were built by pipeline `[dev ethan_lee] marine_lr_v3_pipeline` (update `c82c8949-66c7-43d0-b201-1fe80e2280eb`) in `crb_we_marine_uat.dev_ethan_lee_published_v3`. The data may be synthetic or development data: numbers are build checks, not client results. Full results and SQL: `docs/reconciliation/results.md`.

## Control client_incurred_claims

Authoritative control, 220 keys (client_id x underwriting_year x currency_code), native incurred / paid / outstanding as of 2026-12-10, tolerance relative 0.001 or absolute 1.0.

| | Control | Published (`fct_claim_financial`) |
|---|---|---|
| Keys | 220 | 220 |
| Matched within tolerance | 220 | |
| Mismatched | 0 | |
| Missing on the other side | 0 | 0 |
| incurred | 24,668,994.00 | 24,668,994.00 |
| paid | 24,598,994.00 | 24,598,994.00 |
| outstanding | 70,000.00 | 70,000.00 |
| Largest key difference | | 0.00 |

An exact set comparison (EXCEPT both ways) also returns 0 rows. Valuation dates align (all published rows 2026-12-10). There are no mismatch groups to explain (`docs/reconciliation/mismatches/client_incurred_claims.md`).

## Expectation rejections

0 rows in all five quarantine tables; 0 failed and 0 dropped records on all 32 expectations, the same as the design's count. No finding needed.

## Underwriting year 2026 loss ratio

`loss_ratio_by_year_client` has 1 row for underwriting year 2026: 2 policies, 1,000,000 USD premium, no claims. Its `gross_loss_ratio` is 0, while the design's test table shows "none" for 2026. A ratio of 0 is arithmetically correct (no incurred losses); the choice matters only for how the metric views and Genie show a year with no claims yet. The metric views recompute ratios from numerator and denominator, so this does not change any total.
