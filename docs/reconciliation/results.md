# Reconciliation results: marine_lr_v3

Written by session 26 (wave d7), build run 998160774028158, 2026-12-19. Read-only SQL on serverless against the published tables built by session 25 (pipeline update `c82c8949-66c7-43d0-b201-1fe80e2280eb`). These may be synthetic or development data: the numbers are build checks, not client results.

Published schema: `crb_we_marine_uat.dev_ethan_lee_published_v3`. Rule per control: `docs/design/pipeline_design.md` (Authoritative controls), accepted at Gate 1 (`reviews/decisions.yaml` `client_incurred_claims_reproduced` = accept).

A key matches when every measure is within tolerance: `abs(control - published) <= greatest(absolute, relative * abs(control))`. Comparison is in the control's (native) currency.

## Summary

| Control | Authority | Control keys | Published keys | Matched | Mismatched | Missing in published | Missing in control | Result |
|---|---|---|---|---|---|---|---|---|
| client_incurred_claims | authoritative | 220 | 220 | 220 | 0 | 0 | 0 | reconciles exactly |

## client_incurred_claims

* Control: `/Volumes/crb_we_marine_uat/controls/reconciliation/claims/incurred_by_client/` (1 csv file, 220 rows), keys `client_id`, `underwriting_year`, `currency_code`; measures `incurred`, `paid`, `outstanding`; native currency; as of 2026-12-10; tolerance relative 0.001, absolute 1.0.
* Published side: `fct_claim_financial` (447 rows) grouped by `client_party_id`, `underwriting_year`, `currency_code`, summing `gross_incurred`, `paid`, `outstanding` (original currency).
* Valuation date: all 447 published rows have `valued_as_of` = 2026-12-10, equal to the control `as_of`. No timing difference.
* Null keys on the published side: 0 rows.

### Counts by key

| | Count |
|---|---|
| Control keys | 220 |
| Published keys | 220 |
| On both sides | 220 |
| Matched (all three measures within tolerance) | 220 |
| Mismatched on incurred | 0 |
| Mismatched on paid | 0 |
| Mismatched on outstanding | 0 |
| Missing in published | 0 |
| Missing in control | 0 |

### Totals (native currency; not additive across currencies)

| Measure | Control | Published | Largest key difference |
|---|---|---|---|
| incurred | 24,668,994.00 | 24,668,994.00 | 0.00 |
| paid | 24,598,994.00 | 24,598,994.00 | 0.00 |
| outstanding | 70,000.00 | 70,000.00 | 0.00 |

| currency_code | Control incurred | Published incurred |
|---|---|---|
| EUR | 1,225,526.00 | 1,225,526.00 |
| GBP | 1,683,995.00 | 1,683,995.00 |
| USD | 21,759,473.00 | 21,759,473.00 |

Second method (exact set comparison, values rounded to 2 dp): control EXCEPT published = 0 rows; published EXCEPT control = 0 rows.

Mismatch causes: none to explain (`docs/reconciliation/mismatches/client_incurred_claims.md`).

### SQL (key comparison)

