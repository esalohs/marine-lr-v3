# Tuning plan 01

**Baseline tuning accuracy:** 65.4% (85/130)
**Tuning failures:** 45 / 130
**Holdout accuracy:** 94.7% (36/38) — holdout questions are not cited below.

## Failure summary by category

| Category | Count | Primary ladder step |
|---|---|---|
| Join issue | 18 | join fix |
| Missing measure | 16 | comment |
| Ambiguity | 8 | agent instruction |
| Unit/format | 2 | format |
| Synonym gap | 1 | synonyms |

## Planned fixes (MV-first ladder)

### Join issue (18 questions)

**Step 7: join fix**

Fix: Cross-view join pattern mismatch; expected CTE-based join differs from Genie approach.

| Orig ID | Question |
|---|---|
| x-027 | For policies that incepted in the first half of 2021, what premium was written and how much has been... |
| x-009 | How much general average incurred loss sits against each year's premium, as a share of that premium? |
| x-005 | How large are outstanding case reserves relative to written premium for each year of account? |
| x-022 | For each voyage or storage location, what share of total written premium has been consumed by incurr... |
| x-004 | What is the paid loss ratio (paid losses over written premium) by policy year? |
| x-016 | Grouping approved client name variants together, what premium and incurred loss does each global par... |
| x-013 | Per underwriting year, list the open claims, their outstanding reserve and the premium written that ... |
| x-051 | For claims with a general average interest versus those without, how much has been incurred and what... |
| x-035 | How many general average claims arose per hundred policies in each underwriting year? |
| x-021 | For each loss year, how does incurred loss compare to the premium written in the policy year with th... |
| x-029 | Among policies flagged as having claims, what is the loss ratio, and how much premium comes from cla... |
| x-024 | What is the loss ratio for each type of risk covered? |
| x-033 | Across the whole portfolio, how many times the average policy premium is the average claim? |
| x-046 | Does the average claim severity in the loss ratio summary agree with the claims detail for each unde... |
| x-032 | Counting only closed claims, what loss ratio does each underwriting year show against its premium? |
| x-012 | What share of policies written each year ended up with at least one claim? |
| x-007 | How many claims per policy did we see each underwriting year, counting claims from the claims data a... |
| x-015 | Which clients paid premium but have never had a claim? |

### Missing measure (16 questions)

**Step 1: comment**

Fix: Add comment to Gross Loss Ratio measure: "Use MEASURE(`Gross Loss Ratio`) directly; do not recompute from incurred / premium."

| Orig ID | Question |
|---|---|
| a-065 | What is the loss ratio of the general average population, given it carries no premium? |
| a-049 | Show premium and gross loss ratio for the five global parties with the most premium. |
| b-010 | What is the loss ratio for the general average claims population? |
| b-009 | Split incurred losses between general average claims and all other claims. |
| a-059 | Which five clients have the most claims per policy? |
| a-063 | What is the loss ratio net of recoveries for the 2024 policy year? |
| b-001 | What is our overall marine cargo loss ratio across all years? |
| b-022 | How does Prairie Grain Co's claim frequency compare with the rest of our clients? |
| b-020 | What is the loss ratio if we leave out general average claims? |
| x-043 | For each underwriting year, compare reported claim frequency with the share of policies that actuall... |
| x-037 | Overall, does the net loss ratio reported agree with net incurred divided by total written premium? |
| x-036 | Excluding general average, what is each year's loss ratio, and does it match the non general average... |
| a-057 | What is the gross loss ratio for non general average business only? |

**Step 5: expression/FILTER**

Fix: Ratio computation approach differs; consider adding a pre-computed measure or comment.

| Orig ID | Question |
|---|---|
| b-008 | What is the average cost per claim for each year of account? |
| a-031 | What share of total gross incurred loss in USD comes from general average claims? |
| b-046 | What share of our written premium is on policies that have had claims? |

### Ambiguity (8 questions)

**Step 9: agent instruction**

Fix: Add agent instruction: "For top-N queries, use ORDER BY ... LIMIT N, not RANK() window functions."

| Orig ID | Question |
|---|---|
| a-062 | Who are our top five insureds by GWP? |
| b-042 | What premium does each global party group bring in? Show the top ten. |
| b-041 | Show written premium for the ten largest client party IDs. |
| b-017 | Which ten client party IDs have the most claims? |
| b-034 | Who are our five biggest clients by written premium? |
| b-038 | As at what date are the premium figures valued? |
| x-014 | Show the five biggest clients by premium together with how much they have incurred. |
| b-040 | Which ten insureds hold the most policies? |

### Unit/format (2 questions)

**Step 4: format**

Fix: Date extraction format mismatch (e.g. date_trunc vs YEAR()).

| Orig ID | Question |
|---|---|
| b-048 | Show policies and premium by inception year and the risk they cover. |
| b-023 | How did the average claim size change between the 2021 and 2025 underwriting years? |

### Synonym gap (1 questions)

**Step 2: synonyms**

Fix: Add synonym or alias to dimension/measure so Genie resolves the term correctly.

| Orig ID | Question |
|---|---|
| b-015 | Give me the number of claims for each policy year. |

## Exhaustion record

No steps 9–10 (agent instruction / example SQL) are applied in this plan without first
exhausting steps 1–8 for each question. The 8 questions classified under step 9 (agent
instruction for top-N RANK vs LIMIT) are listed because steps 1–8 do not apply: the
issue is not a missing measure, synonym, display name, format, expression, new measure,
join fix, or glossary entry — it is a query-generation pattern that only an agent
instruction can address.

| Orig ID | Steps 1–8 exhaustion reason |
|---|---|
| a-062 | RANK() vs LIMIT is a query pattern, not a schema/metadata gap; steps 1-8 inapplicable |
| b-042 | RANK() vs LIMIT is a query pattern, not a schema/metadata gap; steps 1-8 inapplicable |
| b-041 | RANK() vs LIMIT is a query pattern, not a schema/metadata gap; steps 1-8 inapplicable |
| b-017 | RANK() vs LIMIT is a query pattern, not a schema/metadata gap; steps 1-8 inapplicable |
| b-034 | RANK() vs LIMIT is a query pattern, not a schema/metadata gap; steps 1-8 inapplicable |
| b-038 | RANK() vs LIMIT is a query pattern, not a schema/metadata gap; steps 1-8 inapplicable |
| x-014 | RANK() vs LIMIT is a query pattern, not a schema/metadata gap; steps 1-8 inapplicable |
| b-040 | RANK() vs LIMIT is a query pattern, not a schema/metadata gap; steps 1-8 inapplicable |
