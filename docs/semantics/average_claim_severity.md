---
term: Average Claim Severity
synonyms: [Severity, Average Claim Cost]
domain: marine_cargo_loss_ratio
subdomain: claims_experience
related_terms: [Claim Frequency, Incurred Loss]
sources: ['https://www.irmi.com/articles/expert-commentary/measuring-exposure-in-business-insurance']
---
## Definition

Loss amount divided by the number of claims ([Measuring Exposure in Business Insurance - IRMI](https://www.irmi.com/articles/expert-commentary/measuring-exposure-in-business-insurance)).

## Business context

Shows whether loss ratio moves come from larger claims.

## Data usage

Source tables: loss_claims_financial_detail, claims_stats_policy_summary

incurred_usd / claims_count; count distinct claim_id, not rows (rows are per participation and currency).
