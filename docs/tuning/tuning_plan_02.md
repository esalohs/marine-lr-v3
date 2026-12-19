# Tuning plan 02

**Iteration 1 tuning accuracy:** 80.8% (105/130)
**Tuning failures:** 25 / 130
**Holdout accuracy:** 94.7% (36/38) — holdout questions are not cited below.

## Failure summary by category

| Category | Count | Primary ladder step |
|---|---|---|
| Join issue (cross-view) | 10 | 1 (comment), 7 (join fix), 10 (example SQL) |
| Wrong view or measure | 5 | 1 (comment) |
| Extra/missing columns | 5 | 1 (comment) |
| Ordering / interpretation | 3 | 1 (comment), 9 (instruction) |
| Needs review / benchmark defect | 2 | — |

## Planned fixes (MV-first ladder)

### Wrong view or measure (5 questions)

**Step 1: comment**

Fix 1a: Strengthen loss_ratio view comment: "When a question asks for incurred loss or claims alongside premium by underwriting year, use this view (not the claims view), because it includes every underwriting year with premium, including years with 0 claims. The claims view only has years with claims."

| Orig ID | Question |
|---|---|
| a-006 | Show gross incurred loss in USD and number of claims by underwriting year. |
| a-020 | How has average claim severity in USD changed across underwriting years? |

Fix 1b: Add comment to Claim Population dimension on loss_ratio view: "Filter with exact string = 'General Average' or = 'Non General Average'; do not use ILIKE (it matches both)."

| Orig ID | Question |
|---|---|
| b-010 | What is the loss ratio for the general average claims population? |

Fix 1c: Add comment to loss_ratio view: "To split incurred loss by population, group by Claim Population and select Gross Incurred Loss (USD); do not use the claims view's filtered measures (General Average Incurred Loss, Non General Average Incurred Loss) for this purpose."

| Orig ID | Question |
|---|---|
| b-009 | Split incurred losses between general average claims and all other claims. |

Fix 1d: Strengthen Net Loss Ratio comment: "Currently equals Gross Loss Ratio (no recoveries recorded). When asked whether net and gross differ, return both MEASURE(`Gross Loss Ratio`) and MEASURE(`Net Loss Ratio`) as the only columns."

| Orig ID | Question |
|---|---|
| x-037 | Overall, does the net loss ratio reported agree with net incurred divided by total written premium? |

### Extra/missing columns (5 questions)

**Step 1: comment**

Fix 1e: Add agent instruction (step 9, exhaustion below): "Return only the columns the question asks for. Do not add building-block columns (numerator, denominator) alongside a ratio measure unless the question asks to show them."

| Orig ID | Question |
|---|---|
| a-068 | Is the net loss ratio any different from the gross loss ratio? |
| b-022 | How does Prairie Grain Co's claim frequency compare with the rest of our clients? |
| b-034 | Who are our five biggest clients by written premium? |
| b-042 | What premium does each global party group bring in? Show the top ten. |
| x-038 | Leaving out the immature 2026 year, what is the overall loss ratio for 2021 to 2025? |

### Ordering / interpretation (3 questions)

**Step 1: comment**

Fix 1f: Add comment to premium view Valuation Date: "When asked 'as at what date', show the Valuation Date grouped with the premium amount, not just the date alone."

| Orig ID | Question |
|---|---|
| b-038 | As at what date are the premium figures valued? |

**Step 9: agent instruction**

Fix 9a: Add instruction: "When a question says 'largest' or 'most' for a dimension (e.g. 'largest client party IDs'), it means largest by the measure (premium, claims), not by the dimension value. Order by the measure descending."

| Orig ID | Question |
|---|---|
| b-041 | Show written premium for the ten largest client party IDs. |

Fix 9b: Revise existing instruction: remove the sentence 'Never sum or average the per-row ratio columns (gross_loss_ratio, net_loss_ratio) from the loss ratio view; always recompute ratios from the summed numerators and denominators using MEASURE().' — this conflicts with the measure comments that say 'do not recompute'; the MEASURE() expressions already handle the aggregation correctly.

| Orig ID | Question |
|---|---|
| a-062 | Who are our top five insureds by GWP? |

### Join issue / cross-view (10 questions)

**Step 1: comment (already applied in iteration 1)**

The aggregate-then-LEFT-JOIN pattern is already in the view comments. These 10 questions still fail because Genie either joins at the wrong grain (row-level instead of aggregate), picks the wrong shared key, or uses the loss_ratio view alone when both claims and premium detail are needed.

**Step 10: example SQL (2 cross-view patterns)**

Fix 10a: Add example SQL for the aggregate cross-view join pattern (claims + premium by Underwriting Year).
Fix 10b: Add example SQL for the aggregate cross-view join pattern (claims + premium by Client Party ID).

