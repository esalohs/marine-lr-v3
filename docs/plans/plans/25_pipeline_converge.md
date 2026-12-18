# Session 25: Deploy & Run the Pipeline Until Stable

## Scope
Deploy `data-pipelines/` to development, run the pipeline, and fix it until an update completes with every designed table populated and expectation failures within the manifest budget, when it sets one. Converge session: deploy, read, fix, redeploy, up to the attempt limit.

## Context
* Runtime target `de_pipeline` (manifest): deploy with `bundle deploy --target dev`, run with `bundle run de_pipeline --target dev`. Running it is pre-approved for this session only.
* Read the update's errors and the event log `flow_progress` data quality metrics (failed and dropped records per expectation).
* Fix only inside `data-pipelines/`. Do not loosen an expectation to pass: if a rule rejects more rows than the design expected, record it for reconciliation (session 26) and Gate 2 instead of changing the rule.
* Record each attempt (what failed, what changed) in the status file.

## Tasks
1. Deploy and run. On failure, read the error, fix, redeploy, rerun.
2. When an update completes, check each designed table exists in its schema with rows (quarantine tables may be empty). If `runtime_targets.de_pipeline.stability` sets `max_failed_records` / `max_dropped_records` (from `build.pipeline_budget` in `project.yaml`), the totals must be within them; if not, end `blocked` naming the counts and that budget. With no budget set, nothing is enforced: compare each expectation's failed records with the count in `docs/design/pipeline_design.md` and note every difference for Gate 2.
3. Write `data-pipelines/RUN_NOTES.md`: final update id, rows per table, failed and dropped records per expectation next to the designed count, and attempts.

## Acceptance Criteria
- [ ] The latest update started during this run is `COMPLETED`.
- [ ] Every designed table has more than 0 rows, written during this run (quarantine excepted).
- [ ] No expectation was weakened without a note for Gate 2.
- [ ] Final attempt classified stable.

## Owned Paths
- `data-pipelines/**`

## Dependencies
- Session 24: `data-pipelines/` bundle.
