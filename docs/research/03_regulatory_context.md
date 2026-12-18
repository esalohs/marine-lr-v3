# 03 Regulatory Context — marine_cargo_loss_ratio

## Summary
Marine cargo is not reported as a standalone regulatory class. Under Solvency II it sits in non-life line of business 6, marine, aviation and transport, which explicitly includes goods in transit ([Commission Delegated Regulation (EU) 2015/35](https://eur-lex.europa.eu/legal-content/EN/TXT/PDF/?uri=CELEX%3A32015R0035#page=227)); the authorisation class is Class 7, goods in transit ([Classes of Non-Life Insurance - EIOPA](https://www.eiopa.europa.eu/rulebook/solvency-ii-single-rulebook/article-2408_en)). At Lloyd's, cargo has its own risk codes and maps to the marine bucket ([Market Analysis Risk Code Mappings](https://assets.lloyds.com/media/813540a9-5d8b-4648-bc37-b742239eaa6d/Risk-code-mappings-and-descriptions.pdf#page=62)). US statutory reporting rules set how salvage and subrogation affect reported losses ([2026 Annual Statement Instructions](https://content.naic.org/sites/default/files/publication-asi-tua-25.pdf#page=323)). The source tables are labelled synthetic test data with no real person data, so no privacy regime applies to this build's data, though the production equivalents would carry insured names.

## Findings

### Solvency II classification
* Line of business 6 covers damage to or loss of goods in transit or baggage irrespective of the form of transport, plus vessel, aircraft and carrier liability ([Commission Delegated Regulation (EU) 2015/35](https://eur-lex.europa.eu/legal-content/EN/TXT/PDF/?uri=CELEX%3A32015R0035#page=227)).
* Directive 2009/138/EC Annex I Class 7 is goods in transit, all damage or loss irrespective of the form of transport ([Classes of Non-Life Insurance - EIOPA](https://www.eiopa.europa.eu/rulebook/solvency-ii-single-rulebook/article-2408_en)); EIOPA's Q&A confirms the scope ([3144 - EIOPA Q&A](https://www.eiopa.europa.eu/qa-regulation/questions-and-answers-database/3144_en)).

### Lloyd's risk codes and returns
* The Lloyd's risk code listings are the authoritative source for risk codes ([Risk codes - Lloyd's](https://www.lloyds.com/market-resources/underwriting/risk-codes)). Cargo-related codes include V (cargo), VL (legal liability for cargo) and VX (excess of loss cargo) ([Market Analysis Risk Code Mappings](https://assets.lloyds.com/media/813540a9-5d8b-4648-bc37-b742239eaa6d/Risk-code-mappings-and-descriptions.pdf#page=62)).
* Lloyd's return instructions map cargo into the marine bucket of its line of business structure ([RRQ Return Instructions June 2024](https://assets.lloyds.com/media/1d9ce84f-4e74-4df8-bdf5-e54df33aee7e/RRQ-Return-Instructions-June-2024.pdf#page=23)).

### Catastrophe codes
* Lloyd's catastrophe codes identify claims from a named event for reporting; certain codes must be reported in quarterly returns, even on a nil basis ([Catastrophe Codes - Lloyd's](https://www.lloyds.com/market-resources/claims-for-market-participants/catastrophe-portal/catastrophe-codes)).

### Sanctions
* Lloyd's flags marine open cargo covers and line slips as places where sanctions clauses should be considered, because insureds, activities or locations may be declared later without prior approval ([Y4832 - Lloyd's Sanctions Guidance](https://assets.lloyds.com/media/9e304da6-f185-49b3-b706-c83f04b16a0b/Y4832.pdf#page=6)). Lloyd's names marine cargo as a class with heightened financial crime risk ([Financial Crime Compliance Framework - Lloyd's](https://www.lloyds.com/market-resources/regulatory-information/financial-crime-delegated-authorities/compliance-framework)).

### Loss reporting rules (US statutory)
* Paid losses are reported net of realized, not anticipated, salvage and subrogation; case reserves are not reduced for anticipated recoveries; IBNR may allow for expected recoveries ([2026 Annual Statement Instructions](https://content.naic.org/sites/default/files/publication-asi-tua-25.pdf#page=323)). Anticipated salvage and subrogation may be considered in ultimate incurred losses ([SSAP 55 issue paper](https://content.naic.org/sites/default/files/inline-files/055_t.pdf#page=9)).

### Privacy
* The source table comments state the data is synthetic and claimant names are null. No privacy rule applies to this dataset. Production insured and claimant names would need the usual personal data controls (not researched further; regulatory budget spent on classification and loss reporting).

## Relevance to the source tables
| Finding | Table / column | How it is used (measure, dimension, filter, page) |
|---|---|---|
| Lloyd's risk code | `eclipse_loss.RiskCode` | dimension (coded; values from EDA) |
| Catastrophe code | `eclipse_loss.lloydscatastrophecode`, `CATStartdate`, `CATEnddate` | filter, page |
| Class of business | `eclipse_loss.ClassOfBusiness`, `loss_claims.coverage_type` | filter |
| Realized recoveries only | `loss_claims_financial_detail.recovered_total`; `eclipse_loss.RecoveryEstimated` (anticipated, exclude from net paid) | net measures |
| Synthetic data | all tables | no privacy masking needed for this build |

## Open questions
* Which regulatory basis (Lloyd's, Solvency II, US statutory or none) should the owner's net-of-recoveries rule follow?
* Is `RecoveryEstimated` an anticipated recovery that must be kept out of net paid?

## Sources
1. [Commission Delegated Regulation (EU) 2015/35](https://eur-lex.europa.eu/legal-content/EN/TXT/PDF/?uri=CELEX%3A32015R0035#page=227) — EUR-Lex, 2014
2. [Classes of Non-Life Insurance](https://www.eiopa.europa.eu/rulebook/solvency-ii-single-rulebook/article-2408_en) — EIOPA Single Rulebook
3. [3144 - Questions and Answers](https://www.eiopa.europa.eu/qa-regulation/questions-and-answers-database/3144_en) — EIOPA
4. [Risk codes - Lloyd's](https://www.lloyds.com/market-resources/underwriting/risk-codes) — Lloyd's
5. [Market Analysis Risk Code Mappings](https://assets.lloyds.com/media/813540a9-5d8b-4648-bc37-b742239eaa6d/Risk-code-mappings-and-descriptions.pdf#page=62) — Lloyd's
6. [RRQ Return Instructions June 2024](https://assets.lloyds.com/media/1d9ce84f-4e74-4df8-bdf5-e54df33aee7e/RRQ-Return-Instructions-June-2024.pdf#page=23) — Lloyd's, 2024
7. [Catastrophe Codes - Lloyd's](https://www.lloyds.com/market-resources/claims-for-market-participants/catastrophe-portal/catastrophe-codes) — Lloyd's
8. [Y4832 - Lloyd's Sanctions Guidance](https://assets.lloyds.com/media/9e304da6-f185-49b3-b706-c83f04b16a0b/Y4832.pdf#page=6) — Lloyd's
9. [Financial Crime Compliance Framework](https://www.lloyds.com/market-resources/regulatory-information/financial-crime-delegated-authorities/compliance-framework) — Lloyd's
10. [2026 Annual Statement Instructions](https://content.naic.org/sites/default/files/publication-asi-tua-25.pdf#page=323) — NAIC
11. [SSAP 55 issue paper](https://content.naic.org/sites/default/files/inline-files/055_t.pdf#page=9) — NAIC
