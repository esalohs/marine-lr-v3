# Tuning iteration 0: baseline

> Scoring definition
> ------------------
>
> Each fallback question (``run_benchmark``) is asked once, in its own Genie
> conversation (``ws.genie.start_conversation_and_wait``), at most
> ``max_workers`` at a time; HTTP 429 and 5xx responses are retried with
> exponential backoff (``_with_backoff``). Per result:
>
> * **sql_generated**: the answer has a query attachment with non-empty SQL.
> * **sql_succeeded**: SQL was generated and its query result
>   (``ws.genie.get_message_attachment_query_result``) has statement state
>   ``SUCCEEDED``.
> * **matches_expected**: ``None`` when the question has no expectation, or has
>   only ``expected_sql`` and no ``warehouse_id`` was given (not evaluated).
>   Otherwise ``False`` unless the SQL succeeded and:
>
>   * ``expected_answer`` is a scalar: some cell of the first result row equals
>     it;
>   * ``expected_answer`` is a list: the result rows equal the expected rows as a
>     multiset (row order ignored; a scalar list item is a one-column row);
>   * ``expected_sql`` (evaluated on ``warehouse_id``): the result rows equal the
>     expected query's rows as a multiset.
>
>   When both are given, ``expected_answer`` is used. Values are compared after
>   normalization: numbers with relative tolerance 1e-4 (absolute 1e-6), other
>   values as trimmed, case-insensitive strings, ``NULL`` as ``None``.
> * **unit_mismatch**: the result is not a match, but would be if the expected
>   ratio were multiplied by 100 or divided by 100 (a 0-1 ratio returned as a
>   percentage, or the reverse). Ratio expectations are: a scalar of a
>   ``type:ratio`` question or any non-integral scalar; for row expectations, the
>   non-integral numeric cells. A unit mismatch still counts as a miss.
> * **needs_review** (evaluation runs only): Genie could not grade the answer;
>   it counts as not matched and is listed in ``EvalRun.needs_review``.
>
> Summary counts: ``total``, ``sql_generated``, ``sql_succeeded``,
> ``with_expectations`` (results whose ``matches_expected`` is not ``None``),
> ``matches_expected``, ``errors``, ``unit_mismatch``, ``needs_review``.
>
> **accuracy** = ``matches_expected / with_expectations`` when
> ``with_expectations > 0`` (``accuracy_basis = "expected"``), else
> ``sql_succeeded / total`` (``accuracy_basis = "succeeded"``); 0.0 for an empty
> run. The tuning gate is ``accuracy >= 0.70`` (``ACCURACY_GATE``). Per split,
> ``Summary.tuning`` and ``Summary.holdout`` are ``{n, correct, accuracy}`` over
> the results with expectations in that split (``accuracy`` 0.0 when ``n`` is 0).
>
> L200-H also scores *correct interpretation*; that needs a person or a judge,
> so ``write_results_md`` leaves an empty ``Interpretation`` column for review.


| Metric | Value |
|---|---|
| Eval run | 01f1fbd28cef109fafbfd0dadbf2a9d3 |
| Started | 2026-12-19T17:35:14Z |
| Tuning accuracy | 65.4% (85/130) |
| Holdout accuracy | 94.7% (36/38) |
| Next plan | docs/tuning/tuning_plan_01.md |
| Asymptote reached | no |
| Stop rule | 0 tuning plan(s) applied; the stop rule needs at least 3 |
| Last deltas (pp) | [] |
| Holdout gap (pp) | 0.0 |

## Changes

_None._

## Tuning failures

Holdout failures are not listed.

