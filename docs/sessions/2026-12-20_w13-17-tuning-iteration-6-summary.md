# Session 17 — Wave 13: Tuning Iteration 6 (Conditional) and Tuning Summary

**Date:** 2026-12-20
**Run ID:** 355459997171461
**Branch:** development (Git folder 284561484880977, head bc62c01)
**Mode:** edit (allow_execute, allow_deploy)
**SDK:** 0.1.8

## Outcome

Status **fail**: the scope work is done (iteration 6 applied and evaluated, tuning_summary.md written), but the wave's `asymptote` check cannot pass. `benchmark.asymptote` returns reached=false and exhausted=true after 6 plans, and docs/tuning/owner_acceptance.md does not exist. Per plan 12, session 17 never writes that file. The owner decides: append iterations, or accept the curve with `wtw-agentic-de accept-tuning --reason "..."`.

| Split | After iteration 5 | After iteration 6 | Delta |
|---|---|---|---|
| Tuning | 80.0% (104/130) | 79.2% (103/130) | -0.8pp |
| Holdout | 86.8% (33/38) | 86.8% (33/38) | 0 |
| Overall | 81.5% (137/168) | 81.0% (136/168) | -0.6pp |

Asymptote before iteration 6: reached=false (holdout 7.89pp below best), so the iteration was run. Asymptote after it: reached=false, exhausted=true, last_deltas_pp [0.7692, -0.7692], threshold_pp 3.56, holdout_gap_pp 7.8947.

## Changes (tuning_plan_06.md)

* Step 10 revert: removed example SQL 10e (premium + incurred by client with HAVING) from ontology-genie-agents/agents/marine_cargo_loss_ratio_agent.geniespace.json. The space now has 6 example SQLs.
* No metric view YAML, glossary or Page changes, so no register_metric_views run was needed.

## Root cause analysis

* Removing 10e did not recover the holdout, so the iteration 5 holdout drop is not explained by 10e alone.
* Fixed: b-008, b-023, b-046, x-003. Regressed: a-020, a-031, x-009, x-019, x-029. The five regressions are exactly the questions iteration 5 recovered, with no YAML change in between. That points to run-to-run variance in Genie answers (about 5 questions per run), the same size as every delta since iteration 3.
* The tuning curve is flat; the holdout gap (3 questions below best at n=38) is what blocks the stop rule.

## Deploys and runs

* render --check (in-process `geniespace.main`, because the subprocess CLI failed on notebook auth): target schema and 3 identifiers resolve, rc 0; validate_space [].
* ontology-genie-agents: bundle validate --strict dev OK; bundle deploy dev OK (1 changed: Genie space 01f1fbcc79921411b404524104d7076b; deployed space confirmed to have 6 examples and 168 benchmarks).
* Evaluation: benchmark.run_eval, eval run 01f1fc05d5a0194aa7260132eb931151, started 2026-12-19T23:42:21+00:00, about 33 min. 0 unit mismatches, 1 needs_review (x-015).

## Files changed

* ontology-genie-agents/agents/marine_cargo_loss_ratio_agent.geniespace.json (10e removed)
* ontology-genie-agents/.rendered/marine_cargo_loss_ratio_agent.geniespace.json (re-rendered for the deploy; outside owned_paths, same as session 16)
* docs/tuning/accuracy_history.json (iteration 6 entry)
* docs/tuning/iterations/06.md (new)
* docs/tuning/tuning_plan_06.md (marked applied with outcomes)
* docs/tuning/tuning_summary.md (new)

No tuning_plan_07.md: iteration 6 is the last planned iteration (MAX_FIX_ITERATIONS 6).

## Checks

* iteration_06: pass (full iteration recorded with a new history entry from an evaluation after the build run started)
* asymptote: fail (reached=false, exhausted=true; no owner_acceptance.md)
* tuning_summary: pass
* mv_first: pass (the only change is a revert of a step 10 example; every earlier agent change has exhaustion records in plans 01, 02 and 04)
* mv_yaml validate: 3 files, 0 errors
* bundle validate --strict: ontology-metric-views OK, ontology-genie-agents OK

## For the owner

* Decide whether to accept the curve (`wtw-agentic-de accept-tuning --reason "..."`) or append iterations. Then rerun wave 13's gate.
* Benchmark defect candidates: x-015, x-036.
* Next-build idea: the 11 cross-view failures suggest a pre-joined metric view at client x underwriting year grain, rather than more example SQL.
