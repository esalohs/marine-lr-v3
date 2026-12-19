# Session 08: Genie Agent Curation — marine_cargo_loss_ratio

Build run 355459997171461, wave 4, session 08. Date: 2026-12-19.

## Result: pass

One Genie Agent (`marine_cargo_loss_ratio_agent`) curated from 3 registered metric views. All acceptance criteria met.

## Agent plan

* `plan_agents(mvs, max_per_agent=30)` returned 1 agent (3 views <= effective max 30).
* Agent name: `marine_cargo_loss_ratio_agent`.
* Metric views: `mv_marine_cargo_loss_ratio_claims` (claims_experience), `mv_marine_cargo_loss_ratio_loss_ratio` (loss_ratio_performance), `mv_marine_cargo_loss_ratio_premium` (premium_exposure).

## Content

### Sample questions (10)

1. What is the gross loss ratio by underwriting year?
2. What is the total gross incurred loss in USD by client?
3. How many claims are there per underwriting year and what is the claim frequency?
4. What is the gross written premium by client and underwriting year?
5. Which clients have the highest average claim severity?
6. What is the net loss ratio for non general average claims by underwriting year?
7. What is the total paid loss versus outstanding loss by underwriting year?
8. How much premium is written per policy on average?
9. What are the open claim counts by client?
10. How does general average incurred loss compare to non general average by year?

Each traceable to a KPI in `docs/research/02_kpi_definitions.md`: loss ratio (#1, #6), incurred loss (#2), claim frequency (#3), written premium (#4, #8), severity (#5), paid/outstanding split (#7), open claims (#9), general average (#10).

### Text instructions (2, merged into 1 by build_space)

1. **Navigational (unencoded rule):** directs loss-ratio-level questions to the loss_ratio view, claim-level detail to the claims view, policy-level premium to the premium view. Reason: the three views serve different grains and use cases; the metric view YAML cannot express this navigation.
2. **Ratio recomputation (unencoded rule):** never sum or average per-row ratio columns; recompute from summed numerators and denominators using MEASURE(). Reason: the data quality flag in `docs/data_profiles/published/data_model_summary.md` warns about this, and the metric view measures enforce it, but a text instruction reinforces the rule for free-form SQL.

### Example SQL (2, multi-step only)

1. **Period-over-period loss ratio by client (2024 vs 2025):** uses MEASURE() with FILTER per year, ordering by the 2025 ratio. Multi-step: two filtered aggregations in one query.
2. **Top 5 clients by gross incurred with claim count and severity:** uses ORDER BY + LIMIT with three measures. Multi-step: ranking with multiple derived columns.

### Join specs: none

No cross-view join specs added. The verified joins in `docs/data_profiles/published/data_model_summary.md` are all within individual metric views (each YAML already has them). The summary notes "No direct join between fct_claim_financial and fct_premium" — combine at a shared grain after aggregating, never row to row.

## Files changed

| path | action |
|---|---|
| ontology-genie-agents/agents/marine_cargo_loss_ratio_agent.geniespace.json | created (workspace import API; SHA256 verified) |
| ontology-genie-agents/resources/genie_agents.yml | edited (replaced ontology_agent placeholder) |
| docs/domain_manifest.yml | created (write_domain_manifest) |

## Checks

| check | result | detail |
|---|---|---|
| validate_space | pass | 0 errors |
| tokenization | pass | no literal catalog, schema or warehouse id in committed agent file |
| render + --check (information_schema) | pass | all 3 metric views found as METRIC_VIEW in crb_we_marine_uat.dev_ethan_lee_published_v3 |
| bundle validate --strict --target dev | pass | Validation OK! |

## Requests

None.

## Decisions

* One agent for the domain (3 views, well under the 30 limit). Consistent with PROJECT_MEMORY decision #1 and `docs/research/05_domain_subdomain_proposal.md` line 29.
* The old `ontology_agent` placeholder entry was replaced, not deleted (no file deletion per skill rules; the `.gitkeep` in `agents/` stays). The placeholder `agents/ontology_agent.geniespace.json` file was never created by the scaffold, so there is nothing to delete or request deletion for.
* `docs/domain_manifest.yml` is a proposal only (per skill). Creating UC domains/subdomains is opt-in by the owner.

## SDK

Installed wheel: `genie_ontology_modeled_knowledge_sdk-0.1.8-py3-none-any.whl` from `/Volumes/crb_we_genie_build_waves_uat/ontology_sdk_v3/sdk_wheels/releases/0.1.8/`.
