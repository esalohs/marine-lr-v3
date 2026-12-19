# Tuning plan 04 — APPLIED (iteration 4)

**Iteration 3 tuning accuracy:** 81.5% (106/130) — UP 10.8pp from 70.8% (reverts recovered 15 regressions)
**Tuning failures:** 24 / 130 (3 regressions + 7 not recovered from iter 2 + 14 still failing)
**Holdout accuracy:** 92.1% (35/38) — UP 2.6pp from 89.5%

**Iteration 4 result:** Tuning 79.2% (103/130) DOWN 2.3pp; Holdout 92.1% (35/38) FLAT. Net regression: 5 fixed, 8 regressed. See iterations/04.md.

The reverts in plan 03 were effective: 15 of 22 regressions recovered, 2 previously stuck questions fixed (b-010, x-029). Three new regressions appeared (a-020, b-009 re-regressed from lost plan 02 fixes; x-002 new). The largest remaining group is cross-view joins (13 questions).

## Failure summary by category

| Category | Count | Question IDs |
|---|---|---|
| Cross-view join | 13 | x-003, x-006, x-012, x-015, x-016, x-019, x-021, x-022, x-027, x-030, x-033, x-043, a-059 |
| View choice / measure | 5 | a-020, a-024, a-049, a-062, a-065 |
| Filter / edge | 3 | b-009, x-038, x-040 |
| Comparison pattern | 1 | b-022 |
| Format / reconciliation | 1 | x-037 |
| Benchmark defect candidate | 1 | x-002 (needs_review) |

## Planned fixes (MV-first ladder)

### Re-regressions from plan 03 reverts (3 questions)

**Step 1: comment**

Fix 1a: Strengthen claims view comment to steer severity-by-year to the loss_ratio view: add "For average claim severity by underwriting year, use the loss ratio view (it includes years with 0 claims)." This was implicit in the original comment ("for claim counts or severity by year use the loss ratio view") but a-020 still fails.

| Orig ID | Question |
|---|---|
| a-020 | How has average claim severity in USD changed across underwriting years? |

Fix 1b: Strengthen loss_ratio view comment for population splits: the retained plan 02 fix 1c says "To split incurred loss by population, group by Claim Population." b-009 fails because Genie picks the claims view's filtered measures instead. Add to the loss_ratio view Claim Population dimension comment: "To split incurred, claims or loss ratio between general average and other claims, group this view by Claim Population and select the unfiltered measures (Gross Incurred Loss, Claim Count), not the claims view's filtered measures."

| Orig ID | Question |
|---|---|
| b-009 | Split incurred losses between general average claims and all other claims. |

### View choice / measure (4 questions)

**Step 1: comment**

Fix 1c: a-065 asks about GA loss ratio "given it carries no premium" — the answer is null. The loss_ratio view comment already says GA ratios are null. Strengthen the Claim Population comment: "The General Average population carries no premium, so its Gross Loss Ratio and Net Loss Ratio are null."

| Orig ID | Question |
|---|---|
| a-065 | What is the loss ratio of the general average population, given it carries no premium? |

Fix 1d: a-049 asks for "global parties with the most premium" — Genie picks Global Party ID instead of the joined Client Name. Add comment to Global Party ID dimension on loss_ratio view: "Use Client Name (joined from dim_client) for display; Global Party ID groups variants but is an internal identifier."

| Orig ID | Question |
|---|---|
| a-049 | Show premium and gross loss ratio for the five global parties with the most premium. |

Fix 1e: a-062 asks "top five insureds by GWP" — should use loss_ratio view (has GWP) or premium view. The loss_ratio view already has GWP. Likely a column count issue (extra columns). Deferred: re-evaluate after 1a-1d.

| Orig ID | Question |
|---|---|
| a-062 | Who are our top five insureds by GWP? |

Fix 1f: a-024 asks about "Canada to Finland route" — Conveyance is on the claims view. This is correct view choice, so the failure is likely column count or join issue. Deferred: re-evaluate.

