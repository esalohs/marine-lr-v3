# marine_lr_v3: build guide (wtw-agentic-de)

Every step from an empty repo to a merged build, in order. Tick each box (`[x]`) as you finish it: this file is yours, and `wtw-agentic-de init` never overwrites it. Branch `development`, SDK `0.1.8`. The full reference is `docs/quickstart-data-engineer.md` in the SDK repo.

## Set up (once)

- [ ] **Step 1. Before you start.** From your platform admin: the SDK version, the SDK catalog and schema, and `READ VOLUME` on its `sdk_wheels` volume. On your side: Python 3.11 or later, Git, the Databricks CLI logged in (`databricks auth login --host <workspace url> --profile <profile>`), a Git credential in the workspace (User settings, Linked accounts; with the Databricks GitHub app, give it access to this repo), and this clone on a feature branch, never `main`.
- [ ] **Step 2. Install the SDK** in a virtual environment (keep `.venv/` out of the repo):
  ```bash
  python3 -m venv .venv && source .venv/bin/activate
  databricks fs cp dbfs:/Volumes/<sdk_catalog>/<sdk_schema>/sdk_wheels/releases/<version>/genie_ontology_modeled_knowledge_sdk-<version>-py3-none-any.whl /tmp/
  pip install /tmp/genie_ontology_modeled_knowledge_sdk-<version>-py3-none-any.whl
  ```
- [ ] **Step 3. Get the templates:** `wtw-agentic-de init --profile <profile>` writes `project.yaml` and this guide, then stops.
- [ ] **Step 4. Fill in `project.yaml`.** Replace every `<...>` value, brackets included: domain name, business request and domain context, sources, warehouse id, destination catalog, and the SDK catalog and schema. Uncomment the optional sections you need (reconciliation controls, Discover domain, readers, owners). Field reference: `docs/design/project-yaml.md` in the SDK repo.
- [ ] **Step 5. Check and push:** `wtw-agentic-de init` again. It checks `project.yaml` and the workspace (sources, warehouse, catalog, SDK wheel, control files), writes the run project, asks before it commits and pushes your branch, and creates the workspace Git folder the build runs from. Fix what it reports and rerun. Rerun it whenever you change `project.yaml`.
- [ ] **Step 6. Deploy your build instance:** `wtw-agentic-de deploy` (expect 0 errors from the setup job). Rerun it after upgrading the SDK.

## Build

- [ ] **Step 7. Start the build:** `wtw-agentic-de build -f`. `-f` follows the run until it finishes, stops for a gate, or a wave fails, and says which. `wtw-agentic-de status -f` picks the latest run up again (Ctrl-C stops following, not the run). `wtw-agentic-de waves` lists every wave and where the gates are.

The build stops three times for a review. Each gate is the same 7 steps; `status` prints them with the real paths when the run stops:

```bash
# 1. Get the review package the build pushed to your branch
git pull
# 2. Read reviews/<gate folder>/round-<n>/README.md
# 3. In questions.yaml next to it, set every `answer`, then sign_off: approve (true = go on,
#    false = another round), answered_by, answered_on (a quoted "YYYY-MM-DD")
# 4. Check the sheet; repeat 3 and 4 until it says complete
wtw-agentic-de review --gate <gate> --no-git
# 5. Commit and push: the build reads the answers from Git, not from your laptop
git add reviews && git commit -m "Gate <n> answers" && git push
# 6. Check again, now including that the answers are pushed
wtw-agentic-de review --gate <gate>
# 7. Start the next run from the gate and follow it
wtw-agentic-de continue -f
```

- [ ] **Step 8. Gate 1, design** (the run stops at wave `d4`; `--gate design`, `reviews/gate1-design/`). Confirm the scope, the joins (`erd.html` shows the measured ones) and the design decisions. Optional: to make the design's expected data quality failures a hard limit on the pipeline wave, copy the totals from the README's "Data quality budget" section into `project.yaml` as `build.pipeline_budget` and run `wtw-agentic-de init` before sub-step 5.
- [ ] **Step 9. Gate 2, data** (the run stops at wave `d8`; `--gate data`, `reviews/gate2-data/`). Check the reconciliation against your controls and the rows the pipeline dropped or warned on. A round with nothing to decide has `questions: []`: only fill in `sign_off`.
- [ ] **Step 10. Gate 3, acceptance** (the run stops at wave `a2`; `--gate acceptance`, `reviews/gate3-acceptance/`). Check the metric views, the Genie Agent, its benchmark scores and the report simulation.

## Finish

- [ ] **Step 11. Review and merge.** `docs/BUILD_SUMMARY.md` links everything the build deployed, every review round and the entity-relationship diagram. Review the branch and merge its pull request yourself: the build never pushes to `main`.

## When something goes wrong

* **A wave failed:** `wtw-agentic-de status` names it and why. Fix the cause, then `wtw-agentic-de continue --from-wave <wave> -f` (`--dry-run` shows the tasks first). If the build made commits it could not push, push them from the workspace Git folder first: the next run starts by syncing that folder with your branch.
* **Another gate round:** `sign_off.approve: false` with a `comment` runs the gate's review again with your answers.
* **A fix that is not a gate answer:** `wtw-agentic-de restart --from-wave <wave>`.

## What the wave ids mean

| Ids | Part of the build | Gate |
|---|---|---|
| `d0`-`d8` | Data engineering: inputs, discovery, profiling and join proofs, design, pipeline, reconciliation | Gate 1 is recorded in `d4`, Gate 2 in `d8` |
| `2`-`14` | Semantic layer: metric views, UC Pages, Genie Agent, benchmark, tuning, report simulation | |
| `a1`-`a2` | Acceptance package and build summary | Gate 3 is recorded in `a2` |

Build job tasks are named `w<wave id>_<step>`: `wd6_sessions` runs wave `d6`'s sessions, `w2_gate` checks wave `2`'s gate, `wd4_gate_check` stops the run when a gate is not signed off. `wtw-agentic-de waves` explains every step. Each session's summary is in `docs/sessions/` (one line per session, newest first, in `docs/sessions/INDEX.md`).
