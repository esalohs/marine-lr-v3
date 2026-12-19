# Session 05 (wave 2): Metric View YAML Synthesis

* Build run: 355459997171461 (continuation 0). Mode: edit, allow_execute (read-only SQL only).
* Branch check: Git folder on `development` (head 1b253ba). No Git commands run.
* SDK: installed wheel `0.1.8` from the `sdk_wheels` volume; `__version__` 0.1.8.
* Skill: `ontology-mv-synthesis` loaded by name (user skill), with its `references/yaml-patterns.md`.

## Inputs used
* Data engineering is on: designed on the published tables in `sdk_config.json` `source_schemas` (dev published schema), from `docs/data_profiles/published/*.md` and `reviews/decisions.yaml` (Gate 1 + Gate 2). Source-table profiles not used.
* `docs/research/02_kpi_definitions.md`, `05_domain_subdomain_proposal.md`, glossary `docs/semantics/*.md` (parsed with `pages.parse_glossary` for synonyms).
* `docs/context/`: no supplemental inputs were provided (00_source_inventory.md), so no extra business rules came from context; rules came from decisions.yaml and the published profiles.

## Metric views written (domain `marine_cargo_loss_ratio`)
| view | source (grain) | subdomain | joins (verified) |
|---|---|---|---|
| mv_marine_cargo_loss_ratio_claims | fct_claim_financial (claim x participation x currency, 447 rows) | claims_experience | dim_policy many_to_one, dim_client many_to_one |
| mv_marine_cargo_loss_ratio_premium | fct_premium (policy, 219 rows) | premium_exposure | dim_policy one_to_one (declared many_to_one + rely), dim_client many_to_one |
| mv_marine_cargo_loss_ratio_loss_ratio | loss_ratio_by_year_client (UW year x client x population, 216 rows) | loss_ratio_performance | dim_client many_to_one |

Every join has a `# verified:` line from `docs/data_profiles/published/data_model_summary.md` (orphan_rate 0.0). Metric view joins are left outer, so the 10 client-less policies keep their premium (decision `premium_client_attribution` = unattributed_client_row: `Client Name` shows 'Unattributed client', plus a `Client Attribution` dimension). No join between fct_claim_financial and fct_premium (no row-level key; fan-out), so the loss ratio is built on the pipeline's pre-aggregated table, which reproduces both fact totals.

Decision: the research proposal's `mv_marine_cargo_loss_ratio_general_average` is not a separate view. General average has the same table and grain as claims, so it is a `Claim Population` / `Is General Average` dimension plus GA-filtered measures in the claims view (and `Claim Population` in the loss ratio view). This follows the skill rule "one view per business process and grain".

## KPI -> metric view mapping
| KPI (02_kpi_definitions) | view | measure(s) |
|---|---|---|
| Incurred Loss | claims | Gross Incurred Loss (USD), Gross Incurred Loss (Native Currency) |
| Paid Loss | claims | Paid Loss (USD), Paid Loss (Native Currency) |
| Outstanding Loss | claims | Outstanding Loss (USD), Outstanding Loss (Native Currency) |
| Recoveries | claims | Recoveries (USD) (0 in the data; decision recoveries_source = proceed_without) |
| Net Incurred Loss | claims | Net Incurred Loss (USD) |
| General Average Incurred | claims | General Average Incurred Loss (USD), General Average Claim Count |
| Average Claim Severity | claims (claim grain); also in loss_ratio for year x client cuts | Average Claim Severity (USD) |
| Written Premium | premium | Gross Written Premium (USD), Gross Written Premium (Premium Currency), Policy Count |
| Earned Premium | premium (proxy) | Gross Written Premium (USD) (synonym Earned Premium; decision premium_basis = gross_premium_as_recorded) |
| Gross Loss Ratio (headline) | loss_ratio | Gross Loss Ratio (decision loss_basis = gross_headline_net_also) |
| Net Loss Ratio | loss_ratio | Net Loss Ratio |
| Claim Frequency | loss_ratio | Claim Frequency (claims per policy, proxy) |
| Paid Loss Ratio | not mapped | see Gaps |

