# 04 Industry Benchmarks — marine_cargo_loss_ratio

## Summary
IUMI publishes cargo loss ratios by underwriting year. The US cargo total loss ratio was 73% for 2024 and ranged 49% to 73% over 2015-2024 ([IUMI Stats 2025](https://iumi.com/wp-content/uploads/2026/02/IUMI-Stats-Report-2025-2.pdf#page=20)). European cargo ultimate loss ratios were about 58.5% to 66.5% for 2020-2024 ([Global Marine Insurance Report 2024 - IUMI](https://iumi.com/wp-content/uploads/2025/09/Global_Marine_Insurance_Report_2024-1.pdf#page=18)), and IUMI describes the European average as about 60-65% since 2021 ([IUMI press release](https://iumi.com/news/press-release/steady-insurance-markets-for-hull-and-cargo-in-2024-but-offshore-energy-business-is-challenged-headwinds-loom-for-all-markets-reports-iumi/)). These are market aggregates; the source tables are synthetic, so they are a sense check, not a target.

## Findings

### Benchmark table
| kpi | value_or_range | tier | as_of | source |
|---|---|---|---|---|
| Cargo gross (total) loss ratio, US | 73% | market total, underwriting year 2024 | IUMI Stats 2025 | [IUMI Stats 2025](https://iumi.com/wp-content/uploads/2026/02/IUMI-Stats-Report-2025-2.pdf#page=20) |
| Cargo gross (total) loss ratio, US | 49% (2023), 55% (2022), 56% (2021), 51% (2020), 68% (2019), 62% (2018), 54% (2017), 50% (2016), 67% (2015) | market total, by underwriting year | IUMI Stats 2025 | [IUMI Stats 2025](https://iumi.com/wp-content/uploads/2026/02/IUMI-Stats-Report-2025-2.pdf#page=20) |
| Cargo gross premium and incurred, US | premium USD 1.62 bn, incurred USD 1.15 bn | market total, 2024 | IUMI Stats 2025 | [IUMI Stats 2025](https://iumi.com/wp-content/uploads/2026/02/IUMI-Stats-Report-2025-2.pdf#page=20) |
| Cargo ultimate loss ratio, Europe | about 66.5% (2024), 64.0% (2023), 62.0% (2022), 61.5% (2021), 58.5% (2020) | market total, by underwriting year | IUMI 2025 report | [Global Marine Insurance Report 2024 - IUMI](https://iumi.com/wp-content/uploads/2025/09/Global_Marine_Insurance_Report_2024-1.pdf#page=18) |
| Cargo ultimate loss ratio, Europe | about 72.5% (2019), 88.0% (2018), 79.0% (2017), 85.0% (2016), 68.5% (2015) | market total, by underwriting year | IUMI 2025 report | [Global Marine Insurance Report 2024 - IUMI](https://iumi.com/wp-content/uploads/2025/09/Global_Marine_Insurance_Report_2024-1.pdf#page=18) |
| Cargo loss ratio, Europe typical range | about 60-65% since 2021 | market average | 2025 | [IUMI press release](https://iumi.com/news/press-release/steady-insurance-markets-for-hull-and-cargo-in-2024-but-offshore-energy-business-is-challenged-headwinds-loom-for-all-markets-reports-iumi/) |
| Lloyd's marine, aviation and transport combined ratio | 104.3% (2024), 99.1% (2023); accident year ratio 92.9% (2024) | Lloyd's class (not cargo only) | March 2025 | [Lloyd's marine, aviation and transport combined ratio deteriorates to 104.3% for 2024 - The Insurer](https://www.theinsurer.com/ti/news/lloyds-marine-aviation-and-transport-combined-ratio-deteriorates-to-1043-for-2025-03-20/) |
| Cargo net loss ratio (net of recoveries) | not found | | | |
| Cargo loss ratio median / top quartile by insurer | not found | | | |
| Cargo claim frequency | not found | | | |
| Cargo average claim severity | not found | | | |
| General average share of cargo incurred | not found | | | |

### Notes
* IUMI reports cargo as stable in 2024 with no major catastrophe and no severe loss activity ([IUMI press release](https://iumi.com/news/press-release/steady-insurance-markets-for-hull-and-cargo-in-2024-but-offshore-energy-business-is-challenged-headwinds-loom-for-all-markets-reports-iumi/)).
* Recent underwriting years are immature; IUMI's European figures are ultimate (projected) ratios ([Global Marine Insurance Report 2024 - IUMI](https://iumi.com/wp-content/uploads/2025/09/Global_Marine_Insurance_Report_2024-1.pdf#page=18)).

## Relevance to the source tables
| Finding | Table / column | How it is used (measure, dimension, filter, page) |
|---|---|---|
| Market gross loss ratio 50-75% | `claims_stats_policy_summary.loss_ratio` | sense check on ratio scale (fraction vs percent) |
| Underwriting year basis | `pas_policy.inception` year | dimension matches IUMI basis |
| Immature years | `loss_claims_financial_detail.valued_as_of` | page note on maturity |

## Open questions
* Should the metric views show the ratio as a fraction (as `loss_ratio` does) or a percent?
* Benchmarks are gross, market-wide and underwriting year; client-level ratios will vary widely and should not be flagged against them.

## Sources
1. [IUMI Stats 2025](https://iumi.com/wp-content/uploads/2026/02/IUMI-Stats-Report-2025-2.pdf#page=20) — IUMI, 2026
2. [Global Marine Insurance Report 2024](https://iumi.com/wp-content/uploads/2025/09/Global_Marine_Insurance_Report_2024-1.pdf#page=18) — IUMI, 2025
3. [Steady insurance markets for hull and cargo in 2024](https://iumi.com/news/press-release/steady-insurance-markets-for-hull-and-cargo-in-2024-but-offshore-energy-business-is-challenged-headwinds-loom-for-all-markets-reports-iumi/) — IUMI, 2025
4. [Lloyd's marine, aviation and transport combined ratio deteriorates to 104.3% for 2024](https://www.theinsurer.com/ti/news/lloyds-marine-aviation-and-transport-combined-ratio-deteriorates-to-1043-for-2025-03-20/) — The Insurer, 2025-03-20
