---
term: Claim Status
synonyms: [Claim Status Code, Open or Closed]
domain: marine_cargo_loss_ratio
subdomain: claims_experience
related_terms: [Outstanding Loss, Claim Frequency]
sources: ['https://www.irmi.com/term/insurance-definitions/loss-reserve']
---
## Definition

The state of a claim at the valuation date, for example open (reserve still held) or closed ([loss reserve - IRMI](https://www.irmi.com/term/insurance-definitions/loss-reserve)).

## Business context

Used to count open claims and to explain outstanding balances.

## Data usage

Source tables: loss_claims, eclipse_loss, claims_stats_claim_lines

loss_claims.claim_status_code; eclipse_loss.ClaimStatus; claims_stats_claim_lines.claim_status.

## Values from EDA

values_from_eda: true

The codes and their meanings will be filled from the deep EDA profiles (docs/data_profiles). Code meanings are not guessed here.
