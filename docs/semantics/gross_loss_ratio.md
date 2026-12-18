---
term: Gross Loss Ratio
synonyms: [Gross LR]
domain: marine_cargo_loss_ratio
subdomain: loss_ratio_performance
related_terms: [Loss Ratio, Net Loss Ratio, Recoveries]
sources: ['https://content.naic.org/glossary-insurance-terms?id=37', 'https://content.naic.org/sites/default/files/publication-asi-tua-25.pdf#page=323']
---
## Definition

Incurred losses before deducting salvage and subrogation recoveries, divided by premium ([Glossary of Insurance Terms - NAIC](https://content.naic.org/glossary-insurance-terms?id=37)).

## Business context

The default view when recoveries are not yet collected or the owner chooses the gross basis. Gross vs net is a reporting decision for the owner.

## Data usage

Source tables: loss_claims_financial_detail, pas_policy, claims_stats_policy_summary

Proxy: written gross premium in place of earned premium.

Numerator is incurred_total with is_current true.
