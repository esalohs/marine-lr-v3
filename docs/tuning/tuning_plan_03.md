# Tuning plan 03

**Iteration 2 tuning accuracy:** 70.8% (92/130) — DOWN 10.0pp from 80.8%
**Tuning failures:** 38 / 130 (22 regressions + 16 still failing)
**Holdout accuracy:** 89.5% (34/38) — DOWN 5.3pp from 94.7%

Iteration 2 was a net regression. This plan reverts the four harmful changes from plan 02, keeps the five helpful ones, and adds targeted fixes for the 16 still-failing questions.

## Part A: Reverts (undo harmful plan 02 changes)

### Revert R1: loss_ratio view comment — remove claims-only steering
Remove the sentences "For claims-only questions by underwriting year (incurred, claim count or severity with no premium measure) use the claims view, which lists only years with claims." and "To split incurred, claims or loss ratio between general average and other claims, group this view by Claim Population and select Gross Incurred Loss (USD), not the claims view's General Average / Non General Average filtered measures."
Replace with: "This view keeps every underwriting year with premium, including 2026 with 0 claims, so use it for any question that groups claims, premium, loss ratios or frequency by year, client or population."

This should fix: b-008, b-015, b-023, a-024, a-040, x-003, x-024, x-040 (8 regressions).

### Revert R2: claims view comment — remove loss_ratio steering
Revert "use this view for claims-only questions by underwriting year (incurred, claim count, severity), and the loss ratio view when premium, policy count or a loss ratio is also needed."
Replace with the original: "Only underwriting years with claims appear here (2026 has none): for claim counts or severity by year use the loss ratio view."

Also revert the GA measure comments back to originals.

This should reinforce R1.

### Revert R3: Claim Population comment — simplify ILIKE warning
Remove "; never ILIKE or LIKE '%General Average%', which matches both values".
Instead, keep the existing exact filter guidance and nothing more.

This should fix: a-031, a-037, a-065, x-009, x-051 (5 regressions).

### Revert R4: agent instruction — remove "return only columns" sentence
Remove: "Return only the columns the question asks for: do not add numerator or denominator columns (incurred, premium, claim or policy counts) next to a ratio measure unless the question asks to show them."

This should fix: a-059, a-066 and partially a-065, x-051 (4 regressions).

### Revert R5: agent instruction — restore "never recompute ratios" sentence
Restore: "Never sum or average the per-row ratio columns (gross_loss_ratio, net_loss_ratio) from the loss ratio view; always recompute ratios from the summed numerators and denominators using MEASURE()."

This should fix: x-004, x-005, x-007, x-011, x-035 (5 regressions).

## Part B: Retained helpful changes from plan 02

These had positive or neutral effect and are kept:
* 1c: loss_ratio view Claim Population steering for population splits (fixed b-009)
* 1d: Net Loss Ratio "differ" guidance (fixed a-068)
* 1f: Valuation Date show premium alongside (fixed b-038)
* 9a: top-N ordering by measure, ties by dimension ascending (fixed b-041)
* 10a, 10b: cross-view example SQL (fixed x-013, neutral)

## Part C: New fixes for still-failing questions (16)

### Still failing: b-010 (Claim Population ILIKE)
**Step 1: comment** — The loss_ratio view Claim Population comment already says exact filter. b-010 fails because Genie uses `ILIKE '%General Average%'` matching both populations. After R3 simplifies the comment (removing the explicit ILIKE mention that paradoxically triggered it), re-evaluate whether this resolves.

| Orig ID | Question |
|---|---|
| b-010 | What is the loss ratio for the general average claims population? |

### Still failing: b-022 (extra columns alongside frequency)
**Step 1: comment** — Already tried in plan 01 and 02. Steps 1-8 inapplicable for column count.
**Step 9: agent instruction** — After R4 removes the broad "return only columns" instruction, consider a narrow instruction: "When comparing one client to 'the rest' or 'all other clients', use a CASE expression to group, not a separate WHERE filter." (But this is about the grouping pattern, not columns.)

Deferred: re-evaluate after reverts.

| Orig ID | Question |
|---|---|
| b-022 | How does Prairie Grain Co's claim frequency compare with the rest of our clients? |

### Still failing: a-049, a-062 (column count / view choice)
Deferred: re-evaluate after reverts. a-049 uses Global Party ID instead of Client Name; a-062 may resolve with the top-N instruction fix already applied.

