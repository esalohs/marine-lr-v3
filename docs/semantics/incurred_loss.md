---
term: Incurred Loss
synonyms: [Incurred, Total Incurred, Incurred Claims]
domain: marine_cargo_loss_ratio
subdomain: claims_experience
related_terms: [Paid Loss, Outstanding Loss, Loss Ratio]
sources: ['https://www.irmi.com/glossary?page=219']
---
## Definition

Paid losses plus outstanding losses at a valuation date ([Glossary - IRMI](https://www.irmi.com/glossary?page=219)).

## Business context

The numerator of the loss ratio. Reported in original currency and in USD.

## Data usage

Source tables: loss_claims_financial_detail, eclipse_loss, claims_stats_policy_summary

loss_claims_financial_detail.incurred_total (claim, medical and expense parts in incurred_claim, incurred_medical, incurred_expense) at claim, participation and currency grain; filter is_current. eclipse_loss.TotalIncurred is the raw movement value. Sum within one currency or after FX.
