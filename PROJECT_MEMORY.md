# Project Memory — marine_lr_v3

This is the living memory for the Genie Ontology run of domain `marine_cargo_loss_ratio`. Every build session reads it (it is listed in `docs/plans/waves.json` `context_files`). Keep it generic: specific IDs (runs, jobs, Genie spaces, page ids) belong in `docs/sessions/` and the `docs/*/..._results.md` files, not here.

## Purpose

This project stands up modeled knowledge for `marine_cargo_loss_ratio`. It takes Unity Catalog source tables plus supplemental business context and produces parameterized metric views, then UC Pages, curated Genie Agents and an initial tuning pass. The work is driven by the Genie Ontology Modeled Knowledge SDK run kit and executed by genie-build-waves.

## Status

* Phase: **scaffolded, no build run yet.**
* Bundle target: `dev`. Build branch: `development`. SDK: `0.1.8` (`sdk_config.json` `sdk_distribution`).
* History: see `docs/sessions/INDEX.md`.

## Layout

| Path | Contents |
|---|---|
| `sdk_config.json` | Run inputs (source tables, target catalog/schema, domain context). Owner-edited |
| `ontology-metric-views/` | Bundle 1: metric view YAML + `register_metric_views` forEach job |
| `ontology-genie-agents/` | Bundle 2: `.geniespace.json` agents via the `genie_spaces` resource |
| `docs/plans/` | Run manifest `waves.json`, `INDEX.md`, `plans/` |
| `docs/research/`, `docs/semantics/`, `docs/context/`, `docs/data_profiles/` | Discovery outputs (wave 1) |
| `docs/registration/`, `docs/pages/`, `docs/deployment/`, `docs/tuning/` | Runtime results (waves 3-13); `docs/registration/resolved_target.json` feeds agent rendering |
| `docs/evaluation/` | Independent report simulation (wave 14) |
| `docs/sessions/` | Session summaries + INDEX |

## Owner prerequisites (before the build)

* `ontology-metric-views/.databricks/bundle/dev/variable-overrides.json` and `ontology-genie-agents/.databricks/bundle/dev/variable-overrides.json` hold the workspace values (see each bundle README). They are gitignored. Sessions never print, edit or commit them.
* Read access to every source table and volume. The `inputs_report` session (wave `0`) checks this.
* Wheel mode: the SDK wheel `0.1.8` in the SDK `sdk_wheels` volume, `sdk_volume_path` in the metric-views overrides, and `READ VOLUME` for the run-as principals (wave `3` `manual_prereqs`).
* `sdk_config.json` `pages_domain_id` (an existing Discover domain), or the Pages session runs the dry run only (wave `4` `manual_prereqs`).
* SDK skills published to Unity Catalog before the build starts, recorded in `sdk_config.json` `skills`.

## Conventions

* Feature branches only; never commit to `main`. Sessions never run Git.
* No workspace-specific identifiers in committed files. Metric view YAML uses `${source_catalog}`, `${source_schema}`, `${target_catalog}`, `${target_schema}`. Agent files are tokenized.
* Tune metric views (comments, synonyms, measures) before adding Genie Agent instructions.
* Notebook paths in bundle YAML must match the extension on disk. Run `bundle validate --strict` after YAML edits.

## Decisions

| # | Topic | Decision |
|---|---|---|
| 1 | Agent split | One agent unless there are more than `max_metric_views_per_agent` views; otherwise split by subdomain |
| 2 | Domains/subdomains | Proposed in `docs/research/05_domain_subdomain_proposal.md`. Creating them is opt-in |
| 3 | Re-runs | Full regeneration (idempotent) |

## Findings

(Add findings here as the run progresses.)

## SDK skills

Genie Code user skills of the build job's run-as identity, in `/Users/<run-as>/.assistant/skills/<name>/` (installed by `wtw-agentic-de install-skills --job-id <build job>`, each folder with an `SDK_VERSION` marker). Load each by name. If one is not in your skill list, end the session `blocked` naming that command. Never read skills from an SDK checkout. (Unity Catalog copies in `crb_we_genie_build_waves_uat.ontology_sdk_v3` are for other agents; Genie Code sessions do not load them.)

* `ontology-agent-curation`
* `ontology-context-extraction`
* `ontology-deep-eda`
* `ontology-domain-research`
* `ontology-mv-synthesis`
* `ontology-tuning`

## Installing the SDK in a session

Install the SDK only from the released wheel, then restart Python:

`%pip install /Volumes/crb_we_genie_build_waves_uat/ontology_sdk_v3/sdk_wheels/releases/0.1.8/genie_ontology_modeled_knowledge_sdk-0.1.8-py3-none-any.whl`

Never `pip install` the SDK checkout or add it to `sys.path`. If the wheel cannot be read, end the session `blocked` with the error. Record the installed `__version__` in the session summary.
