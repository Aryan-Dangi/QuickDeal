# Project decisions

| ID | Date | Decision | Reason |
|---|---|---|---|
| D1 | 2026-12-21 | **Part B stays Python + SQLite.** Not rebuilt in Java/MySQL. | The PDF's default stack is Python + SQLite. The trainee later confirmed that Part B must stay Python + SQLite. |
| D2 | 2026-12-18 | A1/A2 field names kept as the trainee built them: `Order_Reference__c` (PDF: Order_Ref__c), `Stock_Quantity__c` (PDF: Stock_Qty__c), `Discount_Percent__c` as Percent (PDF: Number(5,2)). | The trainee's instruction was not to change A1/A2. All formulas, Apex and reports use these names. Values and behaviour match the PDF. |
| D3 | 2026-12-18 | A2 is not redone via the CLI. | The PDF requires the Data Import Wizard and Data Loader, and the trainee already did it. |
| D4 | 2026-12-18 | The Part B `--init` PermissionError is not worked around on the laptop. | The likely cause is a centrally managed Kaspersky/SonicWall policy, and bypassing it breaks security policy. The route is an IT exception or GitHub Codespaces. |
| D5 | 2026-12-21 | A real deployment to a second org is not done without the trainee's approval. | PlayArena belongs to another project (sports academy objects). Deploying would add QuickDeal metadata there. A fresh Developer Edition org is the cleaner target. |
| D6 | 2026-12-21 | `QuickDealSecurityTest` is deployed to QuickDeal but **left out of `manifest/package.xml`**. | It needs the real Meera, Karthik and Ravi users, which exist only in QuickDeal. In another org it would fail. |
| D7 | 2026-12-21 | The sharing-rule part of A4 is verified with live data, not in the Apex test. | In the first test run, criteria-based sharing rules were not calculated inside the Apex test. Live proof is in `evidence/A4_sharing_rule_check.txt` (a Warehouse Team share with RowCause Rule). |
| D8 | 2026-12-21 | Evidence is copied into `submission/evidence/{Part_A,Part_B,Testing,Deployment}`, and the originals stay where they are. | Existing docs and summaries point to the original paths. |
| D9 | 2026-12-21 | The org username is masked in evidence files. | Avoids exposing account identifiers. It is not a credential, but it was masked anyway. |
| D10 | 2026-12-18 | Org currency is shown as USD; the values are INR amounts. | It's a Developer Edition default and changing it isn't required. Stated in the docs. |
| D11 | 2026-12-21 | A12 second target: **no sandbox possible.** | QuickDeal is a Developer Edition org. `SandboxInfo` is not supported and the org is not a Dev Hub. Options for the trainee: (a) enable Dev Hub in QuickDeal (irreversible) and use a scratch org; (b) sign up for a free Developer Edition org. Nothing is deployed until an org is authorised and the trainee approves. PlayArena is excluded. |
| D12 | 2026-12-21 | Screenshots were captured from the live org by a headless Edge browser (Playwright). | Genuine renders, not edited. Usernames and emails were masked in the page before capture. Records changed only for the A6 Cancel flow demo, and ORD-1005 was restored (`evidence/A6_cancel_flow_ui_run.txt`). |
| D13 | 2026-12-21 | Part B blocker diagnosis refined: any `.sql` file in any folder is blocked for script-run python; a `.txt` copy is not. | This is an extension-based endpoint rule. Renaming to `.txt` would bypass a managed control, so it was not done (D4 stands). |
| D14 | 2026-12-22 | A12 real deploy target: a new free Developer Edition org, `QuickDealTarget`. | No sandbox is possible (D11) and PlayArena belongs to another project. The PDF accepts "a second org or sandbox". The org was validated first, then deployed: 83/83, 10/10. |
