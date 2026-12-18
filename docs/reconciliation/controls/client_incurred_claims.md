# Control profile: client_incurred_claims

Written by session 21 (wave d1), build run 9015116680431, 2026-12-18. Read-only (`read_files` on the volume, `SELECT` on sources). Only counts and totals are recorded here, no row-level client values.

## Declaration (`docs/plans/de_sources.json`)

| Field | Value |
|---|---|
| path | /Volumes/crb_we_marine_uat/controls/reconciliation/claims/incurred_by_client/ |
| format | csv (header) |
| authority | authoritative (ground truth) |
| keys | client_id, underwriting_year, currency_code |
| measures | incurred, paid, outstanding |
| currency | native |
| as_of | 2026-12-10 |
| tolerance | relative 0.001, absolute 1.0 |

## Structure

* Files: 1 (`client_incurred_claims_2026-12-10.csv`). Rows: 220. `_rescued_data` non-null rows: 0 (clean parse).
* Columns and inferred types: `client_id` int, `underwriting_year` int, `currency_code` string, `incurred` double, `paid` double, `outstanding` double, `as_of_date` date.
* Every declared key and measure exists in the file. Extra column: `as_of_date`.

## Keys

| Check | Result |
|---|---|
| Composite key (client_id, underwriting_year, currency_code) unique | yes: 220 distinct of 220 rows |
| Null key values | 0 |
| Distinct client_id | 43 (1 to 13 rows each; 41 clients have more than one currency) |
| underwriting_year range | 2021 to 2025 (5 years) |
| currency_code values | EUR (36 clients), GBP (36), USD (38) |

## Measures

| Measure | Total (mixed native currency) | Nulls |
|---|---|---|
| incurred | 24,668,994 | 0 |
| paid | 24,598,994 | 0 |
| outstanding | 70,000 | 0 |

`incurred = paid + outstanding` holds on all 220 rows (difference within 0.01).

By currency (native totals, not additive across currencies):

| currency_code | rows | incurred | paid | outstanding |
|---|---|---|---|---|
| EUR | 63 | 1,225,526 | 1,225,526 | 0 |
| GBP | 77 | 1,683,995 | 1,663,995 | 20,000 |
| USD | 80 | 21,759,473 | 21,709,473 | 50,000 |

By underwriting_year (incurred, mixed currency): 2021: 20,973,490 (43 rows); 2022: 662,563 (43); 2023: 979,397 (44); 2024: 1,265,432 (45); 2025: 788,112 (45).

By first key `client_id` (totals, mixed currency, rounded): client 1 carries 21,238,230 incurred / 21,188,230 paid / 50,000 outstanding (13 rows, 86% of incurred); client 2: 437,630 / 417,630 / 20,000 (6 rows); client 4: one row, all zero. Clients 2000 to 2039 (40 clients, 5 rows each): incurred between 22,693 and 201,898 per client, paid = incurred, outstanding 0. All outstanding (70,000) sits on clients 1 and 2.

## as_of

`as_of_date` has one value, 2026-12-10, equal to the declared `as_of`. Source `published.loss_claims_financial_detail` rows with `is_current = true` all have `valued_as_of` = 2026-12-10, so the valuation dates align.

## Key mapping to source identifiers

Match rate = distinct control key values found in the source column / distinct control key values (full set, not a sample, since the control is small).

| Control key | Source column | Match | Notes |
|---|---|---|---|
| client_id | crb_we_di_uat.published.loss_claims.client_party_id | 43/43 (100%) | source has 43 distinct; recommended |
| client_id | crb_we_di_uat.raw.client_party.party_id | 43/43 (100%) | 48 parties in source (party master) |
| client_id | crb_we_di_uat.raw.client_party.global_party_id | 40/43 | different identifier space; not the key |
| client_id | crb_we_di_uat.raw.eclipse_loss.GlobalClientId | 40/43 | overlap is numeric coincidence; composite totals do not reconcile (below) |
| underwriting_year | year(crb_we_di_uat.published.claim_policy.policy_effective_date) | 5/5 | recommended (source has 6 years) |
| underwriting_year | year(crb_we_di_uat.raw.pas_policy.inception) | 5/5 | source has 6 years |
| underwriting_year | year(crb_we_di_uat.raw.eclipse_loss.PolicyInception) | 5/5 | |
| currency_code | crb_we_di_uat.published.loss_claims_financial_detail.currency_code | 3/3 | recommended |
| currency_code | crb_we_di_uat.raw.eclipse_loss.CurrencyCode | 3/3 | |
| currency_code | crb_we_di_uat.raw.fx_rates.currency_code | 3/3 | all three convertible to USD |
| currency_code | crb_we_di_uat.raw.pas_policy.currency_code | 1/3 | policy currency differs from claim currency |

