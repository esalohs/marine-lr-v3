---
term: Loss Ratio
synonyms: [LR, Loss Ratio %]
domain: marine_cargo_loss_ratio
subdomain: loss_ratio_performance
related_terms: [Gross Loss Ratio, Net Loss Ratio, Incurred Loss, Earned Premium]
sources: ['https://content.naic.org/glossary-insurance-terms?id=37', 'https://iumi.com/wp-content/uploads/2026/02/IUMI-Stats-Report-2025-2.pdf#page=20']
---
## Definition

Incurred losses divided by earned premium for the same period and population ([Glossary of Insurance Terms - NAIC](https://content.naic.org/glossary-insurance-terms?id=37)).

## Business context

The main measure of cargo underwriting performance. Shown by underwriting year, client and conveyance, gross or net of recoveries. US cargo market total loss ratios ran 49% to 73% over 2015-2024 ([IUMI Stats 2025](https://iumi.com/wp-content/uploads/2026/02/IUMI-Stats-Report-2025-2.pdf#page=20)).

## Data usage

Source tables: claims_stats_policy_summary, loss_claims_financial_detail, pas_policy

Proxy: written gross premium (pas_policy.gross_premium) is the denominator in place of earned premium.

claims_stats_policy_summary.loss_ratio is incurred_usd / gross_premium_usd as a fraction, null when premium is zero. Recompute from summed numerator and denominator; never average row-level ratios.
