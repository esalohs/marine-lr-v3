# Tuning plan 05 — APPLIED (iteration 5)

**Iteration 4 tuning accuracy:** 79.2% (103/130) — DOWN 2.3pp from 81.5%
**Tuning failures:** 27 / 130 (8 regressions + 19 still failing)
**Holdout accuracy:** 92.1% (35/38) — FLAT

**Iteration 5 result:** Tuning 80.0% (104/130) UP 0.8pp; Holdout 86.8% (33/38) DOWN 5.3pp. Net +1 tuning (6 fixed, 5 regressed). Holdout drop blocks asymptote (7.89pp below best, tolerance 2.0pp). See iterations/05.md.

Iteration 4 was a net regression: plan 04 fixes 1a and 1b (comment changes on claims view and loss_ratio Claim Population) caused 5 of the 8 regressions through familiar failure modes (ILIKE on Claim Population, view steering away from claims, try_divide 100x). The two new cross-view examples (10c, 10d) were effective: they fixed x-003, x-012, x-043 and x-038. Plan 05 reverts the harmful comment changes while keeping the helpful examples and instruction.

## Failure summary by category

| Category | Count | Question IDs |
|---|---|---|
| Cross-view join | 11 | x-006, x-015, x-016, x-019, x-021, x-022, x-027, x-030, x-033, a-059, x-029 (regressed) |
| View choice / measure | 6 | a-006 (regressed), a-020, a-024, a-049, a-062, a-065 |
| Format / try_divide 100x | 5 | a-031 (regressed), a-066 (regressed), b-023 (regressed), b-046 (regressed), x-051 (regressed) |
| Filter / edge | 3 | b-009, x-037, x-040 |
| ILIKE on Claim Population | 1 | x-009 (regressed) |
| Comparison pattern | 1 | b-022 |
| Benchmark defect candidate | 1 | x-015 (needs_review) |

Note: some questions appear in multiple categories; counted by primary cause.

## Planned fixes (MV-first ladder)

### Reverts of harmful plan 04 changes (target: recover 8 regressions)

**Revert R1: Remove fix 1a from claims view comment**

Remove the sentence "For average claim severity by underwriting year, use the loss ratio view (it includes years with 0 claims)." from the claims view comment. This over-steered all claims-by-year questions to the loss_ratio view, causing a-006 to regress (loss_ratio includes 2026 with 0 claims, changing the result set). The original text "for claim counts or severity by year use the loss ratio view" is sufficient and was working in iteration 3.

**Applied.** Sentence removed. a-006 recovered ✓. x-038 regressed (was fixed in iter 4, now failing again — the simpler comment may not steer the 2026 exclusion correctly).

| Orig ID | Regression cause |
|---|---|
| a-006 | Steered to loss_ratio view; claims view is the expected view for "gross incurred and claims by year" |

**Revert R2: Simplify fix 1b on Claim Population comment**

Replace the expanded Claim Population comment with a simpler version that keeps the population split guidance but removes the explicit GA/null text that triggers ILIKE and try_divide patterns. New text: "General average claims tracked as their own population; premium is on Non General Average. Group by this dimension to split incurred, claims or loss ratio between the populations; filter with = 'General Average' or = 'Non General Average' (exact values, do not use ILIKE)"

This adds the "do not use ILIKE" as a negative instruction (which worked better than mentioning ILIKE without 'do not' in iter 2, and removes the GA premium null text that correlated with try_divide 100x regressions).

**Applied.** Simplified comment written. x-009 recovered ✓, a-031 recovered ✓. x-051 still failing. a-066, b-023, b-046 still failing (did not recover from R2 alone).

| Orig ID | Regression cause |
|---|---|
| x-009 | ILIKE on Claim Population triggered by explicit GA text in the comment |
| a-031 | try_divide(100 * ...) pattern; correlated with GA/null comment expansion |
| x-051 | try_divide(100 * ...) on GA/non-GA premium share |

**Revert R3: Revert fix 1d on Global Party ID comment (partial)**

Keep the original "Global party grouping approved client name variants" without the "Use Client Name for display" addition. The addition did not fix a-049 and may contribute noise. No clear regression attributed, but remove it for cleanliness.

**Applied.** Original comment restored. a-049 still failing. No direct regression attributed.

### Format / try_divide regressions (3 questions, not directly tied to 1b)

**Step 1: comment** (no new comment changes — observe whether reverts recover these)

a-066, b-023, b-046 regressed with try_divide or extra columns. These may recover when R2 removes the GA/null text. Deferred: re-evaluate after reverts.

| Orig ID | Question |
|---|---|
| a-066 | What is the loss ratio for underwriting year 2026, which has no claims yet? |
| b-023 | How did the average claim size change between the 2021 and 2025 underwriting years? |
| b-046 | What share of our written premium is on policies that have had claims? |

### Cross-view join (11 questions still failing)

The two new examples (10c, 10d) fixed 3 cross-view questions. 11 remain. The pattern is consistent (aggregate separately, LEFT JOIN on shared key) but the specific join keys and measures vary. Adding more examples risks overfitting to specific patterns.

**Step 10: example SQL** (exhaustion records from plans 02 and 04)

Fix 10e: Add a fifth cross-view example for the premium + incurred by client pattern with a HAVING filter (covers x-003 pattern for x-016, a-059): aggregate premium (premium view) and incurred (claims view) by Client Party ID / Client Name, join, optionally HAVING.

**Applied.** Example added, SQL verified SUCCEEDED. x-016 and a-059 still failing. x-003 regressed (was passing after iter 4, now failing again — uncertain whether from R1-R3 or 10e). Net cross-view: 0 fixed, 1 regressed.

| Orig ID | Question | Expected pattern |
|---|---|---|
| x-016 | Grouping approved client name variants together, what premium and incurred loss does each global party have? | premium (premium) + incurred (claims) by Global Party ID |
| a-059 | Which five clients have the most claims per policy? | claims (claims) + policies (premium) by client |
| x-015 | Which clients paid premium but have never had a claim? | premium LEFT JOIN claims WHERE claims IS NULL (already has an example; needs_review) |

### Still failing from earlier iterations (8 questions)

a-020, a-024, a-049, a-062, a-065, b-009, b-022, x-037, x-040 — these have persisted across iterations 1-4. Plan 05 focuses on reverts to recover the 8 regressions; these are deferred to plan 06 if iteration 5 proceeds.

### Benchmark defect candidates

x-015 (needs_review in iteration 4). Report for owner inspection.

## Exhaustion records

No new step 9/10 changes in this plan beyond 10e (which extends the cross-view pattern already exhausted in plans 02 and 04).

Step 10 (example SQL) change 10e:

| Orig IDs | Steps 1-8 exhaustion reason |
|---|---|
| x-016, a-059 | Step 1 comment (cross-view join pattern) applied in iteration 1; steps 10a, 10b (iteration 2), 10c, 10d (iteration 4) added; steps 2-8 inapplicable (not synonym, format, measure, join fix, or glossary) |

## Priority

Reverts R1-R3 are the highest priority: they target 5 of the 8 regressions directly and may indirectly recover the other 3. Fix 10e is secondary. All deferred questions should be re-evaluated after the reverts.
