---
term: Reporting Currency Conversion
synonyms: [FX Conversion, USD Conversion]
domain: marine_cargo_loss_ratio
subdomain: claims_experience
related_terms: [Incurred Loss, Written Premium]
sources: ['https://iumi.com/wp-content/uploads/2026/02/IUMI-Stats-Report-2025-2.pdf#page=20']
---
## Definition

Converting native currency amounts to USD with a chosen rate type and as-at date so they can be summed; IUMI reports market figures in USD ([IUMI Stats 2025](https://iumi.com/wp-content/uploads/2026/02/IUMI-Stats-Report-2025-2.pdf#page=20)).

## Business context

Reports show both original currency and USD; mixing currencies without FX is wrong.

## Data usage

Source tables: fx_rates, loss_claims_financial_detail, pas_policy, claims_stats_policy_summary

fx_rates.rate_to_usd is USD per native unit; take the latest effective_date on or before the as-at date for the chosen rate_type (ECLIPSE is the report default per table comment). claims_stats_policy_summary.fx_rate_type records the type used.

## Values from EDA

values_from_eda: true

The codes and their meanings will be filled from the deep EDA profiles (docs/data_profiles). Code meanings are not guessed here.