Accident Year and Underwriting Year are dimensions (claims view has both; underwriting_year_basis = policy_inception_year). Conveyance is `Conveyance` (conveyance_proxy, decision conveyance_source = location_as_proxy) in the claims view only.

## Gaps (no invented formulas)
* Paid Loss Ratio: the published loss ratio table has no paid column, and paid (claims) and premium have no shared row-level key. Not modelled. Request to the owner/pipeline: add `paid_usd` (and `outstanding_usd`) to `loss_ratio_by_year_client`; then add `Paid Loss Ratio` = paid / premium to the loss ratio view.
* Loss ratio by conveyance: premium has no conveyance, so only claims are cut by conveyance.
* Deposit / adjusted premium, original-currency premium, recoveries: no data (Gate 1 proceed_without). Measures say so in their comments.

## Owner decision notes
* No KPI has two competing formulas in the published data: gross and net incurred are equal (no recoveries) and both are exposed as separate measures per decision loss_basis. Severity uses gross incurred.
* `Client Name` is sensitive (profile flag); it is exposed as a dimension because client is a requested cut. Agent curation should not put client name values in sample questions.

## Materialization ranking
Thresholds from the skill (profiles state none different): >= 10M rows (none: all tables <= 447 rows), >= 3 joins (none), headline KPI (loss ratio).

| view | joins | source rows | score | headline KPI | materialized |
|---|---|---|---|---|---|
| mv_marine_cargo_loss_ratio_claims | 2 | 447 | 894 | no | no (no threshold met) |
| mv_marine_cargo_loss_ratio_premium | 2 | 219 | 438 | no | no (no threshold met) |
| mv_marine_cargo_loss_ratio_loss_ratio | 1 | 216 | 216 | yes (Gross Loss Ratio) | yes: `loss_ratio_by_year_population` (Underwriting Year, Claim Population), relaxed, every 6 hours, refresh_policy auto, cluster_by auto |

One block in the domain (cap 3).

## Checks
* `python -m genie_ontology_modeled_knowledge_sdk.mv_yaml validate metric_views` (from ontology-metric-views): exit 0, "3 file(s) checked: 0 error(s), 0 warning(s)".
* `manifest.json`: entries from `manifest.build_manifest(metric_views, bundle_root=ontology-metric-views)`; the file was written with the workspace file tool (sessions may not write workspace files from code) in the same 2-space JSON format as `write_manifest`. Re-read check: file == build_manifest output, `validate_manifest_json(..., base_dir=bundle root)` returns [], sorted by name, lists all 3 YAML files.
* No literal catalog/schema: every `source:` uses `${source_catalog}.${source_schema}`; no workspace values in YAML (grep for catalog name and hosts: none).
* `mv_yaml.render_ddl` with dev params: no `${` left in any DDL.
* Read-only SQL cross-check of the measure expressions against the published tables: gross incurred USD 25,233,969.99, paid USD 25,158,569.99, outstanding USD 75,400, claims 223 (SUM claim_count), open claims 2, GA incurred 92,000; premium 136,000,000 on 219 policies; loss ratio table total 0.185544 with the same incurred and premium totals. Left joins keep row counts (447 / 219 / 216: no fan-out). By year: 2023 general average ratio null (premium 0), 2026 ratio 0 (decision uw_2026_zero_loss_ratio). Totals equal the published profiles.
* `bundle validate --strict --target dev` on ontology-metric-views: Validation OK.
* Platform dry run (scratch registration): skipped, no `sql.ddl` authorization in this session. Registration (session 06) is the first platform check, notably for the `materialization` block and FILTER measures.

## Files
* ontology-metric-views/metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_claims.yml
* ontology-metric-views/metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_premium.yml
* ontology-metric-views/metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_loss_ratio.yml
* ontology-metric-views/metric_views/manifest.json

## Requests
* owner (pipeline): add paid_usd / outstanding_usd to loss_ratio_by_year_client to enable Paid Loss Ratio (normal).
