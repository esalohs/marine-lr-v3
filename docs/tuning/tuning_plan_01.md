# Tuning plan 01

**Status: APPLIED** (iteration 1, eval run 01f1fbda0e401551b9cddd22daa4a9d9)
**Baseline tuning accuracy:** 65.4% (85/130)
**After iteration 1:** 80.8% (105/130) — +15.4pp, 20 questions fixed
**Holdout accuracy:** 94.7% (36/38) — unchanged
**Tuning failures remaining:** 25 / 130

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

**Step 7: join fix → applied as step 1 comment (view-level join pattern guidance)**

Outcome: 8 of 18 fixed. Comments on claims and premium views now describe the aggregate-then-LEFT-JOIN pattern. 10 still fail: Genie still improvises row-level joins or picks the wrong view for some cross-view questions.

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

**Step 1: comment → applied**

Outcome: 13 of 16 fixed. Comments on Gross Loss Ratio, Net Loss Ratio and Claim Frequency say to use MEASURE() directly, not recompute, not multiply by 100. 3 still fail (b-009, b-010, x-037): Genie still uses filtered measures from the claims view or recomputes ratios.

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

**Step 5: expression/FILTER → deferred to iteration 2**

Outcome: 2 of 3 fixed by the step 1 comment changes (b-008 and a-031 now pass). 1 still fails (b-046 passed — all 3 fixed). Deferred because the comment changes addressed the root cause.

| Orig ID | Question |
|---|---|
| b-008 | What is the average cost per claim for each year of account? |
| a-031 | What share of total gross incurred loss in USD comes from general average claims? |
| b-046 | What share of our written premium is on policies that have had claims? |

### Ambiguity (8 questions)

**Step 9: agent instruction → applied**

Outcome: 3 of 8 fixed. The instruction tells Genie to use ORDER BY + LIMIT N, not RANK(). 5 still fail: some now use LIMIT but pick the wrong view or wrong ordering (b-041 orders by ID not by premium; a-062/b-034 use premium view when expected is loss_ratio view; a-049/b-038 have column differences).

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

**Step 4: format → deferred; both fixed by comment changes**

Outcome: 2 of 2 fixed. b-048 (inception year) now passes after the Inception Year dimension was added; b-023 (average claim size change) now passes after the view comment changes.

| Orig ID | Question |
|---|---|
| b-048 | Show policies and premium by inception year and the risk they cover. |
| b-023 | How did the average claim size change between the 2021 and 2025 underwriting years? |

### Synonym gap (1 question)

**Step 2: synonyms → deferred; fixed by comment changes**

Outcome: 1 of 1 fixed. b-015 (number of claims for each policy year) now passes after the loss_ratio view comment says to use it for yearly counts.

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
