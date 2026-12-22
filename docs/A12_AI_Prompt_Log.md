# A12: AI-assisted development log (ADLC)

Approved tools used:
- **Claude in VS Code** (Claude Code extension), for planning, building, testing, deploying and verifying.
- **Agentforce / Einstein Formula Assistant** in the Salesforce org, for drafting a formula (required once by A6).

Each entry gives the prompt (condensed from what was actually asked), what the AI produced, and how the result was checked and corrected. Evidence files are under `submission/evidence/`.

## How the prompts were written
Every prompt carried:
- **Context**: the org alias, project path, object API names, and the PDF section being worked on.
- **Constraints**:
  - don't recreate A1/A2;
  - don't confuse standard Order/Product2 with Order__c/Product__c;
  - no SOQL/DML in loops;
  - no destructive deploys;
  - no credentials in output.
- **Expected output**: the exact values from the PDF (for example 403,550, or ORD-1001 = 134,000), so the result could be checked.

---

## 1. Plan: audit before building
| | |
|---|---|
| Tool | Claude in VS Code |
| Prompt | "Audit the SFDX project and the QuickDeal org against the assessment before changing anything. A1/A2 are already done by me: check them, don't recreate them. A standard and a custom object can have the same label (Order / Order__c, Product2 / Product__c), so don't confuse them. Leave unrelated custom objects (Student__c, Course__c, Batch__c, Enrollment__c) alone." |
| AI output | Retrieved metadata; record counts and control totals; a list of naming differences from the PDF (`Order_Reference__c`, `Stock_Quantity__c`, `Discount_Percent__c` as Percent). |
| Review | Compared the totals with Section 2: 4 accounts, 6 products, 6 orders, 11 items, 66 units, gross 484,500, net 403,550. All matched. Decided to **keep** the existing field names instead of renaming them (renaming would break A1/A2). Evidence: `Part_A/A1_A2_checks.txt`. |

## 2. Design / Build: A4 security model
| | |
|---|---|
| Tool | Claude in VS Code |
| Prompt | "Build A4: Sales Manager > Sales Rep and Warehouse roles, a minimum-access profile, permission sets Order_Entry / Order_Approver / Warehouse_Access, permission set groups with muting so reps can't delete orders, Order__c OWD Private, and a sharing rule giving Approved orders to the Warehouse Team read-only. Then verify each user's access with real queries." |
| AI output | Profile, permission set, PSG, muting and sharing-rule metadata, plus a user-creation script. |
| Review | Verification found the generated profile had been cloned from Standard Platform User, which gave Edit on Discount % and CRUD on Account. **Rebuilt it** as true minimum access and re-verified: Meera has Discount read-only and no Delete. Creating the users failed on the CRM Content licence flag, so that flag was turned off. Evidence: `Part_A/A4_access_verification.txt`, screenshots `A4_PermSet_*`. |

## 3. Build: A7 trigger
| | |
|---|---|
| Tool | Claude in VS Code |
| Prompt | "Write a bulkified after-update handler for Order__c that applies R6 when Status changes to Shipped: at most 2 SOQL and 1 DML, a running stock map, all-or-nothing per order, and the error 'Insufficient stock for <product>. Available: X, Requested: Y'." |
| AI output | `OrderTrigger`, `OrderTriggerHandler`, `InsufficientStockException`. |
| Review | Ran the 4 A7 scenarios on live data inside savepoints, rolled back afterwards: ship ORD-1002 gives P003 110 / P002 190; Laptop 40/50 raises the error and P003 stays unchanged; partial success gives ORD-A ok / ORD-B blocked; a Submitted order changes nothing. Evidence: `Part_A/A7_trigger_scenarios.txt`. |

