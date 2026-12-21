# Project audit before execution (2026-12-21)

State of every requirement **at the start of this session**, before any new change.
Sources read: assessment PDF, `docs/PART_A_SUMMARY.txt`, `quickdeal-orders/docs/PART_B_SUMMARY.md`, both git histories, live org `QuickDeal`.

## Baseline checks run first (no changes made)

| Check | Result |
|---|---|
| Org connections | `QuickDeal` (00Dg800000WfosrEAB) Connected; `PlayArena` Connected |
| Org data vs Section 2 | 6 orders, statuses/discounts/totals/nets exactly as Section 2; stock P001-P006 = 40/200/120/60/80/90 (untouched) |
| Apex tests (OrderTriggerTest, OrderSummaryControllerTest) | 10/10 pass; trigger 100%, handler 98%, controller 100%; org-wide 98% |
| Part B unit tests | 29/29 pass (`py -m unittest -v`) |
| Part B `py main.py --init` | Still fails: PermissionError Errno 13 on `schema.sql` (endpoint security) |
| Java / MySQL implementation | **None exists** anywhere under `C:\SalesforceProjects`; Part B is Python + SQLite (see PROJECT_DECISIONS D1) |

## Part A (Salesforce)

| Req | Existing implementation | Verified? | Missing at start | Planned action |
|---|---|---|---|---|
| A1 | Built by trainee: Account.Customer_Code__c, Product__c, Order__c, Order_Item__c junction, roll-ups | Metadata yes; ORD-1001 roll-up and cascade delete not evidenced | Expected-check evidence; Schema Builder screenshot | Script `a1_a2_checks.apex` (savepoint); screenshot → trainee |
| A2 | Loaded by trainee (Import Wizard + Data Loader) | Control totals matched earlier | Counts/totals evidence file; the 4 CSVs + success/error files not in repo | Evidence via script; CSVs/result files → trainee |
| A3 | 4 formulas, 3 validation rules | Yes: `evidence/A3_validation_results.txt` | Screenshots | Screenshots → trainee |
| A4 | Roles, users, min-access profile, perm sets, muting PSGs, OWD Private, sharing rule, manual share | Permissions/FLS/UserRecordAccess evidenced | Behavioural proof of the user actions (edit/delete/save as each user) | New `QuickDealSecurityTest` (runAs + USER_MODE) |
| A5 | 2 record types, 2 layouts, compact layout | Yes: `evidence/A5_record_type_picklists.txt` | Screenshots | Screenshots → trainee |
| A6 | 3 flows, approval process, email template, Cancel Order action | Follow-up + approval scenarios evidenced | Cancel Order screen-flow UI test; Agentforce prompt; screenshots | UI-only → trainee |
| A7 | OrderTrigger, handler, InsufficientStockException | Yes: 4 scenarios `evidence/A7_trigger_scenarios.txt` | None | Re-run tests only |
| A8 | OrderTriggerTest (8 methods) | Yes, 98-100% | None | Re-run |
| A9 | 4 SOQL + 1 SOSL + GraphQL note | Yes: `evidence/A9_query_results.txt` | Developer Console screenshots | Screenshots → trainee |
| A10 | 3 reports + 2 source reports, dynamic dashboard, Sales Cloud touchpoint | Yes: `evidence/A10_*.txt` | Screenshots | Screenshots → trainee |
| A11 | Controller + test, LWC, Order Record Page (Dynamic Forms) | Controller output evidenced | Screenshots of ORD-1001/1002/1004 | Screenshots → trainee |
| A12 | SFDX project, git (11 commits), manifest, PlayArena validation 10/10, comparison note, AI log (5 rows) | Validation yes | Real deploy (needs approval); Agentforce AI-log row; GitHub push | Re-validate; approval + push → trainee |

## Part B (Python + SQLite, repo `quickdeal-orders`)

| Req | Existing implementation | Verified? | Missing at start | Planned action |
|---|---|---|---|---|
| B1 | docs/01-04 (requirements, ER, architecture, SDLC, tech note) | Reviewed | None | — |
| B2 | schema.sql, docs/05, constraint tests | Yes (evidence) | None (DCL theory-only, allowed) | — |
| B3 | sql/b3_queries.sql, view, index, plans | Yes: `B3_query_results.txt` | None | — |
| B4 | models.py, repository.py | Yes: 8 samples in demo output | None | — |
| B5 | main.py menu, service.py | S1-S11 via integration test | Live CLI run (blocked) | IT exception / Codespaces → trainee |
| B6 | Transactions, logging, ACID note | Yes: samples 1-5 + demo_app.log | Real `app.log` from S1-S11 | Same as B5 |
| B7 | 29 tests, test report, debugging log | Yes | None (entry 1 is from Part A) | — |
| B8 | PBKDF2, parameterised SQL, RBAC, note | Yes | None | — |
| B9 | 14 commits, branch merge, report.json export, REST note | Yes locally | GitHub push; `report.json` from real S11 | → trainee |