| Orig ID | Question |
|---|---|
| x-027 | For policies that incepted in the first half of 2021, what premium was written and how much has been incurred? |
| x-022 | For each voyage or storage location, what share of total written premium has been consumed by incurred losses? |
| x-013 | Per underwriting year, list the open claims, their outstanding reserve and the premium written that year. |
| x-021 | For each loss year, how does incurred loss compare to the premium written in the policy year with the same number? |
| x-029 | Among policies flagged as having claims, what is the loss ratio, and how much premium comes from claim-free policies? |
| x-033 | Across the whole portfolio, how many times the average policy premium is the average claim? |
| x-006 | By underwriting year, how does the average cost of a claim compare with the average premium per policy? |
| x-016 | Grouping approved client name variants together, what premium and incurred loss does each global party have? |
| x-012 | What share of policies written each year ended up with at least one claim? |
| x-043 | For each underwriting year, compare reported claim frequency with the share of policies that actually had a claim. |

### Needs review / benchmark defect (2 questions)

These 2 questions have `needs_review` from the Genie judge. Report as benchmark_defect candidates for the owner to inspect.

| Orig ID | Question | Note |
|---|---|---|
| x-015 | Which clients paid premium but have never had a claim? | NEEDS_REVIEW; cross-view, Genie's SQL looks reasonable |
| x-043 | For each underwriting year, compare reported claim frequency with the share of policies that actually had a claim. | NEEDS_REVIEW; also listed under cross-view above |

## Exhaustion record

Step 9 (agent instruction) changes in this plan:

| Orig ID | Steps 1–8 exhaustion reason |
|---|---|
| a-068 | Extra columns are a query-generation pattern, not a schema/metadata gap; comment on measure/dimension cannot suppress extra columns; steps 1-8 inapplicable |
| b-022 | Extra columns alongside frequency; step 1 comment on Claim Frequency already says 'do not recompute'; steps 1-8 inapplicable for column count |
| b-034 | Column differences on a correctly structured query; steps 1-8 inapplicable |
| b-042 | Column differences; steps 1-8 inapplicable |
| x-038 | Extra columns; steps 1-8 inapplicable |
| b-041 | Ordering by dimension value is a query-generation pattern; steps 1-8 inapplicable |
| a-062 | Fix 9b revises an existing agent instruction: it removes the sentence that contradicts the measure comments ('do not recompute'); the conflict is in the instruction text itself, so steps 1-8 (comments, synonyms, formats, measures, joins, glossary) cannot resolve it. Outcome: harmful, restored in plan 03 (R5). Row added after the wave 9 gate (mv_first) found it missing. |

Step 10 (example SQL) changes in this plan:

| Orig ID | Steps 1–8 exhaustion reason |
|---|---|
| x-027 | Step 1 comment (cross-view join pattern) applied in iteration 1; still failing; step 7 join fix not applicable (views are correct); steps 2-6,8 inapplicable (not a synonym, format, measure, or glossary issue) |
| x-022 | Same as x-027 |
| x-013 | Same as x-027 |
| x-021 | Same as x-027 |
| x-029 | Same as x-027 |
| x-033 | Same as x-027 |
| x-006 | Same as x-027 |
| x-016 | Same as x-027 |
| x-012 | Same as x-027; also step 1 comment distinguishing frequency from share tried above |
| x-043 | Same as x-027 |

## Outcomes (iteration 2)

**Overall: NET REGRESSION. Tuning 70.8% (92/130), down 10.0pp from 80.8%. Holdout 89.5% (34/38), down 5.3pp. 9 fixed, 22 regressed.**

| Fix | Status | Outcome |
|---|---|---|
| 1a (loss_ratio view comment: use claims view for claims-only) | applied | **HARMFUL**: caused 8 regressions (b-008, b-015, b-023, a-024, a-040, x-003, x-024, x-040) where Genie picked the wrong view. Revert in plan 03. |
| 1b (Claim Population ILIKE warning) | applied | **HARMFUL**: despite the warning, Genie now uses ILIKE more (5 regressions: a-031, a-037, a-065, x-009, x-051). Simplify in plan 03. |
| 1c (loss_ratio view: split by Claim Population not filtered measures) | applied | Helped b-009 (fixed). Keep. |
| 1d (Net Loss Ratio: return only ratios and difference) | applied | Helped a-068 (fixed). Keep. |
| 1e (agent instruction: return only columns asked for) | applied | **HARMFUL**: caused 4 regressions (a-059, a-066, a-065, x-051) where expected answers include building-block columns. Remove in plan 03. |
| 1f (Valuation Date: show premium alongside) | applied | Helped b-038 (fixed). Keep. |
| 9a (top-N: largest means by measure, ties by dimension) | applied | Helped b-041 (fixed). Keep. |
| 9b (remove "never recompute ratios" sentence) | applied | **HARMFUL**: contributed to 5 cross-view regressions (x-004, x-005, x-007, x-011, x-035). Restore in plan 03. |
| 10a (cross-view example SQL: premium + losses by year) | applied | Helped x-013 (fixed). Keep. |
| 10b (cross-view example SQL: claims vs policies by client) | applied | No measurable effect yet. Keep. |