## 4. Test: A8 tests and A4 behavioural tests
| | |
|---|---|
| Tool | Claude in VS Code |
| Prompt | "Write OrderTriggerTest with @TestSetup and the required methods, with meaningful assertions and at least 90% coverage. Add tests that run as the real users (System.runAs + USER_MODE) to prove Meera can't edit Discount or delete, Karthik can set 12%, and Ravi can only read a shared order." |
| AI output | 9 trigger test methods (including all-or-nothing, partial success, no double deduction, 200-order bulk with Limits checks) and 5 security tests. |
| Review | The **first deploy of the security tests failed 4/5**: criteria-based sharing rules aren't calculated inside Apex tests. Removed that assertion, documented why, and proved the sharing rule with live data instead (`Part_A/A4_sharing_rule_check.txt`). Final run: 15/15; coverage trigger 100%, handler 98%. Evidence: `Testing/A4_A8_A11_apex_tests_2026-12-21.txt`. |

## 5. Deploy: validation, then real deploy to a second org
| | |
|---|---|
| Tool | Claude in VS Code |
| Prompt | "Validate deploying the whole project with the manifest, running OrderTriggerTest and OrderSummaryControllerTest. Validation only: don't deploy into an org that belongs to another project." |
| AI output | `manifest/package.xml` and `sf project deploy validate` runs. |
| Review | The first validation **failed**: OrderSummaryController uses `WITH USER_MODE`, and field access in a fresh org had only been granted through the UI. Fixed by source-tracking the Admin field permissions; re-validation succeeded 10/10. Re-validated against QuickDeal on 2026-12-22: 83/83 components, 10/10 tests, check-only. Evidence: `Deployment/A12_validation_QuickDeal_2026-12-22.txt`, screenshot `A12_Validation_Detail.png`. Real deploy to the new Developer Edition org `QuickDealTarget` on 2026-12-22: 0Affj00000egQezCAE succeeded, 83/83 components, 10/10 tests. A first attempt stayed in the Salesforce queue as Pending, so I cancelled it and ran the deploy again. Evidence: `Deployment/A12_deploy_QuickDealTarget.txt`. |

## 6. Monitor / Verify: genuine UI evidence
| | |
|---|---|
| Tool | Claude in VS Code (Playwright with the installed Edge browser) |
| Prompt | "Capture real screenshots of each Part A item from the live org. Don't fabricate anything, don't expose usernames or emails, and restore any record changed for a demo." |
| AI output | 39 screenshots, plus a scripted run of the Cancel Order flow on ORD-1005. |
| Review | Problems found and fixed: a pop-up covered a page; the Users page showed usernames and a personal email (re-captured with masking); the first Developer Console queries rendered blank (added a wait and retry). After the cancel demo, ORD-1005 was restored and the task created by the restore was deleted. Evidence: `Screenshots/README.md`, `Part_A/A6_cancel_flow_ui_run.txt`. |

## 7. Build (formula): Agentforce / Einstein Formula Assistant
| | |
|---|---|
| Tool | Einstein Formula Assistant (Agentforce for Admins) in the formula editor of `Order__c.Days_Open__c` |
| Prompt | Entered in the formula editor, then **Fix Formula** was clicked: `/* Return the number of whole days from Order Date (Order_Date__c, a Date field) until today. Return blank if Order Date is blank. */` |
| AI output | `IF (ISBLANK (Order_Date__c), NULL, TODAY () - Order_Date__c)` |
| Review | Clicked **Update Formula** and **Check Syntax**: "No syntax errors in merge fields or functions." The logic matches A3 (today minus Order Date). However, the field already uses *Treat blank fields as blanks*, so `TODAY() - Order_Date__c` returns blank on its own and the `IF(ISBLANK…)` wrapper is redundant. **Kept the simpler existing formula; nothing was saved.** Confirmed afterwards that the field still holds `TODAY() - Order_Date__c`. Screenshots: `A6_A12_Agentforce_Formula_Prompt.png`, `A6_A12_Agentforce_Formula_Result.png`, `A6_A12_Agentforce_Check_Syntax.png`. |

---

### Lessons
- An AI draft is a starting point. Each one above was accepted only after a real run (tests, live queries, syntax check, UI check).
- Asking for the **expected values** in the prompt made errors easy to spot (wrong profile permissions, failed validation, the sharing-rule test limit).
- Generated security metadata needs checking against effective access, not just a successful deploy.
