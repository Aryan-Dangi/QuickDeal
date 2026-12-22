# Project test results (actual runs only)

## 2026-12-21

| Run | Command / script | Result | Evidence |
|---|---|---|---|
| Apex tests (A4, A8, A11) | `sf apex run test -o QuickDeal -n OrderTriggerTest -n OrderSummaryControllerTest -n QuickDealSecurityTest -c -r human` | **15/15 methods pass** ("Tests Ran 18" includes 3 @TestSetup). Coverage: OrderTrigger 100%, OrderTriggerHandler 98%, InsufficientStockException 100%, OrderSummaryController 100%; org-wide 98% | `submission/evidence/Testing/A4_A8_A11_apex_tests_2026-12-21.txt` |
| QuickDealSecurityTest first deploy | `sf project deploy start -m ApexClass:QuickDealSecurityTest -l RunSpecifiedTests` | **Failed 4/5, deploy rolled back.** Sharing-rule visibility was not calculated in the test context | — (decision D7) |
| QuickDealSecurityTest second deploy | same | Succeeded, 5/5, deploy 0Afg800000R09LVCAZ | test-result file above |
| A1/A2 checks | `sf apex run -f scripts/apex/a1_a2_checks.apex` | Accounts 4, Product 6, Order 6, Item 11, units 66, gross 484,500, net 403,550 (5 orders), High Value ORD-1001/1003; ORD-1001 = 134,000 / 2 items; cascade delete: 2 → 0 items; rolled back, counts still 6/11 | `submission/evidence/Part_A/A1_A2_checks.txt` |
| Drift / deployability check | `sf project deploy validate -o QuickDeal -x manifest/package.xml -l RunSpecifiedTests` (check-only) | Succeeded: 83/83 components, 10/10 tests, job 0Afg800000R09QLCAZ (**not deployed**) | `submission/evidence/Deployment/A12_validation_QuickDeal_recheck.txt` |
| Org data query | SOQL on Order__c / Product__c | Matches Section 2 exactly; stock untouched | (shown in audit) |
| A6 Cancel Order flow (UI, Playwright/Edge) | Cancel Order button on ORD-1005 | Blank reason rejected; with a reason, the status is Cancelled and the confirmation text is shown. Restored to Submitted with 0 tasks | `submission/evidence/Part_A/A6_cancel_flow_ui_run.txt`, screenshots A6_* |
| A3 discount VR (UI) | Edit ORD-1002, Discount 35, Save | Blocked: "Discount must be between 0 and 30 percent."; record unchanged | A3_Discount_Validation_Error.png |
| A5 New Order forms (UI) | New Bulk / Standard Order | Bulk: 4 statuses + Bulk Handling section; Standard: 5 statuses | A5_New_* screenshots |
| A9 queries (Developer Console) | Query Editor, 4 SOQL + 1 SOSL | Same results as `A9_query_results.txt` | A9_DevConsole_* screenshots |
| Part B unit tests | `py -m unittest -v` | **29/29 OK**, 1.37 s | `submission/evidence/Testing/B7_unittest_2026-12-21.txt` |
| Part B init | `py main.py --db <scratch>\probe.db --init` | **FAILED**: `[Errno 13] Permission denied: ...\schema.sql` (environment, D4) | — |

## Cross-part consistency (same rules, same data)

| Check | Part A (Salesforce) | Part B (Python/SQLite) | Match |
|---|---|---|---|
| Gross of all 6 orders | 484,500 (`A1_A2_checks.txt`) | 484,500 (B3 control totals) | Yes |
| Net excl. Cancelled (R8) | 403,550, 5 orders | 403,550, 5 orders (S3) | Yes |
| High Value (R4, ≥100,000) | ORD-1001, ORD-1003 | 1001, 1003 (Q8 view) | Yes |
| Discount range (R3) | Blocks 35, message "Discount must be between 0 and 30 percent." | InvalidDiscountError, same message; CHECK 0-30 | Yes |
| Cancel needs reason (R5) | Validation rule + screen flow | Service + CHECK constraint | Yes |
| Ship all-or-nothing (R6) | ORD-1008 blocked "Available: 40, Requested: 50", P003 stays 120 | Order 1008 rolled back, P003 110 (after S7), P001 40 | Yes (same message format) |
| Ship ORD/Order 1002 | P003 110, P002 190 | P003 120→110, P002 200→190 | Yes |
| Approval / RBAC (R7) | Approval process for High Value | Clerk >10% denied, Manager allowed | Yes (each part's own rule) |

## Earlier runs (2026-12-17/18)
- PlayArena check-only validation: 10/10, job 0Afg700000OXxtACAT. Evidence: `submission/evidence/Deployment/A12_validation_PlayArena.txt`
- First Apex run: `submission/evidence/Testing/A8_apex_tests_first_run.txt`
- First Part B run: `submission/evidence/Testing/B7_unittest_first_run.txt`
- A3, A4, A5, A6, A7, A9, A10 and A11 scenario outputs: `submission/evidence/Part_A/`
- B2, B3, B4, B6 and B8 outputs: `submission/evidence/Part_B/`

## Not tested (and why)
- A12 real deployment: done 2026-12-22 to QuickDealTarget (new Dev Edition org), deploy 0Affj00000egQezCAE, 83/83 components, 10/10 tests.
- Part B live S1 to S11 CLI run: blocked by the environment. The same steps pass in the integration test `ScenarioS1toS11Test`.
