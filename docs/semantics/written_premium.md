---
term: Written Premium
synonyms: [Gross Premium, Gross Written Premium, GWP]
domain: marine_cargo_loss_ratio
subdomain: premium_exposure
related_terms: [Earned Premium, Deposit Premium, Loss Ratio]
sources: ['https://content.naic.org/sites/default/files/pfr-24.pdf#page=18']
---
## Definition

Premium on policies written in the period, before it is earned ([pfr-24 (NAIC)](https://content.naic.org/sites/default/files/pfr-24.pdf#page=18)).

## Business context

The only premium measure in the source tables, so it stands in for earned premium in loss ratios.

## Data usage

Source tables: pas_policy, claims_stats_policy_summary

pas_policy.gross_premium in pas_policy.currency_code; claims_stats_policy_summary.gross_premium_usd. Whether it is deposit or final adjusted premium is an owner question.