| Orig ID | Question |
|---|---|
| a-024 | How many claims and how much gross incurred loss in USD relate to the Canada to Finland route? |

### Filter / edge (3 questions)

**Step 1: comment**

Fix 1g: x-038 asks for loss ratio "leaving out 2026" (WHERE Underwriting Year BETWEEN 2021 AND 2025 or != 2026). Already has the right view and measure. The failure is likely extra columns or a filter issue. Deferred: re-evaluate after MV comment fixes.

| Orig ID | Question |
|---|---|
| x-038 | Leaving out the immature 2026 year, what is the overall loss ratio for 2021 to 2025? |

Fix 1h: x-040 asks for clients with at least $1M premium and worst loss ratio. Needs HAVING on premium. The loss_ratio view has both. Deferred: re-evaluate.

| Orig ID | Question |
|---|---|
| x-040 | Among clients with at least one million dollars of premium, who has the worst loss ratio? |

### Format / reconciliation (1 question)

**Step 1: comment**

Fix 1i: x-037 asks whether net loss ratio "agrees with" net incurred / premium. The expected answer uses MEASURE(`Net Loss Ratio`) only. The comment already says they are equal. Deferred: re-evaluate.

| Orig ID | Question |
|---|---|
| x-037 | Overall, does the net loss ratio reported agree with net incurred divided by total written premium? |

### Comparison pattern (1 question)

**Step 9: agent instruction** (exhaustion record below)

Fix 9a: b-022 asks to compare one client's frequency with "the rest". This needs a CASE expression to group clients into "Prairie Grain Co" vs "Other". Add instruction: "When comparing one named client (or group) to 'the rest', 'all others' or 'everyone else', use a CASE expression on Client Name to create two groups, then compute the measure for each group. Do not use separate filtered queries."

| Orig ID | Question |
|---|---|
| b-022 | How does Prairie Grain Co's claim frequency compare with the rest of our clients? |

### Cross-view join (13 questions)

The two example SQLs from plan 02 (premium + paid/outstanding by year; open claims vs policies by client) fixed x-013 and x-029. 13 cross-view questions remain. The pattern is consistent: aggregate each view separately, then LEFT JOIN on the shared key.

**Step 10: example SQL** (exhaustion record below)

Fix 10c: Add a third cross-view example for the premium + claim frequency / share pattern (covers x-006, x-012, x-033, x-043): aggregate policy count and claim count per year, compute frequency and share in the outer query.

Fix 10d: Add a fourth cross-view example for the premium + incurred by currency pattern (covers x-030): aggregate each in its native currency, join on currency code.

| Orig ID | Question | Expected pattern |
|---|---|---|
| x-006 | By underwriting year, how does the average cost of a claim compare with the average premium per policy? | premium per policy (premium view) vs severity (claims view) by year |
| x-012 | What share of policies written each year ended up with at least one claim? | policies (premium) vs policies-with-claims (claims) by year |
| x-016 | Grouping approved client name variants together, what premium and incurred loss does each global party have? | premium (premium) + incurred (claims) by Global Party ID |
| x-019 | Do the claim counts in the loss ratio summary match the claims detail by underwriting year? | loss_ratio claim count vs claims claim count by year |
| x-021 | For each loss year, how does incurred loss compare to the premium written in the policy year with the same number? | premium by UW year (premium) vs incurred by accident year (claims), join year=year |
| x-022 | For each voyage or storage location, what share of total written premium has been consumed by incurred losses? | needs premium (no conveyance dimension) — may not be solvable cross-view |
| x-027 | For policies that incepted in the first half of 2021, what premium was written and how much has been incurred on them? | premium (premium, inception filter) + incurred (claims) by policy |
| x-030 | By currency, compare premium written in that currency with incurred loss in that same currency | premium (premium currency) + incurred (claim currency), native amounts |
| x-033 | Across the whole portfolio, how many times the average policy premium is the average claim? | avg premium per policy / avg severity |
| x-043 | For each underwriting year, compare reported claim frequency with the share of policies that actually had a claim. | frequency (loss_ratio) vs share (premium + claims cross-view) |
| x-003 | Which insured clients have run up incurred losses above half of the premium they paid? | premium (premium) + incurred (claims) by client, HAVING |
| x-015 | Which clients paid premium but have never had a claim? | premium (premium) LEFT JOIN claims, WHERE claims IS NULL |
| a-059 | Which five clients have the most claims per policy? | claims (claims) + policies (premium) by client |

