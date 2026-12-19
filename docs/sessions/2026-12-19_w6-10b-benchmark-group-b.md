# Session 10b (wave 6): Benchmark Questions, View Group B

Build run 355459997171461, branch `development` (Git folder checked read-only: on `development`, head 5821016). Mode: edit, allow_execute. Skill: `ontology-tuning` (user skill, loaded by name).

## What was done

* Read `ontology-metric-views/metric_views/manifest.json`. It lists 3 views. Group B = second half by name = `manifest[n//2:]`, which is:
  * `mv_marine_cargo_loss_ratio_loss_ratio`
  * `mv_marine_cargo_loss_ratio_premium`
* Wrote `docs/tuning/benchmark/group_b.yml` with 48 single-view questions (b-001 to b-048), 24 per view. The SQL is tokenized `MEASURE()` over `${target_catalog}.${target_schema}`. Tags follow the `benchmark.Question` schema (`type:`, `view:`, `measure:`, `dimension:`, plus free labels).
* Ran every `expected_sql` read-only through the Statement Execution API on warehouse 5515d771ccfdc65c, rendered with `docs/registration/resolved_target.json`. The SQL was read back from the written file: 48 of 48 SUCCEEDED. The statement ids are listed in `docs/tuning/benchmark/group_b_notes.md`.
* Coverage with the installed SDK wheel 0.1.8 on this file against the two views:
  * 24 questions per view.
  * All 13 measures and all 18 dimensions are tagged.
  * Types used: simple, breakdown, time, filter, ratio, synonym, edge.
  * The only problems are the combined-set ones (fewer than 100 total, 0% cross-view, cross_view type unused). Sessions 10a and 10c cover those for the wave gate.

## Checks

| Check | Result |
|---|---|
| `benchmark.load_questions(group_b.yml)` parses 48 questions; the file content is identical to the authored set | pass |
| expected_sql read-only runs: 48/48 SUCCEEDED | pass |
| Per-file coverage: at least 12 per view, every measure and dimension tagged | pass |
| Notes file lists every id with a state matching the run | pass |

## Decisions and assumptions

* With an odd view count, "second half" was taken as `manifest[n//2:]` (2 views), so that no view goes uncovered if 10a takes only the first one. If 10a also covers loss_ratio, the extra questions are harmless.
* Agent files were not read (plan 10). The wording avoids measure display names in the `synonym` questions.

## For later sessions

* Wave 6 gate: the combined set needs at least 100 questions and at least 25% cross-view. Group B contributes 48. The rest depends on 10a (claims view) and 10c.
* No requests to other sessions.

## Files

* `docs/tuning/benchmark/group_b.yml`
* `docs/tuning/benchmark/group_b_notes.md`
