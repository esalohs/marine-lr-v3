---
term: Accident Year
synonyms: [Loss Year, Occurrence Year]
domain: marine_cargo_loss_ratio
subdomain: claims_experience
related_terms: [Underwriting Year]
sources: ['https://content.naic.org/sites/default/files/publication-aut-pb-auto-insurance-database.pdf#page=7']
---
## Definition

Assigns losses to the year the loss occurred, regardless of when the policy was written ([Terms and Calculations - NAIC](https://content.naic.org/sites/default/files/publication-aut-pb-auto-insurance-database.pdf#page=7)).

## Business context

An alternative to underwriting year for trend analysis.

## Data usage

Source tables: loss_claims, eclipse_loss, claims_stats_claim_lines

Year of loss_claims.accident_date, eclipse_loss.IncidentDate or claims_stats_claim_lines.loss_date.
