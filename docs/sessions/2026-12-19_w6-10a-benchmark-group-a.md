# Session 10a (wave 6): benchmark authoring, group A

Date: 2026-12-19. Run 355459997171461, job 1048853833995850, branch development. Mode edit. SDK genie_ontology_modeled_knowledge_sdk `__version__` 0.1.8.

## Outcome

Status: pass (session scope).

* Wrote `docs/tuning/benchmark/group_a.yml`: 68 single-view questions, a-001 to a-068. Claims has 40 (a-001 to a-040) and loss_ratio has 28 (a-041 to a-068).
* Wrote `docs/tuning/benchmark/group_a_notes.md`, which lists every id with state SUCCEEDED, the coverage result and the date checked.

## Checks

* Every expected_sql ran read-only on warehouse 5515d771ccfdc65c: 68 of 68 SUCCEEDED.
* `benchmark.load_questions` parses the written file into 68 questions. The file content matches the generated text byte for byte.
* `benchmark.coverage` on group_a.yml, with only the two group A views: per view 40 and 28, at least 12 each. All 24 measures and 21 dimensions are tagged, and no tag names are unknown. Type mix: breakdown 15, filter 12, simple 9, synonym 9, time 9, edge 8, ratio 6.
* Expected file-level problems, which are left to the combined wave 6 gate: total is under 100, cross-view share is 0%, and the cross_view type is unused. Groups 10b and 10c own these.

## Assumptions

* Group A, the "first half" of 3 manifest views, means the first 2 by name: claims and loss_ratio. Premium goes to group B (10b), and I did not read the premium view YAML.
* Tokens were rendered from docs/registration/resolved_target.json (crb_we_marine_uat.dev_ethan_lee_published_v3) only to run the SQL. The file keeps the `${target_catalog}.${target_schema}` tokens.

## Notes

* The UC skill genie_build_session_runner could not be loaded, so I followed the bundle fallback SKILL.md.
* I ran no Git commands, wrote no memories and did not read agent instructions.