Deferred: x-022 may be unsolvable cross-view (conveyance is on claims, not premium). Report as a potential benchmark defect if the expected SQL requires a join key that doesn't exist on the premium view.

### Benchmark defect candidates

x-002, x-015, x-043 — needs_review. Report for owner inspection.

## Exhaustion record

Step 9 (agent instruction) change in this plan:

```json
{"question_id": "b-022", "category": "Comparison pattern",
 "tried": [{"step": 1, "iteration": 1, "result": "comment on Claim Frequency says 'do not recompute'; no MV change can teach the CASE grouping pattern"},
           {"step": 2, "iteration": 1, "result": "not applicable: not a synonym gap"},
           {"step": 3, "iteration": 1, "result": "not applicable: display_name is correct"},
           {"step": 4, "iteration": 1, "result": "not applicable: not a format issue"},
           {"step": 5, "iteration": 1, "result": "not applicable: no missing FILTER"},
           {"step": 6, "iteration": 1, "result": "not applicable: no missing measure"},
           {"step": 7, "iteration": 1, "result": "not applicable: not a join issue"},
           {"step": 8, "iteration": 1, "result": "not applicable: not a glossary term gap"}]}
```

Step 10 (example SQL) changes in this plan:

| Orig IDs | Steps 1–8 exhaustion reason |
|---|---|
| x-006, x-012, x-033, x-043 | Step 1 comment (cross-view join pattern) applied in iteration 1; step 10 examples (10a, 10b) added in iteration 2 and retained; still failing; steps 2-8 inapplicable (not synonym, format, measure, join fix, or glossary) |
| x-030 | Same as above: cross-view by currency needs an example; steps 1-8 tried or inapplicable |

## Priority

Fixes 1a-1b (re-regressions) and 10c-10d (cross-view examples) are the highest priority. Fix 9a (comparison pattern) addresses a persistent failure. Comment fixes 1c-1d target specific view choice issues. Remaining deferred questions should be re-evaluated after these changes.

## Outcomes

| Fix | Status | Outcome |
|---|---|---|
| 1a (claims view severity steering) | applied | HARMFUL: a-006 regressed (claims-by-year steered to loss_ratio view, picks up 2026 with 0 claims) |
| 1b (Claim Population GA/null/split) | applied | MIXED: b-009 not recovered; x-009 regressed (ILIKE on Claim Population triggered by explicit GA text); a-031, x-051 regressed (try_divide 100x pattern) |
| 1c (Claim Population GA premium null) | applied | Merged into 1b; a-065 not fixed |
| 1d (Global Party ID display comment) | applied | NEUTRAL: a-049 not fixed (still picks Global Party ID) |
| 9a (CASE comparison instruction) | applied | NEUTRAL: b-022 not fixed (still fails), no regressions from this instruction |
| 10c (cross-view frequency/share example) | applied | HELPFUL: x-012, x-043 fixed |
| 10d (cross-view by currency example) | applied | HELPFUL: x-030 not fixed but x-003 fixed |
| Deferred (1e, 1f, 1g, 1h, 1i) | not applied | Deferred to re-evaluate |

**Fixed (5 tuning):** x-002, x-003, x-012, x-038, x-043
**Regressed (8 tuning):** a-006, a-031, a-066, b-023, b-046, x-009, x-029, x-051
**Reverts needed in plan 05:** 1a (claims severity steering), 1b partial (GA/null text that triggers ILIKE and try_divide)
