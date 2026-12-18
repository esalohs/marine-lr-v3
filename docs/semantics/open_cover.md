---
term: Open Cover
synonyms: [Open Policy, Open Cargo Cover]
domain: marine_cargo_loss_ratio
subdomain: premium_exposure
related_terms: [Deposit Premium, Conveyance Limit, Declaration]
sources: ['https://assets.lloyds.com/assets/y3251/1/Y3251.pdf#page=85', 'https://iumi.com/wp-content/uploads/2025/01/Guide_to_Marine_Cargo_Insurance.pdf#page=18']
---
## Definition

A standing contract under which the insured declares each shipment during the period at pre-agreed rates, terms and conditions ([Y3251 New Lloyd's Byelaws And Requirements](https://assets.lloyds.com/assets/y3251/1/Y3251.pdf#page=85)).

## Business context

Most cargo business is written this way. Premium is adjusted on the declarations.

## Data usage

Source tables: pas_policy, claim_policy

One policy row per open cover period (policy_number, inception, expiration).
