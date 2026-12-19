# Session wd7-28: profile the published tables

* Session 28, wave d7, run 998160774028158, mode edit (allow_execute), branch development (Git folder checked read-only via the Repos API; head 1dabedc5).
* Plan: docs/plans/plans/28_profile_published.md. Skill: ontology-deep-eda (user skill). The UC skill genie_build_session_runner could not be loaded; the workspace fallback SKILL.md was followed.
* Inputs: session 25 summary (pipeline 2587879d-048b-41fd-98c3-cd9bb2d7d568 update COMPLETED), sdk_config.json source_schemas = crb_we_marine_uat.dev_ethan_lee_published_v3.

## What was profiled

* 5 published materialized views: dim_client (45 rows), dim_policy (219), fct_premium (219), fct_claim_financial (447), loss_ratio_by_year_client (216). All figures exact.
* Internal `__materialization_*` tables in the schema were skipped (pipeline internals).
* Grain verified by pattern C on every table (0 duplicates). 6 joins verified with pattern G, D and D2: 5 many_to_one, 1 one_to_one (fct_premium -> dim_policy); 0 non-null orphans on every join.

## Findings for metric view synthesis (session 05)

* client_party_id is null on 10 of 219 policies (premium 5,000,000 USD); use LEFT joins to dim_client.
* fct_claim_financial has 2 rows per claim for most claims (447 rows, 223 claims); count claims with SUM(claim_count) or COUNT(DISTINCT claim_id).
* Native amounts mix USD/GBP/EUR; sum only `_usd` columns. Recoveries are 0 everywhere, so gross = net.
* loss_ratio_by_year_client ratios are per row (do not sum); the one general_average row has premium 0 and null ratios.
* Totals match session 25: premium 136,000,000 USD; gross incurred 25,233,969.99 USD.
* dim_client.client_name marked sensitive (values withheld).

## Problems and not available

* DESCRIBE DETAIL / DESCRIBE HISTORY fail on materialized views (EXPECT_TABLE_NOT_VIEW): size/files not reported; cadence taken from information_schema.tables.last_altered.
* Lineage returned 0 entries; usage 1 query per table (join/filter extraction skipped).

## Files

* docs/data_profiles/published/{dim_client, dim_policy, fct_premium, fct_claim_financial, loss_ratio_by_year_client, data_model_summary}.md (new).

## Checks

* One profile per published table (5/5): pass.
* Every join row has verified_cardinality and query_used (6/6): pass.
* No sensitive row values: pass.
* Read-only SQL only; no Git commands: pass.

## Requests

* None.
