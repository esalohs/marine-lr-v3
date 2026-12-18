---
term: Recoveries
synonyms: [Salvage and Subrogation, Recovered, S&S]
domain: marine_cargo_loss_ratio
subdomain: claims_experience
related_terms: [Net Loss Ratio, Net Incurred Loss, Incurred Loss]
sources: ['https://content.naic.org/sites/default/files/publication-asi-tua-25.pdf#page=323', 'https://content.naic.org/sites/default/files/inline-files/055_t.pdf#page=9']
---
## Definition

Amounts recovered after a claim: salvage (sale of damaged cargo) and subrogation (claims against carriers or other third parties). Only realized recoveries reduce paid losses ([2026 Annual Statement Instructions](https://content.naic.org/sites/default/files/publication-asi-tua-25.pdf#page=323)).

## Business context

Drives the difference between gross and net loss ratio. Cargo recoveries against carriers can take years.

## Data usage

Source tables: loss_claims_financial_detail, eclipse_loss

loss_claims_financial_detail.recovered_total (and recovered_claim, recovered_medical, recovered_expense); eclipse_loss.RecoverySalvage, RecoverySubrogation, RecoveryIndemnity, RecoveryEstimated (anticipated).
