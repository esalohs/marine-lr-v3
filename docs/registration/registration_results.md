# Metric View Registration Results

Build run 355459997171461 (started 2026-12-19T15:56:56Z), wave 3, session 06.

## register_metric_views run

| Field | Value |
|---|---|
| Bundle | `ontology-metric-views` (`marine_lr_v3-ontology-metric-views`), target `dev`, git commit d99442d |
| Job | `[dev ethan_lee] register_metric_views` (job id 80686041812712) |
| Run id | 613283910778592 |
| Result state | TERMINATED / SUCCESS |
| Start time | 2026-12-19T16:21:51Z (after the build run started) |
| End time | 2026-12-19T16:24:01Z |
| Target | `${target_catalog}.${target_schema}` (resolved values in `resolved_target.json`) |

## Tasks

| Task | Result | Exit summary |
|---|---|---|
| ensure_schema | SUCCESS | schema already existed (created: false); USE_SCHEMA + SELECT granted to the deploying developer; no grant warnings |
| generate_manifest | SUCCESS | 3 metric views, 0 warnings |
| register_each_mv (for_each, 3 iterations) | SUCCESS | 3/3 registered |
| smoke_test | SUCCESS | 3 views, 3 passed, 0 failed |
| cardinality_test | SUCCESS | 3 views checked, 0 failed (no join inflation) |

## Per-view registration (every manifest.json entry)

| manifest.json entry | Fully qualified name | Registered | Columns | Iteration run id |
|---|---|---|---|---|
| mv_marine_cargo_loss_ratio_claims | `${target_catalog}.${target_schema}.mv_marine_cargo_loss_ratio_claims` | yes | 30 | 1084414745092576 |
| mv_marine_cargo_loss_ratio_loss_ratio | `${target_catalog}.${target_schema}.mv_marine_cargo_loss_ratio_loss_ratio` | yes | 15 | 924911160763161 |
| mv_marine_cargo_loss_ratio_premium | `${target_catalog}.${target_schema}.mv_marine_cargo_loss_ratio_premium` | yes | 16 | 780861708545796 |

Cross-check: `information_schema.tables` for the target schema lists all three as `METRIC_VIEW`.

Failing views: none (smoke_test and cardinality_test both report an empty `failed` list).

## SDK imported by the job

Installed SDK wheel 0.1.8 (not vendored): the job environment `sdk` installs `<sdk_volume_path>/releases/0.1.8/genie_ontology_modeled_knowledge_sdk-0.1.8-py3-none-any.whl` (file present in the volume), and the bundle has no `src/genie_ontology_modeled_knowledge_sdk_vendored/` folder, so the notebooks' `load_sdk()` imports the installed package.
