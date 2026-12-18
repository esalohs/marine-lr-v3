---
term: Paid Loss
synonyms: [Paid, Paid Indemnity, Settled]
domain: marine_cargo_loss_ratio
subdomain: claims_experience
related_terms: [Incurred Loss, Outstanding Loss, Paid Loss Ratio]
sources: ['https://content.naic.org/sites/default/files/publication-asi-tua-25.pdf#page=323', 'https://www.irmi.com/glossary?page=219']
---
## Definition

Amounts already paid on claims, including fees, cumulative to the valuation date. Reported net of realized salvage and subrogation in US statutory statements ([2026 Annual Statement Instructions](https://content.naic.org/sites/default/files/publication-asi-tua-25.pdf#page=323)).

## Business context

Shows how much of incurred has been settled in cash.

## Data usage

Source tables: loss_claims_financial_detail, eclipse_loss, claims_stats_claim_lines

loss_claims_financial_detail.paid_total; eclipse_loss.PaidIndemnity and PaidFees; claims_stats_claim_lines.settled by kind (Claim or Fee).
