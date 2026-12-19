# UC Pages results: marine_cargo_loss_ratio

Session 07, run 355459997171461, 2026-12-19T16:33:55Z. SDK 0.1.8. Live `pages.upsert_pages(dry_run=False, status=DRAFT)` into the development domain (sdk_config.json `pages_domain_id`; id not written here). No domain was created.

| Term | Action | Page id | Status | Domain | Error |
|---|---|---|---|---|---|
| Accident Year | created | 76aa57c6-361b-44d7-9491-583b2e1a99be | DRAFT | development domain |  |
| Average Claim Severity | created | 42741fae-7fbb-4c2a-bd68-a0bb5f76d59a | DRAFT | development domain |  |
| Cause of Loss | created | c627b6c6-9be9-4a40-bcbb-f397625fdbf3 | DRAFT | development domain |  |
| Claim Frequency | created | a0eb0b1e-756e-434a-b433-c7535ef2091e | DRAFT | development domain |  |
| Claim Status | created | da1a45e3-b9de-4fd9-a0e8-d6fca13730b0 | DRAFT | development domain |  |
| Conveyance Limit | created | e274dfe3-4765-4d0d-9a7a-30e546bc2a86 | DRAFT | development domain |  |
| Deposit Premium | created | e0583d43-0399-4ecc-ab67-ba2d5111b888 | DRAFT | development domain |  |
| Earned Premium | created | b3ba03ae-f419-4f54-a1f4-0aae6485b8c2 | DRAFT | development domain |  |
| General Average | created | 7c3c1c79-36c5-4811-9973-1d650226decd | DRAFT | development domain |  |
| Gross Loss Ratio | created | d707198b-ac5c-487c-8311-641302620cfa | DRAFT | development domain |  |
| Incurred Loss | created | 63df591d-c2e5-4304-8b26-d36c1cebbcaf | DRAFT | development domain |  |
| Loss Ratio | created | 8e27b855-92a9-4c97-a680-50840662fdd9 | DRAFT | development domain |  |
| Net Incurred Loss | created | 4724df1e-98ba-460e-b04e-73e85e4d008f | DRAFT | development domain |  |
| Net Loss Ratio | created | d1e21bbd-766a-4b11-908f-c5ab0f40a1b5 | DRAFT | development domain |  |
| Open Cover | created | 46d3e789-c4a3-4925-91b7-fcb4c0d1f87f | DRAFT | development domain |  |
| Outstanding Loss | created | 0812f9bf-fabd-43b1-9775-1ab22a170698 | DRAFT | development domain |  |
| Paid Loss | created | c2741d8c-1f16-4136-9f47-86e3562f1465 | DRAFT | development domain |  |
| Paid Loss Ratio | created | 2a665ccd-696d-482d-96b3-181634670487 | DRAFT | development domain |  |
| Recoveries | created | 8d74d8d9-5daa-46c7-ae9c-c35f6efc3123 | DRAFT | development domain |  |
| Reporting Currency Conversion | created | d2c7092e-e42e-4c01-bf5e-4f8fede87ebf | DRAFT | development domain |  |
| Signed Line | created | 6d10f884-2a7f-4a8f-b74f-a7cf22fe50ba | DRAFT | development domain |  |
| Underwriting Year | created | 52ee7156-543b-423e-871a-79564fe8e9ab | DRAFT | development domain |  |
| Written Premium | created | 8b9e516b-1ba2-4592-bf9d-a29cef47c491 | DRAFT | development domain |  |

Totals: 23 created, 0 updated, 0 unchanged, 0 errors (23 terms).

Verification: each page id read back with `GET /api/2.0/knowledge/pages/<id>` (title matches the term, domain is the development domain, state DRAFT; 23/23). A second dry run over the same terms reports 23 unchanged.

Page ids for the tuning stage: the Page id column above.
