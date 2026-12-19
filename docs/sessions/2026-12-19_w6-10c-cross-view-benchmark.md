# Session 10c (wave 6): cross-view benchmark questions

* Build run: 355459997171461, edit mode, branch development, git head 58210169fb5f1169dcaaee08c60dc555789c09f3.
* Plan: docs/plans/plans/10_benchmark_authoring.md (10c: questions spanning two or more metric views, ids prefixed x-).
* SDK: genie_ontology_modeled_knowledge_sdk `__version__` 0.1.8, installed from the 0.1.8 release wheel. `%pip` failed, so pip was run through subprocess.

## Outputs
* docs/tuning/benchmark/cross_view.yml: 52 questions (x-001 to x-052) across the claims, loss_ratio and premium metric views. SQL is tokenized with `${target_catalog}.${target_schema}`.
* docs/tuning/benchmark/cross_view_notes.md: state and row count for each question, data caveats, and the coverage result.

## Checks
* expected_sql runs: all 52 statements were rendered with crb_we_marine_uat.dev_ethan_lee_published_v3 and ran read-only on warehouse 5515d771ccfdc65c. All 52 reached SUCCEEDED.
* File fidelity: the workspace file was reloaded with benchmark.load_questions. Its ids, questions, SQL and tags match the validated set, with 52 unique ids.
* Coverage on this file alone: every type used, every measure and dimension tagged, cross-view share 1.0. Views: claims 47, loss_ratio 12, premium 49. The only problem is the combined-set minimum of 100 questions, which depends on the 10a and 10b files.

## Assumptions
* No GWP-based earned premium exists, so EP in the synonym question x-042 uses gross written premium as a proxy.
* Questions avoid agent sample questions. Agent instructions were not read.

## Next
* The combined gate (100 to 498 questions, at least 12 per view, at least 25% cross-view) runs after 10a, 10b and 10c are merged.
