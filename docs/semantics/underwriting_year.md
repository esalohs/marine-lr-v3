---
term: Underwriting Year
synonyms: [Policy Year, Year of Account, UW Year]
domain: marine_cargo_loss_ratio
subdomain: premium_exposure
related_terms: [Accident Year, Loss Ratio]
sources: ['https://content.naic.org/sites/default/files/call_materials/BWG%2005.26.21%20Materials.pdf#page=45']
---
## Definition

The year in which the policy was written; premium and losses are both assigned to that year ([Attachment I - NAIC](https://content.naic.org/sites/default/files/call_materials/BWG%2005.26.21%20Materials.pdf#page=45)).

## Business context

The requested cut for loss ratios. Recent years are immature.

## Data usage

Source tables: pas_policy, claim_policy, claims_stats_policy_summary, eclipse_loss

Year of pas_policy.inception, claim_policy.policy_effective_date or eclipse_loss.PolicyInception.
