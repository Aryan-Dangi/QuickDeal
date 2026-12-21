# QuickDeal Mini Project: Final Submission Report

**Status date:** 2026-12-21
**Repos:** `C:\SalesforceProjects\QuickDeal` (Part A, SFDX) and `C:\SalesforceProjects\quickdeal-orders` (Part B, Python + SQLite). Both are local git repos and **not yet on GitHub**.
**Org:** alias `QuickDeal` (Developer Edition).

## Readiness verdict

**Not 100% complete.** All buildable code and configuration is implemented and verified by real runs, including the A6 Cancel flow in the UI. 39 genuine screenshots are captured. What remains needs the trainee or IT:
- the Agentforce prompt
- a second org for the A12 deploy (no sandbox is possible in Developer Edition)
- the live Part B CLI run (blocked by endpoint security)
- the A2 CSV and result files
- the GitHub push

Estimate: Part A is about 95% evidenced and Part B about 90%. The tasks are listed below.

---

## Part A completion matrix

| Req | Marks | Implemented | Verified by real run | Evidence | Remaining |
|---|---|---|---|---|---|
| A1 Data model | 5 | Yes (trainee) | Yes: ORD-1001 134,000 / 2 items; cascade delete 2→0 (rolled back) | Part_A/A1_A2_checks.txt; `docs/Part_A_Written_Items.md` §A1; A1_* screenshots | — |
| A2 Data load | 3 | Yes (trainee) | Yes: 4/6/6/11, 66 units, 484,500 / 403,550 | Part_A/A1_A2_checks.txt | Add the 4 CSVs + success/error files to the repo |
| A3 Formulas, VRs | 5 | Yes | Yes: 6 cases | Part_A/A3_validation_results.txt; A3_* screenshots (UI error shown) | — |
| A4 Security | 5 | Yes | Yes: permissions/FLS/sharing (live) + 5 behavioural tests | Part_A/A4_*.txt; Testing/A4_A8_A11_apex_tests_2026-12-21.txt | Login-as screenshots (optional; covered by tests); permission set, role, sharing screenshots captured |
| A5 Layouts, RTs | 2 | Yes | Yes: picklists per record type | Part_A/A5_record_type_picklists.txt; A5_* screenshots (New Bulk/Standard forms) | — |
| A6 Flows, approval | 6 | Yes | Follow-up tasks + approve/reject: yes. Cancel Order flow: **yes, in the UI** (blank reason rejected; cancelled; restored) | Part_A/A6_flow_approval_results.txt; Part_A/A6_cancel_flow_ui_run.txt; A6_* screenshots | Agentforce prompt |
| A7 Trigger | 6 | Yes | Yes: 4 scenarios | Part_A/A7_trigger_scenarios.txt | — |
| A8 Tests | 5 | Yes | Yes: 15/15 methods (incl. 5 security tests), trigger 100% / handler 98% | Testing/*.txt | — |
| A9 SOQL/SOSL/GraphQL | 2 | Yes | Yes | Part_A/A9_query_results.txt; written items §A9; A9_DevConsole_* screenshots | — |
| A10 Reports, dashboard, Sales Cloud | 4 | Yes | Yes | Part_A/A10_*.txt; A10_* screenshots | — |
| A11 Lightning page + LWC | 3 | Yes | Controller yes (100%); page checked visually (ORD-1001/1002/1004) | Part_A/A11_controller_check.txt; A11_* screenshots | — |
| A12 Deployment + AI log | 4 | Yes | Check-only: PlayArena 10/10 and QuickDeal 83/83 + 10/10. **Real deploy: not done** | Deployment/*.txt; written items §A12 | Second org (D11) + real deploy; Agentforce row; GitHub push |

## Part B completion matrix

| Req | Marks | Implemented | Verified by real run | Evidence | Remaining |
|---|---|---|---|---|---|
| B1 Requirements, ER, architecture, SDLC | 4 | Yes | Reviewed | `quickdeal-orders/docs/01-04` | — |
| B2 Normalisation, constraints | 6 | Yes | Yes: 5 constraint messages | docs/05; Part_B/B2_B4_B6_B8_demo_output.txt | — |
| B3 SQL, view, index | 10 | Yes | Yes: Q1-Q8 match; index plan shown | docs/06; Part_B/B3_query_results.txt | — |
| B4 OOP | 8 | Yes | Yes: all 8 samples | docs/07; demo output | — |
| B5 Menu, logic | 6 | Yes | S1-S11 pass in the integration test; **live CLI: blocked** (`--init` cannot read `.sql`, also in `.venv`) | tests/test_quickdeal.py; quickdeal-orders `docs/evidence/screenshots/B5_Init_PermissionError.png`; runbook `docs/13_s1_s11_runbook.md` | Live S1-S11 run + B5_S* screenshots |
| B6 Transactions, logging | 6 | Yes | Yes: samples 1-5, INFO/WARN/ERROR | docs/08; Part_B/demo_app.log | Real `samples/app.log` |
| B7 Testing, debugging | 5 | Yes | Yes: 29/29 (also in `.venv`) | docs/09, docs/10; Testing/B7_*.txt; quickdeal-orders `docs/evidence/screenshots/` (B2-B8, 9 terminal shots) | — |
| B8 Security | 3 | Yes | Yes: injection, salted hashes, RBAC | docs/11; demo output | — |
| B9 Git, JSON, REST | 2 | Yes | Local git yes (branch merged); report.json values asserted in test | docs/12; `git log` | GitHub push; real `samples/report.json` |

---

## Implementation summary
- **Part A:** custom objects Product__c, Order__c, Order_Item__c (plus fields on Account); 4 formulas; 3 validation rules; security model (profile, 3 permission sets, 2 permission set groups with muting, OWD Private, sharing rule, manual share); 2 record types, 2 layouts, compact layout; 3 flows plus an approval process; trigger, handler and custom exception; 3 test classes; 4 SOQL + 1 SOSL; 5 reports and a dynamic dashboard; Apex controller + LWC + Lightning page with Dynamic Forms; manifest. Details: `docs/PART_A_SUMMARY.txt`.
- **Part B:** three-tier Python app (`main.py` → `service.py`/`models.py` → `repository.py` → SQLite); PBKDF2 hashing; parameterised SQL; BEGIN IMMEDIATE/ROLLBACK shipping; logging; JSON export; 29 tests. Details: `quickdeal-orders/docs/PART_B_SUMMARY.md`.

## Evidence index (`submission/evidence/`)
- **Part_A:** A1_A2_checks, A6_cancel_flow_ui_run, A3_validation_results, A4_access_verification, A4_sharing_rule_check, A5_record_type_picklists, A6_flow_approval_results, A7_trigger_scenarios, A9_query_results, A10_report_results, A10_sales_cloud, A11_controller_check
- **Part_B:** B2_B4_B6_B8_demo_output, B3_query_results, demo_app.log
- **Testing:** A4_A8_A11_apex_tests_2026-12-21, A8_apex_tests_first_run, B7_unittest_2026-12-21, B7_unittest_first_run
- **Deployment:** A12_validation_PlayArena, A12_validation_QuickDeal_recheck
- **Screenshots:** 39 PNGs captured from the live org (headless Edge); `Screenshots/README.md` lists coverage and gaps.

Tracking: `PROJECT_AUDIT_BEFORE_EXECUTION.md`, `PROJECT_PROGRESS.md`, `PROJECT_DECISIONS.md`, `PROJECT_TEST_RESULTS.md`.

## Known limitations
1. A1 field names differ from the PDF: `Order_Reference__c`, `Stock_Quantity__c`, and `Discount_Percent__c` is Percent (D2). Behaviour and values match.
2. The org currency shows USD; the amounts are the INR values (D10).
3. The 6 seed orders have no record type assigned. The record types apply to new orders.
4. The Product column can't be added to the Order Items related list (Salesforce restriction). Product names appear in the LWC table instead.
5. Sharing-rule visibility can't be asserted inside an Apex test; it is proven with live data (D7).
6. `QuickDealSecurityTest` is specific to the QuickDeal org and is not in the manifest (D6).
7. Part B is Python + SQLite, the PDF default (D1).
8. Part B debugging log entry 1 (syntax error) comes from Part A Apex, and the exact message was not kept.
9. Autonumbers ORD-1007 and up were used by rolled-back test scripts, so the next real order will be numbered higher than ORD-1007.
10. In A9_DevConsole_3 the Developer Console shows the two-level lookup to Account as "[object Object]". The text evidence has the account names.

---

## Outstanding manual tasks (in this order)

**1. A12 second org (your choice; nothing has been created).** QuickDeal is a Developer Edition org, so it cannot have sandboxes (D11). Pick one:
- **(Recommended) New free Developer Edition org:** sign up at developer.salesforce.com/signup with a new username, verify the email, then run `sf org login web -a QuickDealTarget` and log in.
- **Scratch org:** QuickDeal Setup > Dev Hub > Enable (this cannot be undone), then `sf org create scratch -v QuickDeal -a QuickDealTarget -f config/project-scratch-def.json`.

Then tell Claude. Claude will run the following and save the real output to `submission/evidence/Deployment/A12_deploy_QuickDealTarget.txt`:
```
sf project deploy start -o QuickDealTarget -x manifest/package.xml -l RunSpecifiedTests -t OrderTriggerTest -t OrderSummaryControllerTest
```
Do not use PlayArena.

**2. A6/A12 Agentforce.** In QuickDeal Setup, open Agentforce for Admins (Einstein setup assistant) and ask it to draft, for example, the `Days_Open__c` formula. Paste the real prompt, the output and your review into the last row of `docs/Part_A_Written_Items.md` §A12.

**3. A2 files.** Copy your Accounts, Products, Orders and OrderItems CSVs, plus the 4 success files and 4 error files, into `QuickDeal/data/`. Commit them only if they hold synthetic data only.

**4. Part B live run.** Either raise the IT ticket (text in `quickdeal-orders/docs/PART_B_SUMMARY.md` §5) or use GitHub Codespaces (§7 there; needs task 5 first). Then:
- `py main.py --init`, then S1 to S11
- copy `app.log` and `report.json` into `quickdeal-orders/samples/`
- commit

**5. GitHub (only after you confirm).** Create two empty repos, then in each:
```
git remote add origin <url>
git push -u origin main
```
For `quickdeal-orders`, also run `git push origin feature/discount-policy`.

**6. Optional: login-as screenshots for A4** (Setup > Users > Login next to Meera, Karthik or Ravi). They are already covered by `QuickDealSecurityTest`.

**7. Demo rehearsal (10 min).** Show A3, A6 (Cancel on ORD-1005, then restore; Submit ORD-1001 and approve as Karthik), A7 (ship ORD-1002) and A11. Then Part B S1 to S11 + `py -m unittest -v`.
