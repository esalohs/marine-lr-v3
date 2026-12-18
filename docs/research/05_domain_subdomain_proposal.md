# 05 Domain / Subdomain Proposal — marine_cargo_loss_ratio

## Proposed domain
* Name: marine_cargo_loss_ratio
* Description: Marine cargo claims, premium and loss ratio by underwriting year, client and conveyance, gross and net of recoveries, in original currency and USD, with general average tracked separately.

## Subdomains
| subdomain | description | source tables | candidate metric views | glossary terms |
|---|---|---|---|---|
| claims_experience | Claim movements and balances: paid, outstanding, incurred, recoveries, claim counts, general average population | eclipse_loss, loss_claims, loss_claims_financial_detail, claims_stats_claim_lines, client_party (shared), fx_rates (shared) | mv_marine_cargo_loss_ratio_claims, mv_marine_cargo_loss_ratio_general_average | Incurred Loss, Paid Loss, Outstanding Loss, Recoveries, General Average, Claim Status, Accident Year, Average Claim Severity, Reporting Currency Conversion |
| premium_exposure | Policies, insured, share and premium; open cover terms | pas_policy, claim_policy, client_party (shared), fx_rates (shared) | mv_marine_cargo_loss_ratio_premium | Written Premium, Earned Premium, Deposit Premium, Open Cover, Conveyance Limit, Signed Line, Underwriting Year |
| loss_ratio_performance | Loss ratios combining claims and premium at underwriting year, client and conveyance grain | claims_stats_policy_summary, client_party (shared), fx_rates (shared) | mv_marine_cargo_loss_ratio_loss_ratio | Loss Ratio, Gross Loss Ratio, Net Loss Ratio, Paid Loss Ratio, Claim Frequency |
| data_quality_evidence | Pipeline test, contract check and report parse evidence; not business facts | contract_check_results, report_parse_results, test_results | none proposed (likely excluded in scope) | none |

The semantic layer will read the published tables the pipeline creates (designed at Gate 1); this proposal assigns the current source tables, and each published table should inherit the subdomain of the source table it mainly derives from.

## Shared dimensions
| table | used by subdomains | home subdomain (tie-break) |
|---|---|---|
| client_party | claims_experience, premium_exposure, loss_ratio_performance | claims_experience |
| fx_rates | claims_experience, premium_exposure, loss_ratio_performance | claims_experience |

Tie-break: in `02_kpi_definitions.md`, claims_experience KPIs (Incurred, Paid, Outstanding, Recoveries, Net Incurred, Severity, GA Incurred) need client and USD conversion more often than the other subdomains, so it is the home for both shared tables.

## Rationale
* Loss ratio needs both sides: claims (numerator) and premium (denominator) come from different source systems ([02 KPI definitions](02_kpi_definitions.md); [Glossary of Insurance Terms - NAIC](https://content.naic.org/glossary-insurance-terms?id=37)). Keeping claims and premium apart and joining them in a loss ratio subdomain mirrors that.
* General average adjusts over years and is tracked as its own population ([Lloyd's Cargo Claims and Recoveries Manual](https://assets.lloyds.com/assets/pdf-how-we-train-and-examine-lloyds-agents-2019-sept-cargo-claims-and-recoveries-manual/1/pdf-how-we-train-and-examine-lloyds-agents-2019-Sept-Cargo-Claims-and-Recoveries-Manual.pdf#page=125)); it is a metric view within claims_experience rather than a subdomain, because it shares the claims tables.
* Open cover terms (deposit premium, conveyance limits) belong with premium ([4 Marine Open Policy](https://iumi.com/wp-content/uploads/2025/01/Guide_to_Marine_Cargo_Insurance.pdf#page=18)).
* Total candidate metric views is 4, well under max_metric_views_per_agent (30), so one agent suffices.

## Alternatives considered
* One subdomain for everything: simpler, but hides the claims vs premium split that drives the gross/net and deposit/adjusted decisions.
* A separate general_average subdomain: rejected because it has no tables of its own.

## Owner decisions needed
* [ ] Create the domain and subdomains in UC (opt-in)
* [ ] Confirm data_quality_evidence tables are out of the semantic layer

## Sources
1. [Glossary of Insurance Terms](https://content.naic.org/glossary-insurance-terms?id=37) — NAIC
2. [Lloyd's Cargo Claims and Recoveries Manual](https://assets.lloyds.com/assets/pdf-how-we-train-and-examine-lloyds-agents-2019-sept-cargo-claims-and-recoveries-manual/1/pdf-how-we-train-and-examine-lloyds-agents-2019-Sept-Cargo-Claims-and-Recoveries-Manual.pdf#page=125) — Lloyd's Agency, 2019
3. [4 Marine Open Policy](https://iumi.com/wp-content/uploads/2025/01/Guide_to_Marine_Cargo_Insurance.pdf#page=18) — IUMI, 2025
