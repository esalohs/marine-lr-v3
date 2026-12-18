# 01 Domain Overview and Terminology — marine_cargo_loss_ratio

## Summary
Marine cargo insurance covers physical loss of or damage to goods in transit by sea (and connected land or air legs) and, usually, for a limited period in storage ([Marine - Lloyd's](https://www.lloyds.com/market-resources/tools/crystal-plus/risk-location-guidance/class-of-business/marine)). Most cargo business is written on open covers: a standing grant of cover under which each shipment is declared during the year at pre-agreed rates ([Y3251 New Lloyd's Byelaws And Requirements](https://assets.lloyds.com/assets/y3251/1/Y3251.pdf#page=85)). The loss ratio for this domain is incurred loss over premium, with claims grouped by conveyance (vessel and voyage, or storage location) because the policy limit attaches per conveyance ([4 Marine Open Policy](https://iumi.com/wp-content/uploads/2025/01/Guide_to_Marine_Cargo_Insurance.pdf#page=18)). General average claims adjust over a long period and are tracked as their own population ([Lloyd's Cargo Claims and Recoveries Manual](https://assets.lloyds.com/assets/pdf-how-we-train-and-examine-lloyds-agents-2019-sept-cargo-claims-and-recoveries-manual/1/pdf-how-we-train-and-examine-lloyds-agents-2019-Sept-Cargo-Claims-and-Recoveries-Manual.pdf#page=126)).

## Findings

### Scope and cover
* Lloyd's describes marine cargo cover as loss from physical damage to cargo and related liabilities while in transit and for up to 60 days in storage ([Marine - Lloyd's](https://www.lloyds.com/market-resources/tools/crystal-plus/risk-location-guidance/class-of-business/marine)).
* Standard wordings are the Institute Cargo Clauses. ICC (A) covers all risks of loss or damage subject to exclusions ([Institute Cargo Clauses (A) (1/1/09)](https://assets.lloyds.com/assets/pdf-how-we-train-and-examine-lloyds-agents-2019-sept-cargo-claims-and-recoveries-manual/1/pdf-how-we-train-and-examine-lloyds-agents-2019-Sept-Cargo-Claims-and-Recoveries-Manual.pdf#page=133)); ICC (B) covers named perils such as fire, stranding, collision and discharge at a port of distress ([Institute Cargo Clauses (B) (1/1/09)](https://assets.lloyds.com/assets/pdf-how-we-train-and-examine-lloyds-agents-2019-sept-cargo-claims-and-recoveries-manual/1/pdf-how-we-train-and-examine-lloyds-agents-2019-Sept-Cargo-Claims-and-Recoveries-Manual.pdf#page=138)).

### Open cover, declarations and premium adjustment
* Under an open cargo cover the insured makes separate declarations during the year at pre-determined rates, terms and conditions ([Y3251 New Lloyd's Byelaws And Requirements](https://assets.lloyds.com/assets/y3251/1/Y3251.pdf#page=85)).
* Open covers may be written with a deposit premium where no full sum insured is fixed at inception, then adjusted on actual shipments ([4 Marine Open Policy](https://iumi.com/wp-content/uploads/2025/01/Guide_to_Marine_Cargo_Insurance.pdf#page=18)). Shares are first written and later signed, which can change the amount on the slip ([Lloyd's Coverholder Reporting Standards Version 5.2](https://assets.lloyds.com/media/b52b8b28-d1dc-42ad-b471-9df868576b56/pdf-reporting-standards-lloyds-coverholder-reporting-standards-user-guide-V52.pdf#page=34)). This is why the loss ratio denominator can be a deposit or a final adjusted premium.

### Limits: conveyance and location
* Open cover wordings carry a per-bottom or conveyance limit; accumulation above it can extend insurer liability subject to notice and a cap ([4 Marine Open Policy](https://iumi.com/wp-content/uploads/2025/01/Guide_to_Marine_Cargo_Insurance.pdf#page=18)).
* Policies also set a limit any one vessel or storage location ([Cargo tutorial sample questions set 2](https://iumi.com/wp-content/uploads/2025/02/IUMI-cargo-tutorial-sample-questions-set-2-2025.pdf#page=1)). Claims are therefore aggregated per conveyance or location, not per event (owner `domain_context`).

### Subscription market: lines and slips
* The written line is the share of the risk an underwriter is willing to accept, written on the broker's placing slip; the signed line is the share actually accepted and may be lower after signing down ([Lloyd's Coverholder Reporting Standards Version 5.2](https://assets.lloyds.com/media/b52b8b28-d1dc-42ad-b471-9df868576b56/pdf-reporting-standards-lloyds-coverholder-reporting-standards-user-guide-V52.pdf#page=34)).
* Lloyd's wording guidance refers to lead and follow underwriters on the same terms ([Wording expectations for contracts of delegation](https://www.lloyds.com/market-resources/delegated-authorities/market-knowledge/wording-expectations)). The owner context states cargo limits are usually subscribed horizontally by several carriers on one limit, so no layer allocation is needed.

### Claims: paid, outstanding, incurred, recoveries
* Paid plus outstanding losses equal incurred losses; outstanding losses are reported but not yet settled ([Glossary - IRMI](https://www.irmi.com/glossary?page=219)). A case reserve is the estimate of what a particular claim will settle for ([loss reserve - IRMI](https://www.irmi.com/term/insurance-definitions/loss-reserve)); IBNR is the liability for events not yet reported ([incurred but not reported IBNR - IRMI](https://www.irmi.com/term/insurance-definitions/incurred-but-not-reported)).
* Recoveries are salvage and subrogation. NAIC requires paid losses net of realized (not anticipated) salvage and subrogation ([2026 Annual Statement Instructions](https://content.naic.org/sites/default/files/publication-asi-tua-25.pdf#page=323)).

### General average
* General average is the proportional sharing of losses from an intentional sacrifice or expenditure for the common safety of the adventure; the York-Antwerp Rules govern it when incorporated in the contract of carriage ([General Average and the York-Antwerp Rules - IUMI](https://iumi.com/education/webinars/retired-webinar-recordings-and-slides/general-average-and-the-york-antwerp-rules.pdf#page=1)). The current version is YAR 2016 ([CMI Guidelines Relating to General Average](https://iumi.com/document/view/CMI_GA_Guidelines_and_Security_Forms__6422a6b569b3d.pdf#page=6)).
* GA adjustments are prepared by professional average adjusters and are often lengthy; cargo insurers give an average guarantee and cargo owners an average bond ([Lloyd's Cargo Claims and Recoveries Manual](https://assets.lloyds.com/assets/pdf-how-we-train-and-examine-lloyds-agents-2019-sept-cargo-claims-and-recoveries-manual/1/pdf-how-we-train-and-examine-lloyds-agents-2019-Sept-Cargo-Claims-and-Recoveries-Manual.pdf#page=125)).

### Stakeholders
* Insured (cargo owner), broker, lead and following underwriters, average adjusters and surveyors ([Lloyd's Cargo Claims and Recoveries Manual](https://assets.lloyds.com/assets/pdf-how-we-train-and-examine-lloyds-agents-2019-sept-cargo-claims-and-recoveries-manual/1/pdf-how-we-train-and-examine-lloyds-agents-2019-Sept-Cargo-Claims-and-Recoveries-Manual.pdf#page=126)).

### Source data model (metadata only)
Two source systems: a claims system (Eclipse) with claim, participation and currency grain movements, and a policy administration system (PAS) with policy, insured, share and premium. Published claim and policy views reshape these; FX rates convert native currency to USD. All source tables are labelled synthetic test data.

## Relevance to the source tables
| Finding | Table / column | How it is used (measure, dimension, filter, page) |
|---|---|---|
| Incurred = paid + outstanding | `loss_claims_financial_detail.incurred_total`, `paid_total`, `outstanding_total`; `eclipse_loss.TotalIncurred`, `PaidIndemnity`, `OutstandingClaim` | measures |
| Recoveries (salvage, subrogation) | `loss_claims_financial_detail.recovered_total`; `eclipse_loss.RecoverySalvage`, `RecoverySubrogation`, `RecoveryIndemnity`, `RecoveryEstimated` | net-of-recoveries measures |
| Premium | `pas_policy.gross_premium`, `claims_stats_policy_summary.gross_premium_usd` | loss ratio denominator |
| Signed line / share | `pas_policy.hereto_share_pct` | dimension, page (meaning to confirm) |
| Underwriting year | `pas_policy.inception`, `eclipse_loss.PolicyInception`, policy number year suffix | dimension |
| Accident date | `loss_claims.accident_date`, `eclipse_loss.IncidentDate` | dimension |
| Conveyance or location | `eclipse_loss.LocationName`, `DetailedLossLocation`; `loss_claims.risk_location_id` | grouping dimension |
| Catastrophe coding | `eclipse_loss.lloydscatastrophecode`, `CATStartdate` | filter |
| Currency | `currency_code` columns, `fx_rates.rate_to_usd`, `rate_type` | original currency and USD |
| Insured vs broker office | `client_party.is_broker_office`, `loss_claims.client_party_id` | client dimension |

## Open questions
* Which column identifies the conveyance (vessel and voyage) for grouping? No vessel or voyage column is visible in metadata; location columns may be the only proxy.
* Which column flags general average claims (`ClaimType`, `ParticipationType`, cause code)? Deferred to EDA.
* Is `gross_premium` a deposit premium or the final adjusted premium? Is it written or earned?
* Does `hereto_share_pct` mean the signed line of the insurer group being reported?

## Sources
1. [Marine - Lloyd's](https://www.lloyds.com/market-resources/tools/crystal-plus/risk-location-guidance/class-of-business/marine) — Lloyd's
2. [Y3251 New Lloyd's Byelaws And Requirements](https://assets.lloyds.com/assets/y3251/1/Y3251.pdf#page=85) — Lloyd's
3. [4 Marine Open Policy (Guide to Marine Cargo Insurance)](https://iumi.com/wp-content/uploads/2025/01/Guide_to_Marine_Cargo_Insurance.pdf#page=18) — IUMI, 2025
4. [Lloyd's Coverholder Reporting Standards Version 5.2](https://assets.lloyds.com/media/b52b8b28-d1dc-42ad-b471-9df868576b56/pdf-reporting-standards-lloyds-coverholder-reporting-standards-user-guide-V52.pdf#page=34) — Lloyd's (cited again for written vs signed line)
5. [Cargo tutorial sample questions set 2](https://iumi.com/wp-content/uploads/2025/02/IUMI-cargo-tutorial-sample-questions-set-2-2025.pdf#page=1) — IUMI, 2025
6. [Lloyd's Cargo Claims and Recoveries Manual](https://assets.lloyds.com/assets/pdf-how-we-train-and-examine-lloyds-agents-2019-sept-cargo-claims-and-recoveries-manual/1/pdf-how-we-train-and-examine-lloyds-agents-2019-Sept-Cargo-Claims-and-Recoveries-Manual.pdf#page=125) — Lloyd's Agency, 2019
7. [Lloyd's Coverholder Reporting Standards Version 5.2](https://assets.lloyds.com/media/b52b8b28-d1dc-42ad-b471-9df868576b56/pdf-reporting-standards-lloyds-coverholder-reporting-standards-user-guide-V52.pdf#page=34) — Lloyd's
8. [Wording expectations for contracts of delegation](https://www.lloyds.com/market-resources/delegated-authorities/market-knowledge/wording-expectations) — Lloyd's
9. [Glossary - IRMI](https://www.irmi.com/glossary?page=219) — IRMI
10. [loss reserve - IRMI](https://www.irmi.com/term/insurance-definitions/loss-reserve) — IRMI
11. [incurred but not reported IBNR - IRMI](https://www.irmi.com/term/insurance-definitions/incurred-but-not-reported) — IRMI
12. [2026 Annual Statement Instructions](https://content.naic.org/sites/default/files/publication-asi-tua-25.pdf#page=323) — NAIC
13. [General Average and the York-Antwerp Rules](https://iumi.com/education/webinars/retired-webinar-recordings-and-slides/general-average-and-the-york-antwerp-rules.pdf#page=1) — IUMI
14. [CMI Guidelines Relating to General Average](https://iumi.com/document/view/CMI_GA_Guidelines_and_Security_Forms__6422a6b569b3d.pdf#page=6) — CMI / IUMI, 2022 (YAR 2016)
