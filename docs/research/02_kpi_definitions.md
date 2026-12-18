# 02 KPI Definitions — marine_cargo_loss_ratio

## Summary
The central KPI is the loss ratio: incurred losses over earned premium ([Glossary of Insurance Terms - NAIC](https://content.naic.org/glossary-insurance-terms?id=37)). Incurred is paid plus outstanding ([Glossary - IRMI](https://www.irmi.com/glossary?page=219)); net incurred deducts recoveries (salvage and subrogation), and NAIC reports paid losses net of realized recoveries only ([2026 Annual Statement Instructions](https://content.naic.org/sites/default/files/publication-asi-tua-25.pdf#page=323)). For this domain the ratio is cut by underwriting year, client and conveyance, gross and net, in original currency and USD, with general average claims as a separate population (owner request). The source tables carry written gross premium only, so the earned-premium ratios are proxies.

## Findings

### KPI table
| kpi | formula | numerator | denominator | grain | time_period | source | candidate_tables | proxy |
|---|---|---|---|---|---|---|---|---|
| Incurred Loss | paid + outstanding | paid loss + outstanding (case) reserve | n/a | claim, participation, currency | as at valuation date | [Glossary - IRMI](https://www.irmi.com/glossary?page=219) | loss_claims_financial_detail, eclipse_loss, claims_stats_policy_summary | no |
| Paid Loss | sum of paid indemnity and fees | paid amounts | n/a | claim, participation, currency | cumulative to valuation date | [2026 Annual Statement Instructions](https://content.naic.org/sites/default/files/publication-asi-tua-25.pdf#page=323) | loss_claims_financial_detail, eclipse_loss | no |
| Outstanding Loss | incurred - paid | case reserve | n/a | claim, participation, currency | at valuation date | [loss reserve - IRMI](https://www.irmi.com/term/insurance-definitions/loss-reserve) | loss_claims_financial_detail, eclipse_loss, claims_stats_claim_lines | no |
| Recoveries | salvage + subrogation (+ other recoveries) | recovered amounts | n/a | claim, participation, currency | cumulative to valuation date | [2026 Annual Statement Instructions](https://content.naic.org/sites/default/files/publication-asi-tua-25.pdf#page=323) | loss_claims_financial_detail, eclipse_loss | no |
| Net Incurred Loss | incurred - recoveries | incurred less salvage and subrogation | n/a | claim, participation, currency | at valuation date | [Microsoft Word - 055_t.docx (SSAP 55 issue paper)](https://content.naic.org/sites/default/files/inline-files/055_t.pdf#page=9) | loss_claims_financial_detail, eclipse_loss | no |
| Gross Loss Ratio | gross incurred / earned premium | incurred before recoveries | earned premium | underwriting year x client x conveyance | underwriting year, at valuation | [Glossary of Insurance Terms - NAIC](https://content.naic.org/glossary-insurance-terms?id=37) | claims_stats_policy_summary, loss_claims_financial_detail, pas_policy | yes: written gross premium (deposit or adjusted not known), not earned premium |
| Net Loss Ratio | (incurred - recoveries) / earned premium | net incurred | earned premium | underwriting year x client x conveyance | underwriting year, at valuation | [Glossary of Insurance Terms - NAIC](https://content.naic.org/glossary-insurance-terms?id=37); [2026 Annual Statement Instructions](https://content.naic.org/sites/default/files/publication-asi-tua-25.pdf#page=323) | loss_claims_financial_detail, pas_policy | yes: written gross premium, not earned premium |
| Paid Loss Ratio | paid / earned premium | paid loss | earned premium | underwriting year x client | underwriting year, at valuation | [pfr-24 (NAIC)](https://content.naic.org/sites/default/files/pfr-24.pdf#page=18) | claims_stats_policy_summary, pas_policy | yes: written gross premium, not earned premium |
| Earned Premium | premium attributable to cover provided in the period | n/a | n/a | policy | period | [pfr-24 (NAIC)](https://content.naic.org/sites/default/files/pfr-24.pdf#page=18) | pas_policy | yes: written gross premium used in its place |
| Written Premium | premium on policies written in the period | n/a | n/a | policy | underwriting year | [pfr-24 (NAIC)](https://content.naic.org/sites/default/files/pfr-24.pdf#page=18) | pas_policy, claims_stats_policy_summary | no |
| Claim Frequency | claim count / exposure units | distinct claims | exposure units | underwriting year x client | underwriting year | [Measuring Exposure in Business Insurance - IRMI](https://www.irmi.com/articles/expert-commentary/measuring-exposure-in-business-insurance) | claims_stats_policy_summary, claim_policy | yes: claims per policy (no declared shipment value or count) |
| Average Claim Severity | loss dollars / claim count | incurred loss | distinct claims | underwriting year x client | underwriting year | [Measuring Exposure in Business Insurance - IRMI](https://www.irmi.com/articles/expert-commentary/measuring-exposure-in-business-insurance) | loss_claims_financial_detail, claims_stats_policy_summary | no |
| General Average Incurred | incurred where the claim is general average | GA incurred | n/a | claim | underwriting year | [Lloyd's Cargo Claims and Recoveries Manual](https://assets.lloyds.com/assets/pdf-how-we-train-and-examine-lloyds-agents-2019-sept-cargo-claims-and-recoveries-manual/1/pdf-how-we-train-and-examine-lloyds-agents-2019-Sept-Cargo-Claims-and-Recoveries-Manual.pdf#page=126) | eclipse_loss, loss_claims_financial_detail | no (GA flag column to confirm in EDA) |

### Basis choices
* **Year basis.** Accident year assigns losses by occurrence date ([Terms and Calculations - NAIC](https://content.naic.org/sites/default/files/publication-aut-pb-auto-insurance-database.pdf#page=7)); underwriting (policy) year assigns premium and losses to the year the policy was written ([Attachment I - NAIC](https://content.naic.org/sites/default/files/call_materials/BWG%2005.26.21%20Materials.pdf#page=45)). The request asks for underwriting year.
* **Gross vs net.** Paid losses are reported net of realized but not anticipated salvage and subrogation, and case reserves are not reduced for anticipated recoveries ([2026 Annual Statement Instructions](https://content.naic.org/sites/default/files/publication-asi-tua-25.pdf#page=323)). Net measures should use realized recoveries.
* **Deposit vs adjusted premium.** Open covers start with a deposit premium adjusted on declared shipments ([4 Marine Open Policy](https://iumi.com/wp-content/uploads/2025/01/Guide_to_Marine_Cargo_Insurance.pdf#page=18)); immature years may still hold deposit premium.
* **Currency.** Sum in native currency per currency, or convert to USD with one rate type and as-at rule before summing (table comments say not to aggregate across currencies without FX).
* **Share.** Claims and premium should be on the same share basis (100% or signed line) ([Lloyd's Coverholder Reporting Standards Version 5.2](https://assets.lloyds.com/media/b52b8b28-d1dc-42ad-b471-9df868576b56/pdf-reporting-standards-lloyds-coverholder-reporting-standards-user-guide-V52.pdf#page=34)).

## Relevance to the source tables
| Finding | Table / column | How it is used (measure, dimension, filter, page) |
|---|---|---|
| Gross incurred | `loss_claims_financial_detail.incurred_total` (`is_current = true`) | numerator of Gross Loss Ratio |
| Recoveries | `loss_claims_financial_detail.recovered_total` | Net Incurred Loss |
| Premium | `pas_policy.gross_premium`, `currency_code` | denominator (proxy) |
| USD totals | `claims_stats_policy_summary.incurred_usd`, `paid_usd`, `gross_premium_usd`, `loss_ratio` | precomputed check of ratio logic |
| Claim count | `claims_stats_policy_summary.claims_count` | frequency, severity |
| FX | `fx_rates.rate_to_usd`, `rate_type`, `effective_date` | USD conversion |

## Open questions
* Is `gross_premium` written, earned, deposit or adjusted? Can earned premium be derived (pro rata over inception to expiry)?
* Are claim amounts at 100% or at the `hereto_share_pct` share, and is premium on the same basis?
* Which FX rate type and as-at date are authoritative for USD reporting?
* How are general average claims identified in the data?

## Sources
1. [Glossary of Insurance Terms](https://content.naic.org/glossary-insurance-terms?id=37) — NAIC
2. [pfr-24](https://content.naic.org/sites/default/files/pfr-24.pdf#page=18) — NAIC
3. [Attachment I (BWG materials)](https://content.naic.org/sites/default/files/call_materials/BWG%2005.26.21%20Materials.pdf#page=45) — NAIC, 2021
4. [Terms and Calculations](https://content.naic.org/sites/default/files/publication-aut-pb-auto-insurance-database.pdf#page=7) — NAIC
5. [2026 Annual Statement Instructions](https://content.naic.org/sites/default/files/publication-asi-tua-25.pdf#page=323) — NAIC
6. [SSAP 55 issue paper](https://content.naic.org/sites/default/files/inline-files/055_t.pdf#page=9) — NAIC
7. [Glossary - IRMI](https://www.irmi.com/glossary?page=219) — IRMI
8. [loss reserve - IRMI](https://www.irmi.com/term/insurance-definitions/loss-reserve) — IRMI
9. [Measuring Exposure in Business Insurance](https://www.irmi.com/articles/expert-commentary/measuring-exposure-in-business-insurance) — IRMI
10. [4 Marine Open Policy](https://iumi.com/wp-content/uploads/2025/01/Guide_to_Marine_Cargo_Insurance.pdf#page=18) — IUMI, 2025
11. [Lloyd's Cargo Claims and Recoveries Manual](https://assets.lloyds.com/assets/pdf-how-we-train-and-examine-lloyds-agents-2019-sept-cargo-claims-and-recoveries-manual/1/pdf-how-we-train-and-examine-lloyds-agents-2019-Sept-Cargo-Claims-and-Recoveries-Manual.pdf#page=126) — Lloyd's Agency, 2019
12. [Lloyd's Coverholder Reporting Standards Version 5.2](https://assets.lloyds.com/media/b52b8b28-d1dc-42ad-b471-9df868576b56/pdf-reporting-standards-lloyds-coverholder-reporting-standards-user-guide-V52.pdf#page=34) — Lloyd's
