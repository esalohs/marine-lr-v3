# Reconciliation controls

Profiled by session 21 (wave d1), build run 9015116680431, 2026-12-18. Source: `docs/plans/de_sources.json` `controls` (1 declared).

| Control | Authority | Tolerance | Rows | Keys reproduced | Profile |
|---|---|---|---|---|---|
| client_incurred_claims | authoritative | relative 0.001, absolute 1.0 | 220 | 220/220 via published loss_claims + claim_policy + loss_claims_financial_detail (is_current); all measures within tolerance | [client_incurred_claims.md](client_incurred_claims.md) |

Authoritative controls are ground truth for Gate 2; `reference` controls (none declared) would be informational only.
