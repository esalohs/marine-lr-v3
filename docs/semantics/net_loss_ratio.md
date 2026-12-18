---
term: Net Loss Ratio
synonyms: [Net LR, Loss Ratio Net of Recoveries]
domain: marine_cargo_loss_ratio
subdomain: loss_ratio_performance
related_terms: [Gross Loss Ratio, Recoveries, Net Incurred Loss]
sources: ['https://content.naic.org/sites/default/files/publication-asi-tua-25.pdf#page=323', 'https://content.naic.org/sites/default/files/inline-files/055_t.pdf#page=9']
---
## Definition

Incurred losses less realized salvage and subrogation recoveries, divided by premium. Paid losses are reported net of realized, not anticipated, recoveries ([2026 Annual Statement Instructions](https://content.naic.org/sites/default/files/publication-asi-tua-25.pdf#page=323)).

## Business context

Shows the cost of claims after recoveries from carriers and sale of damaged cargo. Anticipated recoveries may only be reflected in ultimate estimates ([SSAP 55 issue paper](https://content.naic.org/sites/default/files/inline-files/055_t.pdf#page=9)).

## Data usage

Source tables: loss_claims_financial_detail, eclipse_loss, pas_policy

Proxy: written gross premium in place of earned premium.

Numerator is incurred_total minus recovered_total. Exclude eclipse_loss.RecoveryEstimated (anticipated) unless the owner decides otherwise.
