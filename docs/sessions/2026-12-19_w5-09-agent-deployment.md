# Session 09: Genie Agent Deployment & Probe

Build run 355459997171461, wave 5, session 09, mode edit (allow_deploy, allow_execute). Date: 2026-12-19.

## Result: pass

The single agent `marine_cargo_loss_ratio_agent` was rendered, validated, deployed to `dev` and probed successfully. Details are in `docs/deployment/deployment_results.md`.

## Steps

1. Branch check: Git folder 284561484880977 on `development` (head 49f19cf). OK.
2. Installed SDK wheel 0.1.8 from `/Volumes/crb_we_genie_build_waves_uat/ontology_sdk_v3/sdk_wheels/releases/0.1.8/`.
3. Render with `--params docs/registration/resolved_target.json --check`: exit 0, 3 identifiers resolve. Wrote `ontology-genie-agents/.rendered/marine_cargo_loss_ratio_agent.geniespace.json` (gitignored build output).
4. `bundle validate --strict --target dev`: OK. `bundle deploy --target dev`: 1 created.
5. `bundle summary`: space id 01f1fbcc79921411b404524104d7076b, created 2026-12-19T16:51:45Z (build run started 15:56:56Z).
6. Probe: "Which clients have the highest average claim severity?" returned a query attachment, statement SUCCEEDED.

## Problems and notes

* Running the render CLI as a subprocess failed: a subprocess `cwd` inside the Git folder raised `PermissionError: Operation not permitted`, and with `cwd=/tmp` the `--check` step failed with `default auth: runtime: 'NoneType' object has no attribute 'parent_header'` (no notebook auth context in the child process). Fixed by running the module in-process with `runpy.run_module(..., run_name="__main__")` and absolute paths. Worth documenting in the README / SDK failure catalog.
* The first sample question was taken from the deployed space's order (sorted by id), not session 08's authoring order.

## Files and assets

* Created `docs/deployment/deployment_results.md`.
* Rendered `ontology-genie-agents/.rendered/marine_cargo_loss_ratio_agent.geniespace.json` (gitignored, required by the plan's render step; outside owned_paths but it is the documented render output).
* Asset: Genie space 01f1fbcc79921411b404524104d7076b (bundle `ontology-genie-agents`, dev target).

## Checks

| check | result |
|---|---|
| render --check | pass |
| bundle validate --strict --target dev | pass |
| bundle deploy --target dev | pass |
| agent_probe | pass (1/1 SUCCEEDED) |

## Requests

None.