| ID | Question | SQL succeeded | Unit mismatch | Needs review | Error |
|---|---|---|---|---|---|
| fbda742156435aefbfba246b54620aa4 | For policies that incepted in the first half of 2021, what premium was written and how much has been incurred on them? | yes | no | no |  |
| f44d93771c8555b68b073df80439741c | Who are our top five insureds by GWP? | yes | no | no |  |
| f09664e5cb565f88a0d74aa38167880d | What is the loss ratio of the general average population, given it carries no premium? | yes | no | no |  |
| ea4b657b39825811880002ecf204ff11 | What premium does each global party group bring in? Show the top ten. | yes | no | no |  |
| e591090907675157ba7603872a33ee93 | Show written premium for the ten largest client party IDs. | yes | no | no |  |
| e11b5f896d745c23b41be47848630791 | How much general average incurred loss sits against each year's premium, as a share of that premium? | yes | no | no |  |
| e0c70855f9af5837a7c6c8e112c02af1 | How large are outstanding case reserves relative to written premium for each year of account? | yes | no | no |  |
| d585a6f4dc5054da9213c52773fc2f70 | Which ten client party IDs have the most claims? | yes | no | no |  |
| d17340e3c51256e080db74cba172541c | Show premium and gross loss ratio for the five global parties with the most premium. | yes | no | no |  |
| d0612692c9fc599ca63a78bc1b15a583 | For each voyage or storage location, what share of total written premium has been consumed by incurred losses? | yes | no | no |  |
| bbad5945401956e6bf346d2aa41f13fc | What is the loss ratio for the general average claims population? | yes | no | no |  |
| b8f795d489d357cb80c7c2e57d818933 | Split incurred losses between general average claims and all other claims. | yes | no | no |  |
| b8b9ca384d0750208b1f11d335ede7f6 | What is the paid loss ratio (paid losses over written premium) by policy year? | yes | no | no |  |
| b4b6de13affd5c6c987eb8984242bda8 | Grouping approved client name variants together, what premium and incurred loss does each global party have? | yes | no | no |  |
| b373344ed75151c1916bc358626e1294 | Who are our five biggest clients by written premium? | yes | no | no |  |
| b11d743f233e57a18e482f8764924f0c | Per underwriting year, list the open claims, their outstanding reserve and the premium written that year. | yes | no | no |  |
| a7f1694a675d521cae783474f3ad34fe | For claims with a general average interest versus those without, how much has been incurred and what share of total p... | yes | no | no |  |
| a17bf3e40b82570b989368160f32ddcf | Which five clients have the most claims per policy? | yes | no | no |  |
| 997c55e778c15a158fa3571def25bd9b | How many general average claims arose per hundred policies in each underwriting year? | yes | no | no |  |
| 94ff4390d0825c0f90e6962e215e46ae | What is the loss ratio net of recoveries for the 2024 policy year? | yes | no | no |  |
| 9081ce4fbaea52c3b2084ebedc376564 | For each loss year, how does incurred loss compare to the premium written in the policy year with the same number? | yes | no | no |  |
| 877a351e80f55512908ebea3f6fecd8b | What is our overall marine cargo loss ratio across all years? | yes | no | no |  |
| 850d9f64e93c58799ebe66e4ec7b90fa | Among policies flagged as having claims, what is the loss ratio, and how much premium comes from claim-free policies? | yes | no | no |  |
| 826b477473a85040821bba733bec7e0b | How does Prairie Grain Co's claim frequency compare with the rest of our clients? | yes | no | no |  |
| 81ae15687bf657c8b8ec95cd56243125 | What is the loss ratio for each type of risk covered? | yes | no | no |  |
| 7bb0f56e85975d7f91b0f9d630a5aa15 | What is the loss ratio if we leave out general average claims? | yes | no | no |  |
| 794f7975806a5995928b500a7b8fd972 | For each underwriting year, compare reported claim frequency with the share of policies that actually had a claim. | yes | no | no |  |
| 725da647edfa5a19ab16232a5ddcd62c | Overall, does the net loss ratio reported agree with net incurred divided by total written premium? | yes | no | no |  |
| 6dd7518d518354909495c32768ae2982 | Give me the number of claims for each policy year. | yes | no | no |  |
| 59acf21e027351789899cc4b7efbc51c | As at what date are the premium figures valued? | yes | no | no |  |
| 57f98fcc3bf65e649cdc8022c48f21fa | Excluding general average, what is each year's loss ratio, and does it match the non general average loss ratio repor... | yes | no | no |  |
| 56949f547e54530ca8d87ccaa921a329 | Show the five biggest clients by premium together with how much they have incurred. | yes | no | no |  |
| 558a434ccef15042a8ab9d83ff8ad199 | Show policies and premium by inception year and the risk they cover. | yes | no | no |  |
| 469c2dfb3d8f512eb5c18c4a95d6ad8f | Across the whole portfolio, how many times the average policy premium is the average claim? | yes | no | no |  |
| 3dc0f0553f0256d2b45e79552b6b01bb | What is the average cost per claim for each year of account? | yes | no | no |  |
| 378750a8947554aa958a0dcc71d7e5d0 | Does the average claim severity in the loss ratio summary agree with the claims detail for each underwriting year? | yes | no | no |  |
| 32edc7fd41035ee5806063faefe1387a | What is the gross loss ratio for non general average business only? | yes | no | no |  |
| 2dfe613439ff553c8547d05edc0b0faf | What share of total gross incurred loss in USD comes from general average claims? | yes | no | no |  |
| 272d1ac5a76d55cf812029a1fba38525 | Counting only closed claims, what loss ratio does each underwriting year show against its premium? | yes | no | no |  |
| 22340251c7d15a848cc8be1c314f6f8c | How did the average claim size change between the 2021 and 2025 underwriting years? | yes | no | no |  |
| 1ef31b70b7bb5d35a618054b1746b4dc | Which ten insureds hold the most policies? | yes | no | no |  |
| 1dcccbc9aebc5dc89d027fa4657da923 | What share of policies written each year ended up with at least one claim? | yes | no | no |  |
| 19c03cef03a75c6f80018e7a092525f7 | How many claims per policy did we see each underwriting year, counting claims from the claims data and policies from ... | yes | no | no |  |
| 108759d417d9586eab73b1fa4cfd5d4e | What share of our written premium is on policies that have had claims? | yes | no | no |  |
| 06796d1b328d5f8e999a01a30b533cb3 | Which clients paid premium but have never had a claim? | yes | no | yes |  |