Per-key query pattern used (the source expression varies per row of the table):

```sql
WITH c AS (SELECT DISTINCT CAST(client_id AS BIGINT) v
           FROM read_files('/Volumes/crb_we_marine_uat/controls/reconciliation/claims/incurred_by_client/', format => 'csv', header => true)),
     s AS (SELECT DISTINCT client_party_id v FROM crb_we_di_uat.published.loss_claims)
SELECT COUNT(*) AS control_values, COUNT(s.v) AS matched FROM c LEFT JOIN s ON c.v = s.v;
```

### Composite key and measure check (which rule reproduces the control)

| Source path | Control rows matched | Rows within tolerance |
|---|---|---|
| published: loss_claims.client_party_id + year(claim_policy.policy_effective_date) + loss_claims_financial_detail.currency_code, `is_current` rows, sum of incurred_total / paid_total / outstanding_total | 220/220 (source 220 combinations) | incurred 220, paid 220, outstanding 220; max incurred difference 0.0 |
| raw eclipse_loss: GlobalClientId + year(PolicyInception) + CurrencyCode, sum TotalIncurred | 200/220 | incurred 1; matched total 84,970 vs 24,668,994 |
| raw eclipse_loss joined to client_party (global_party_id -> party_id) | 220/220 (source 233 combinations) | incurred 1; matched total 206,888 vs 24,668,994 |

```sql
WITH c AS (SELECT CAST(client_id AS BIGINT) cid, underwriting_year uy, currency_code ccy, incurred, paid, outstanding
           FROM read_files('/Volumes/crb_we_marine_uat/controls/reconciliation/claims/incurred_by_client/', format => 'csv', header => true)),
     s AS (SELECT lc.client_party_id cid, year(cp.policy_effective_date) uy, f.currency_code ccy,
                  SUM(f.incurred_total) inc, SUM(f.paid_total) paid, SUM(f.outstanding_total) os
           FROM crb_we_di_uat.published.loss_claims lc
           JOIN crb_we_di_uat.published.claim_policy cp ON lc.claim_policy_id = cp.claim_policy_id
           JOIN crb_we_di_uat.published.loss_claims_financial_detail f ON f.claim_id = lc.claim_id AND f.is_current
           GROUP BY ALL)
SELECT COUNT(*) ctl_rows, COUNT(s.cid) matched,
       SUM(CASE WHEN ABS(c.incurred - s.inc) <= GREATEST(1.0, 0.001 * ABS(c.incurred)) THEN 1 ELSE 0 END) incurred_within_tol
FROM c LEFT JOIN s ON c.cid = s.cid AND c.uy = s.uy AND c.ccy = s.ccy;
```

## Findings for Gate 1

* The control is reproduced exactly by the published claims path: client = `loss_claims.client_party_id`, underwriting year = year of `claim_policy.policy_effective_date`, native claim currency from `loss_claims_financial_detail.currency_code`, current financial rows (`is_current`), measures `incurred_total`, `paid_total`, `outstanding_total`. Design should use this rule for the reconciliation target.
* `raw.eclipse_loss` totals are far below the control under every key mapping tried; it is not the basis of this control. Do not reconcile against it without a further rule.
* Concentration: client 1 and underwriting year 2021 dominate incurred (86% and 85%). Relative tolerance on aggregated totals will be driven by these rows.
* Measures are native currency; any USD reconciliation needs `raw.fx_rates` (all three control currencies present).
* No data gaps: every declared key and measure exists in the file.
