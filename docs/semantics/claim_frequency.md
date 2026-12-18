---
term: Claim Frequency
synonyms: [Frequency]
domain: marine_cargo_loss_ratio
subdomain: loss_ratio_performance
related_terms: [Average Claim Severity, Loss Ratio]
sources: ['https://www.irmi.com/articles/expert-commentary/measuring-exposure-in-business-insurance']
---
## Definition

The number of claims divided by a measure of exposure ([Measuring Exposure in Business Insurance - IRMI](https://www.irmi.com/articles/expert-commentary/measuring-exposure-in-business-insurance)).

## Business context

Separates more claims from bigger claims when the loss ratio moves.

## Data usage

Source tables: claims_stats_policy_summary, claim_policy

Proxy: claims per policy (claims_count / policies, nil-claim policies included from claim_policy), since declared shipment values are not available.
