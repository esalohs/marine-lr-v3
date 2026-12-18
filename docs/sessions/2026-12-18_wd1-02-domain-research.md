# Session 02 — Domain research (wave d1, run 9015116680431)

Mode: edit. Branch: development. Status: pass.

## Problems
* The UC session-runner skill could not be loaded, so the workspace fallback SKILL.md was used.
* `%pip install` of SDK 0.1.8 failed with exit status 2. Installing it with `python -m pip` in a subprocess worked.
* Workspace files must be written with workspace file tools, not from code. The terms were rendered with `pages.write_terms` into a local temp folder and parsed there with `pages.parse_glossary` (23 of 23 parsed, 0 rejects). The same rendered text was then written to docs/semantics/ with workspace file tools. `parse_glossary` was not re-run directly against the workspace folder.

## Changes
* docs/research/01_domain_overview.md, 02_kpi_definitions.md, 03_regulatory_context.md, 04_industry_benchmarks.md, 05_domain_subdomain_proposal.md
* docs/semantics/: 23 term files (accident_year, average_claim_severity, cause_of_loss, claim_frequency, claim_status, conveyance_limit, deposit_premium, earned_premium, general_average, gross_loss_ratio, incurred_loss, loss_ratio, net_incurred_loss, net_loss_ratio, open_cover, outstanding_loss, paid_loss, paid_loss_ratio, recoveries, reporting_currency_conversion, signed_line, underwriting_year, written_premium)

## Decisions
* File names follow the domain-research skill (01_domain_overview, 04_industry_benchmarks) rather than the plan's 01_terminology and 04_benchmarks.
* Subdomains: claims_experience, premium_exposure, loss_ratio_performance, data_quality_evidence. client_party and fx_rates are shared, with claims_experience as their home.
* Loss ratio, earned premium and claim frequency are marked as proxies: only written gross premium exists, and there is no exposure measure.
* Coded columns (claim status, cause of loss, FX rate type) have `## Values from EDA` with values_from_eda: true. Code meanings were not guessed.
* Table names are used without catalog or schema prefixes.

## Checks
* research_docs_present: pass. All 5 docs exist, each with a Sources section of https links. Docs 01-04 have at least 3 sources each (13 unique in 01 with one listed twice, then 12, 11 and 4).
* subdomain_assignment: pass. All 12 source tables are assigned once. Two shared tables have a home subdomain.
* glossary_count: pass. 23 files, which meets the minimum of 10.
* glossary_parse: pass. Ran on the rendered copy in a temp folder: 23 parsed, 0 rejects. Every data_usage starts with `Source tables:`.
* web_search_budget: pass. 7 of 10 searches used.

## Requests (owner)
* Is gross_premium deposit or adjusted, and written or earned?
* What does hereto_share_pct mean (signed line?), and are claims at 100% or at share?
* Which column flags general average claims, and which identifies the conveyance (vessel or voyage)?
* Gross vs net basis, and which FX rate type and as-at date to use.
* Confirm the data_quality_evidence tables are out of scope. Domain creation in UC is opt-in.

Web searches used: 7.