```sql
WITH c AS (
  SELECT CAST(client_id AS BIGINT) cid, CAST(underwriting_year AS INT) uy, currency_code ccy,
         CAST(incurred AS DECIMAL(20,2)) incurred, CAST(paid AS DECIMAL(20,2)) paid, CAST(outstanding AS DECIMAL(20,2)) outstanding
  FROM read_files('/Volumes/crb_we_marine_uat/controls/reconciliation/claims/incurred_by_client/', format => 'csv', header => true)),
s AS (
  SELECT CAST(client_party_id AS BIGINT) cid, CAST(underwriting_year AS INT) uy, currency_code ccy,
         SUM(gross_incurred) incurred, SUM(paid) paid, SUM(outstanding) outstanding
  FROM crb_we_marine_uat.dev_ethan_lee_published_v3.fct_claim_financial
  GROUP BY ALL),
j AS (
  SELECT c.cid IS NOT NULL in_c, s.cid IS NOT NULL in_s,
         ABS(c.incurred - s.incurred) <= GREATEST(1.0, 0.001*ABS(c.incurred)) inc_ok,
         ABS(c.paid - s.paid) <= GREATEST(1.0, 0.001*ABS(c.paid)) paid_ok,
         ABS(c.outstanding - s.outstanding) <= GREATEST(1.0, 0.001*ABS(c.outstanding)) os_ok,
         ABS(c.incurred - s.incurred) d_inc, ABS(c.paid - s.paid) d_paid, ABS(c.outstanding - s.outstanding) d_os,
         c.incurred ci, c.paid cp, c.outstanding co, s.incurred si, s.paid sp, s.outstanding so
  FROM c FULL OUTER JOIN s ON c.cid = s.cid AND c.uy = s.uy AND c.ccy = s.ccy)
SELECT COUNT_IF(in_c) control_keys, COUNT_IF(in_s) published_keys, COUNT_IF(in_c AND in_s) both_sides,
       COUNT_IF(in_c AND in_s AND inc_ok AND paid_ok AND os_ok) matched,
       COUNT_IF(in_c AND in_s AND NOT (inc_ok AND paid_ok AND os_ok)) mismatched,
       COUNT_IF(in_c AND in_s AND NOT inc_ok) mm_incurred, COUNT_IF(in_c AND in_s AND NOT paid_ok) mm_paid,
       COUNT_IF(in_c AND in_s AND NOT os_ok) mm_outstanding,
       COUNT_IF(in_c AND NOT in_s) missing_in_published, COUNT_IF(in_s AND NOT in_c) missing_in_control,
       SUM(ci) ctl_incurred, SUM(si) pub_incurred, SUM(cp) ctl_paid, SUM(sp) pub_paid, SUM(co) ctl_os, SUM(so) pub_os,
       MAX(d_inc) max_d_inc, MAX(d_paid) max_d_paid, MAX(d_os) max_d_os
FROM j;
```

### SQL (exact set comparison)

```sql
WITH c AS (SELECT CAST(client_id AS BIGINT) cid, CAST(underwriting_year AS INT) uy, currency_code ccy,
                  CAST(ROUND(incurred,2) AS DECIMAL(20,2)) i, CAST(ROUND(paid,2) AS DECIMAL(20,2)) p, CAST(ROUND(outstanding,2) AS DECIMAL(20,2)) o
           FROM read_files('/Volumes/crb_we_marine_uat/controls/reconciliation/claims/incurred_by_client/', format => 'csv', header => true)),
     s AS (SELECT CAST(client_party_id AS BIGINT) cid, CAST(underwriting_year AS INT) uy, currency_code ccy,
                  CAST(ROUND(SUM(gross_incurred),2) AS DECIMAL(20,2)) i, CAST(ROUND(SUM(paid),2) AS DECIMAL(20,2)) p, CAST(ROUND(SUM(outstanding),2) AS DECIMAL(20,2)) o
           FROM crb_we_marine_uat.dev_ethan_lee_published_v3.fct_claim_financial GROUP BY ALL)
SELECT (SELECT COUNT(*) FROM (SELECT * FROM c EXCEPT SELECT * FROM s)) control_only,
       (SELECT COUNT(*) FROM (SELECT * FROM s EXCEPT SELECT * FROM c)) published_only;
```

## Expectation rejections

All five quarantine tables in `dev_ethan_lee_transform_v3` have 0 rows (checked by this session), and `data-pipelines/RUN_NOTES.md` reports 0 failed and 0 dropped records on all 32 expectations, equal to the design's "fails today" count of 0. Nothing above the design's expectation, so no rejection finding.

## Other observation (not a control)

* `loss_ratio_by_year_client` has 1 row for underwriting year 2026 (premium only, no claims) with `gross_loss_ratio` = 0, where the design table shows "none". Raised as finding `uw_2026_zero_loss_ratio` in `reviews/gate2-data/round-1/`.
