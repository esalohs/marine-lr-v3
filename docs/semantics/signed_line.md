---
term: Signed Line
synonyms: [Signed Share, Line]
domain: marine_cargo_loss_ratio
subdomain: premium_exposure
related_terms: [Written Premium, Loss Ratio]
sources: ['https://assets.lloyds.com/media/b52b8b28-d1dc-42ad-b471-9df868576b56/pdf-reporting-standards-lloyds-coverholder-reporting-standards-user-guide-V52.pdf#page=34']
---
## Definition

The share of a risk an underwriter actually accepts after signing, which may be lower than the written line on the slip ([Lloyd's Coverholder Reporting Standards Version 5.2](https://assets.lloyds.com/media/b52b8b28-d1dc-42ad-b471-9df868576b56/pdf-reporting-standards-lloyds-coverholder-reporting-standards-user-guide-V52.pdf#page=34)).

## Business context

Cargo limits are often subscribed horizontally by several carriers on one limit (owner context), so claims and premium must be on the same share basis.

## Data usage

Source tables: pas_policy, claims_stats_policy_summary

pas_policy.hereto_share_pct is the candidate share column; its meaning is to be confirmed.
