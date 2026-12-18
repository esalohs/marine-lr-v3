---
term: Conveyance Limit
synonyms: [Per Bottom Limit, Limit Any One Vessel, Limit Any One Conveyance]
domain: marine_cargo_loss_ratio
subdomain: premium_exposure
related_terms: [Open Cover, Loss Ratio]
sources: ['https://iumi.com/wp-content/uploads/2025/01/Guide_to_Marine_Cargo_Insurance.pdf#page=18', 'https://iumi.com/wp-content/uploads/2025/02/IUMI-cargo-tutorial-sample-questions-set-2-2025.pdf#page=1']
---
## Definition

The maximum the insurer pays for goods on any one vessel, conveyance or storage location ([4 Marine Open Policy - IUMI](https://iumi.com/wp-content/uploads/2025/01/Guide_to_Marine_Cargo_Insurance.pdf#page=18); [Cargo tutorial sample questions set 2 - IUMI](https://iumi.com/wp-content/uploads/2025/02/IUMI-cargo-tutorial-sample-questions-set-2-2025.pdf#page=1)).

## Business context

Claims are grouped by conveyance (vessel and voyage, or location) because the limit applies there, not per event (owner context).

## Data usage

Source tables: eclipse_loss, loss_claims, claims_stats_claim_lines

No limit amount column is visible. Grouping uses eclipse_loss.LocationName and DetailedLossLocation, loss_claims.risk_location_id, claims_stats_claim_lines.location; a vessel or voyage column is to be confirmed in EDA.
