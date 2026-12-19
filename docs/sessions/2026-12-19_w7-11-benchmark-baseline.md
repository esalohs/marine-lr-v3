# Session 11 — Wave 7: Benchmark Baseline

**Date:** 2026-12-19
**Run ID:** 355459997171461
**Branch:** development
**Mode:** edit (allow_execute, allow_deploy)
**SDK:** 0.1.8

## Outcome

Baseline Genie benchmark evaluation completed. 168 questions (130 tuning, 38 holdout) deployed and scored.

| Split | Correct | Total | Accuracy |
|---|---|---|---|
| Tuning | 85 | 130 | 65.4% |
| Holdout | 36 | 38 | 94.7% |
| **Overall** | **121** | **168** | **72.0%** |

Overall accuracy (72.0%) exceeds the ACCURACY_GATE (70%). Tuning accuracy (65.4%) is below gate; holdout (94.7%) is strong. The asymptote stop rule requires at least 3 fix iterations before it can trigger.

## Steps completed

1. Loaded 168 benchmark questions from `docs/tuning/benchmark/` (groups a=68, b=48, x=52). Coverage check passed with no problems.
2. Assigned deterministic splits via `b.assign_splits(qs)` → tuning 130, holdout 38. Wrote `docs/tuning/splits.json`.
3. Added all 168 questions as benchmarks to the agent file `marine_cargo_loss_ratio_agent.geniespace.json` (116,799 chars). `validate_space` returned [].
4. Rendered with `geniespace render --check` (rc 0). All 3 metric view identifiers resolved against the target schema.
5. `bundle validate --strict` and `bundle deploy --target dev` succeeded. Genie space `01f1fbcc79921411b404524104d7076b` updated (1 resource changed).
6. Ran baseline evaluation via `b.run_eval(space_id, ws)` — eval run `01f1fbd28cef109fafbfd0dadbf2a9d3`, started 2026-12-19T17:35:14Z, ~31.5 min.
7. Scored with benchmark-ID–keyed splits (original `b.score` splits used original question IDs; eval results use `benchmark_id` hashes). Re-scored correctly.
8. Appended baseline entry to `docs/tuning/accuracy_history.json`.
9. Wrote `docs/tuning/iterations/00_baseline.md` with scoring definition quote from `benchmark.py` docstring, and the 45 tuning failures table.
10. Wrote `docs/tuning/tuning_plan_01.md` classifying all 45 tuning-split failures. No holdout questions cited.

## Failure classification summary (tuning_plan_01)

| Category | Count | Primary ladder step |
|---|---|---|
| Join issue | 18 | 7 (join fix) |
| Missing measure | 16 | 1 (comment) |
| Ambiguity | 8 | 9 (agent instruction) |
| Unit/format | 2 | 4 (format) |
| Synonym gap | 1 | 2 (synonyms) |

## Files changed

- `docs/tuning/splits.json` — created
- `docs/tuning/accuracy_history.json` — created
- `docs/tuning/iterations/00_baseline.md` — created
- `docs/tuning/tuning_plan_01.md` — created
- `ontology-genie-agents/agents/marine_cargo_loss_ratio_agent.geniespace.json` — benchmarks added
- `ontology-genie-agents/.rendered/marine_cargo_loss_ratio_agent.geniespace.json` — re-rendered
- `.build-status/355459997171461/11.json` — updated

## Assets changed

- Genie space `01f1fbcc79921411b404524104d7076b` — redeployed with 168 benchmark questions

## Assumptions

1. All 168 questions (including holdout) were loaded as benchmarks so one eval run scores both splits. Plan task 2 says "add tuning-split benchmarks" but the ontology-tuning skill says to load all questions. Chose the skill's guidance.
2. Splits dict needed to be rekeyed by `benchmark_id(q.id)` for `b.score` to map eval results to splits correctly (eval results use hashed benchmark IDs, not original question IDs like `a-001`).

## Notes

- Eval used `run_eval` (Genie benchmark evaluation run API), not the `run_benchmark` fallback.
- 1 question flagged `needs_review` (x-015: "Which clients paid premium but have never had a claim?").
- 0 unit mismatches.
