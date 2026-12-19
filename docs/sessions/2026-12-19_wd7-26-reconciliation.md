# Session wd7-26: reconciliation and Gate 2 review package

* Session 26, wave d7, run 998160774028158, mode edit + allow_execute, branch development (repos API: Git folder on `development`, head 1dabedc5; read-only, no Git commands).
* Plan: docs/plans/plans/26_reconciliation.md. Inputs: session 25 summary, data-pipelines/RUN_NOTES.md, docs/design/pipeline_design.md, docs/reconciliation/controls/client_incurred_claims.md, reviews/decisions.yaml.
* Skill: the UC skill genie_build_session_runner could not be loaded; the workspace fallback SKILL.md was followed.
* Compute: serverless. Read-only SQL. SDK 0.1.8 wheel (releases/0.1.8 in crb_we_genie_build_waves_uat.ontology_sdk_v3.sdk_wheels) installed in the scratch session only, to validate questions.yaml.

## Problems and root causes

* None. The only control reconciles exactly, so there are no mismatch groups.

## Results

* client_incurred_claims (authoritative): 220 control keys, 220 published keys, 220 matched within tolerance, 0 mismatched (incurred, paid, outstanding), 0 missing on either side. Totals equal: incurred 24,668,994.00, paid 24,598,994.00, outstanding 70,000.00; largest key difference 0.00. Second method (EXCEPT both ways) 0 rows. Per-currency totals equal. All 447 published rows valued as of 2026-12-10 (control as_of). 0 null keys.
* Expectation rejections: all 5 quarantine tables 0 rows; RUN_NOTES reports 0 failed / 0 dropped on all 32 expectations, equal to design. No rejection finding.
* Observation: loss_ratio_by_year_client has 1 row for 2026 (2 policies, 1,000,000 USD premium, no claims, unattributed client) with gross_loss_ratio 0 where the design showed none. Raised as a finding (recommended accept) for Gate 2 and for metric view synthesis (session 05).

## Decisions

* Round 1 of reviews/gate2-data (no earlier round).
* questions.yaml has 2 findings: client_incurred_claims_reconciled (accept) and uw_2026_zero_loss_ratio (accept). With 0 mismatches there is no per-mismatch finding; the gate line "one finding per mismatch" is satisfied with 0.

## Files

* docs/reconciliation/results.md
* docs/reconciliation/mismatches/client_incurred_claims.md
* reviews/gate2-data/round-1/README.md
* reviews/gate2-data/round-1/questions.yaml

## Checks

* branch is development: pass
* every control has matched / mismatched / missing counts and SQL: pass (1 of 1)
* every mismatch group on an authoritative control has a cause and a finding: pass (0 groups)
* questions.yaml validates against review_questions.schema.json (Draft 2020-12, format checker): pass, 0 errors
* every answer and sign_off field null: pass
* every evidence anchor exists in README.md: pass (2 of 2)

## Requests

* None.
