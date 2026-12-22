# QuickDeal – Part A written items (drafts)

## A1 note – cascade delete and Lookup vs Master-Detail
- Deleting an **Order__c** deletes all its Order_Item__c records (Order__c is the primary master-detail parent).
- Deleting a **Product__c** also deletes every Order_Item__c that references it (Product__c is the secondary master-detail parent), which would silently change past order totals; in practice products are deactivated (Active__c = false), not deleted.
- **Account__c** is a Lookup, not Master-Detail: orders need their own owner and Private sharing (A4), and an Account deletion must not wipe order history. A Master-Detail would make orders inherit the Account's owner/sharing and cascade-delete with it.

## A6 migration note – Workflow Rules / Process Builder to Flow
Salesforce no longer allows new Workflow Rules or Process Builder processes, and support for them ended on 31 Dec 2025; existing ones still run and can be viewed and updated, but all new automation belongs in Flow.
The legacy rule **Order Shipped** (Status = Shipped → field update Shipped Date = today, email alert to the customer) becomes one **record-triggered flow** on Order__c: entry condition Status = Shipped, "only when a record is updated to meet the condition".
The field update moves to a **fast field update (before-save)** or an Update Records element setting Shipped Date = TODAY(); the email alert is reused through a **Send Email Alert** action in an after-save path.
A Process Builder **scheduled action** (e.g. follow up 3 days after shipping) becomes a **scheduled path** on the same flow ("3 days after Shipped Date"), so time-based logic lives next to the immediate logic.
The **Migrate to Flow** tool (Setup → Migrate to Flow) converts a Workflow Rule or Process Builder process into a draft flow; use it for simple rules to get a tested starting point, then review, test in a sandbox, activate the flow and deactivate the old rule. Complex processes with many criteria are usually better redesigned (and consolidated per object) rather than converted one-to-one.

## A9 – when to choose GraphQL over SOQL/SOSL
Choose the **GraphQL API** when a client (LWC, mobile or external app) needs several related objects in one round trip, shaped to exactly the fields it needs, with pagination and FLS/sharing enforced by the UI API layer.
Use **SOQL** for precise queries on known objects and relationships, especially inside Apex.
Use **SOSL** for text search across many objects and fields at once (e.g. "Nova" across Account names).

## A12 – Change Sets vs VS Code/CLI vs Copado
- **Change Sets**: point-and-click, only between connected orgs of the same production (sandbox → prod); no version control, no rollback, components re-selected by hand each time; fine for small admin changes.
- **VS Code + Salesforce CLI**: metadata as source in Git (this project), repeatable `sf project deploy start/validate` to any authorised org (sandbox, Dev Edition, prod), test execution and validation-only deploys; scriptable in CI, but the team owns the process and tooling.
- **Copado**: a DevOps platform on top of Git: **user stories** bundle the metadata for one change, **promotions** move stories through a **pipeline** (Dev → QA → UAT → Prod) with approvals, quality gates, back-promotion and audit trail; best for teams and regulated release management. (Copado was not used here – no trainer access.)

## A12 – Deployment record
- **Source:** SFDX project `force-app/main/default`, manifest `manifest/package.xml`. The Account object definition is excluded so the target org's Account settings are not overwritten; `Account.Customer_Code__c` is included.
- **Validation runs** (check-only, no changes made):
  - 2026-12-17 to a second Developer Edition org (`PlayArena`): succeeded, 10/10 tests (`evidence/A12_validation_PlayArena.txt`). That org belongs to another project, so no real deploy was made there.
  - 2026-12-22 against `QuickDeal`: succeeded, 83/83 components, 10/10 tests. Coverage: OrderTrigger 100%, OrderTriggerHandler 98%, InsufficientStockException 100%, OrderSummaryController 100%. Evidence: `evidence/A12_validation_QuickDeal_2026-12-22.txt`; screenshot `A12_Validation_Detail.png`.
