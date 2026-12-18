# Session 01 (wave d0): Inputs check

Build run 891704270186887, branch `development` (confirmed from `.git/HEAD`), mode edit + allow_execute. Read-only SQL and SDK calls; no Git, no DDL.

## What was done

* Installed SDK wheel `releases/0.1.8` on serverless; `__version__` = 0.1.8. (The `%pip` magic failed under the serverless constraint files; a plain `pip install` of the same wheel succeeded.)
* `validate_config(sdk_config.json)`: 0 errors, 0 warnings. Temporary DE config with `crb_we_di_uat.raw` and `crb_we_di_uat.published` as `source_schemas`: 0 errors (not saved).
* `check_access`: no problems. `expand_tables`: 12 tables (8 in `published`, 4 in `raw`); `SELECT ... LIMIT 0` succeeded on all 12.
* Control `client_incurred_claims`: volume folder readable, 1 CSV with header `client_id,underwriting_year,currency_code,incurred,paid,outstanding,as_of_date` (matches declared keys and measures).
* Destination catalog `crb_we_marine_uat` exists and is owned by the run-as user. `dev_ethan_lee_transform_v3`, `dev_ethan_lee_published_v3` and `published_v3` do not exist yet; all can be created (catalog ownership). There are no existing tables, so no name collisions.
* No supplemental inputs configured.
* All six SDK skills are in the session skill list.

## Decisions and findings

* Warning for the owner: `sdk_config.json` `target_schema` = `published_v3`, but `de_sources.json` `destination.semantic_schema` = `dev_ethan_lee_published_v3`. Metric views may land in a different schema from the published tables unless the dev bundle maps them. This does not block the session; it is recorded in the report.

## Files

* `docs/inputs_report.md` (created)

## Checks

* validate_config 0 errors: pass
* SDK skills present: pass
* inputs_report lists every expanded table, grouped by system (12 of 12): pass
* Control readable, destination schemas exist or creatable: pass
* Access problems none: pass

## Requests

None.

## Re-validation: build run 9015116680431 (already completed)

The d0 gate of run 891704270186887 failed only because the integrator could not push commit 06902f2 (HTTP 403, GitHub app access); the session itself passed. This run re-validated without changing `docs/inputs_report.md`:

* Git folder on `development` at 06902f2 (repos API, read-only).
* SDK wheel 0.1.8 reinstalled (plain `pip install`; `%pip` again failed under serverless constraints); `__version__` 0.1.8.
* `validate_config`: 0 errors for `sdk_config.json` and for the temporary DE config.
* `expand_tables`: the same 12 tables; `check_access`: no problems; `SELECT ... LIMIT 0` ok on all 12, column counts identical to the report.
* Control CSV `client_incurred_claims_2026-12-10.csv` (10,372 bytes) readable, header unchanged.
* Catalog `crb_we_marine_uat` owned by the run-as user; `dev_ethan_lee_transform_v3`, `dev_ethan_lee_published_v3`, `published_v3` still absent and creatable.
* The six SDK skills are in the session skill list.
* The `target_schema` vs `semantic_schema` warning still stands (owner to confirm).

Result: report still accurate; no files changed.