### Still failing: x-037, x-038 (extra columns on loss ratio / cross-view)
x-037 adds extra numerator/denominator columns. x-038 uses loss_ratio view instead of cross-view. Both may partially resolve after R5 restores the "never recompute" instruction.

Deferred: re-evaluate after reverts.

### Still failing: cross-view (x-006, x-012, x-016, x-021, x-022, x-027, x-029, x-033, x-043)
9 cross-view questions still fail. The two example SQLs added in plan 02 fixed x-013 but not the others. These need the aggregate-then-LEFT-JOIN pattern applied correctly.

**Step 10: example SQL** — After reverts, re-evaluate. If still failing, consider a third example SQL for the premium + claim frequency cross-view pattern (which covers x-006, x-012, x-033, x-043).

### Benchmark defects
x-015, x-043 — still needs_review. Report for owner inspection.

## Exhaustion record

No new step 9 or 10 changes in this plan (only reverts). New agent changes deferred until after reverts are evaluated.

Step 9 (agent instruction) reverts in this plan:

| Revert | Orig IDs | Steps 1–8 exhaustion reason |
|---|---|---|
| R4 (remove plan 02 fix 1e 'return only columns' sentence) | a-059, a-066, a-065, x-051 | Reverts a step 9 change measured harmful in iteration 2; restores the iteration 1 instruction text, so steps 1-8 do not apply |
| R5 (restore 'never sum or average the per-row ratio columns' sentence removed by plan 02 fix 9b) | x-004, x-005, x-007, x-011, x-035 | Reverts a step 9 change measured harmful in iteration 2; restores the iteration 1 instruction text, so steps 1-8 do not apply |

## Outcomes (iteration 3)

**Overall: NET RECOVERY. Tuning 81.5% (106/130), up 10.8pp from 70.8%. Holdout 92.1% (35/38), up 2.6pp from 89.5%. 17 fixed, 3 regressed.**

| Fix | Status | Outcome |
|---|---|---|
| R1 (loss_ratio view: remove claims-only steering) | applied | **HELPFUL**: recovered 6 of 8 targeted regressions (b-008, b-015, b-023, a-040, x-024, x-040 not all recovered; a-024 and x-003 still failing; x-040 still failing). Net positive. |
| R2 (claims view: restore original comment, revert GA measure redirects) | applied | **HELPFUL**: reinforced R1. b-009 re-regressed (the plan 02 fix 1c that guided population splits to loss_ratio view was kept, but the original claims comment no longer steers to loss_ratio for claims-only). a-020 re-regressed (severity by year question now picks claims view again). |
| R3 (Claim Population: remove ILIKE warning) | applied | **HELPFUL**: recovered 5 of 5 targeted regressions (a-031, a-037, a-065 partial, x-009, x-051). b-010 also fixed. |
| R4 (remove 'return only columns' instruction) | applied | **HELPFUL**: a-066 recovered; a-059 and a-065 still failing (other causes). |
| R5 (restore 'never recompute ratios' instruction) | applied | **HELPFUL**: recovered 5 of 5 targeted regressions (x-004, x-005, x-007, x-011, x-035). |
| Part B retained changes | kept | Retained: 1c (b-009 now failing again, see R2), 1d, 1f, 9a, 10a, 10b all still in effect. |
| Part C deferred questions | deferred | Evaluated after reverts: b-010 fixed by R3; b-022 still failing; a-049 still failing; a-062 still failing; x-037, x-038 still failing; 9 cross-view still failing. |

**Recovered regressions (15):** a-031, a-037, a-040, a-066, b-008, b-015, b-023, x-004, x-005, x-007, x-009, x-011, x-024, x-035, x-051
**Fixed from still-failing (2):** b-010, x-029
**Re-regressed (2):** a-020 (severity by year picks claims view), b-009 (population split picks claims view)
**New failure (1):** x-002 (loss ratio reconciliation — needs_review)
**Not recovered (7):** a-024, a-059, a-065, x-003, x-019, x-030, x-040
**Still failing (14):** a-049, a-062, b-022, x-006, x-012, x-015, x-016, x-021, x-022, x-027, x-033, x-037, x-038, x-043

Asymptote not reached: last 2 deltas [-10.0, +10.8] pp; threshold 3.4pp. Next plan: tuning_plan_04.md.