- **Real deploy to a second org: done 2026-12-22.** QuickDeal is a Developer Edition org and cannot create sandboxes, so a new free Developer Edition org was authorised as `QuickDealTarget`.
  - Validated first (check-only 0Affj00000egKo5CAE: 83/83, 10/10).
  - Then `sf project deploy start -o QuickDealTarget -x manifest/package.xml -l RunSpecifiedTests -t OrderTriggerTest -t OrderSummaryControllerTest`.
  - Deploy ID 0Affj00000egQezCAE: **Succeeded, 83/83 components, 10/10 tests**. Coverage: trigger 100%, handler 98%, controller 100%, exception 100%.
  - A first attempt stayed in the Salesforce queue as Pending and never started, so it was cancelled; nothing was applied.
  - Evidence: `submission/evidence/Deployment/A12_deploy_QuickDealTarget.txt`; screenshots A12_Deploy_Second_Org_CLI.png, A12_Target_Deployment_Status.png, A12_Target_Deploy_Detail.png, A12_Target_Org_Deployed_Metadata.png.
- **Not deployed (data, not metadata):** users (A4), the manual share, seed data and Sales Cloud records. These were created with local helper scripts that are not published in the repository.

## A12 – AI-assisted development log
Full log with prompts, outputs and reviews: `docs/A12_AI_Prompt_Log.md`.

| ADLC stage | Tool | Prompt (summary) | What the AI produced | How it was checked / improved |
|---|---|---|---|---|
| Plan | Claude Code (VS Code) | Audit the SFDX project and `QuickDeal` org against the assessment before changing anything; don't recreate A1/A2; don't confuse standard Order/Product2 with Order__c/Product__c. | Retrieved metadata, record counts and control totals; list of naming differences (Order_Reference__c, Stock_Quantity__c, Discount_Percent__c is Percent). | Control totals compared with Section 2 (6 / 11 / 66 / 484,500 / 403,550) – all matched; kept existing names instead of renaming. |
| Design / Build | Claude Code | Build A4 security: minimum-access profile, permission sets, muting PSGs, OWD Private, sharing rule, users. | Metadata + user-creation script. | Ran `UserRecordAccess`/FieldPermissions verification: found the Metadata-API profile had been cloned from Standard Platform User (Edit on Discount %, CRUD on Account) – rebuilt it as true minimum access and re-verified (Meera Discount read-only, no Delete). Found user insert failing on CRM Content licence – disabled that flag. |
| Build | Claude Code | Bulkified after-update handler for R6: ≤2 SOQL, 1 DML, running stock map, all-or-nothing per order, custom exception message format. | OrderTrigger, OrderTriggerHandler, InsufficientStockException. | Ran the 4 A7 scenarios against live data inside savepoints (rolled back): 110/190, Laptop 40/50 error with P003 unchanged, ORD-A ok / ORD-B 15/25 under partial success, no change on Submitted. |
| Test | Claude Code | OrderTriggerTest with @TestSetup and the 5 required methods, meaningful assertions, ≥90% coverage. | 9 test methods incl. all-or-nothing, partial-success, no double deduction; Limits assertions in the 200-order test. | All pass; coverage trigger 100%, handler 98%. |
| Deploy | Claude Code | Validate deployment of the whole project to the second org with tests. | Manifest + validation deploy. | Validation failed: OrderSummaryController (WITH USER_MODE) had no FLS in a fresh org because A1 field access had been granted only via UI. Fixed by source-tracking Admin field permissions; re-validation succeeded 10/10. |
| Build (Formula) | Agentforce / Einstein Formula Assistant (org formula editor, Days_Open__c) | `/* Return the number of whole days from Order Date (Order_Date__c, a Date field) until today. Return blank if Order Date is blank. */`, then **Fix Formula** | `IF (ISBLANK (Order_Date__c), NULL, TODAY () - Order_Date__c)` | Check Syntax: no errors. Redundant, because the field treats blanks as blanks, so `TODAY() - Order_Date__c` already returns blank. Kept the existing formula; not saved. Screenshots `A6_A12_Agentforce_*.png`. |
