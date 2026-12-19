# Genie Agent Deployment Results

Build run 355459997171461, wave 5, session 09. Bundle `ontology-genie-agents`, target `dev` (bundle name `marine_lr_v3-ontology-genie-agents`, engine direct, commit 49f19cf on branch `development`).

* Build run started: 2026-12-19T15:56:56Z (jobs runs/get start_time 1797695816196).
* Render: `geniespace render agents .rendered --params docs/registration/resolved_target.json --check` exit 0 ("target schema and 3 identifiers resolve"; catalog `crb_we_marine_uat`, schema `dev_ethan_lee_published_v3`, warehouse `5515d771ccfdc65c`).
* `bundle validate --strict --target dev`: Validation OK.
* `bundle deploy --target dev`: Created genie_spaces.marine_cargo_loss_ratio_agent (1 created, 0 changed, 0 deleted).

## Agents

| resource key | space id | deploy time (UTC) | probe question | attachment type | query state | error |
|---|---|---|---|---|---|---|
| marine_cargo_loss_ratio_agent | 01f1fbcc79921411b404524104d7076b | 2026-12-19T16:51:45.672Z | Which clients have the highest average claim severity? | query | SUCCEEDED | none |

Deploy time is the space `create_time` / `update_time` from `GET /api/2.0/genie/spaces/<id>`, after the build run started. Title: `[dev ethan_lee] Marine Cargo Loss Ratio`.

## Probe detail (check `agent_probe`)

* Probe question: the first entry of `config.sample_questions` in the deployed space (`get_space(include_serialized_space=True)`). The deployed order is sorted by sample question id, so it differs from the authoring order in the session 08 summary.
* Conversation 01f1fbcc86821c239e05ab7e17143610, message 01f1fbcc86a81be3b8eae50d5e4e348a: status COMPLETED, no error.
* Attachments: one query attachment (SQL over `mv_marine_cargo_loss_ratio_claims` using MEASURE(`Average Claim Severity (USD)`) and MEASURE(`Claim Count`), ranked by severity), with `get_message_attachment_query_result` state SUCCEEDED; plus text and suggested-question attachments.
* Result: every agent (1 of 1) answered with a SUCCEEDED query attachment.
