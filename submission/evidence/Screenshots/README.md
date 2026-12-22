# Screenshots: captured evidence and gaps

Captured on 2026-12-21 from org alias `QuickDeal`, in a headless Microsoft Edge driven by Playwright.
- Every image is a real render of the live org. Nothing was edited afterwards.
- Usernames and email addresses on the Users page were masked in the page before capture. No data was changed.
- The session URL came from `sf org open --url-only` at run time and was never saved.

## Captured (63)

| Item | File | What it shows |
|---|---|---|
| A1 | A1_Schema_Builder.png | Account, Product, Order and Order Item with their relationships |
| A1 | A1_Order_Fields.png / A1_Product_Fields.png / A1_Order_Item_Fields.png | Fields & Relationships for each object. Order Item has two master-detail fields (Order, Product) |
| A1/A3/A11 | A1_A3_A11_ORD-1001_Record_Page.png | ORD-1001: Total 134,000, Item Count 2, Net 127,300, High Value, IT Services, Days Open, Order Summary LWC, 2 items |
| A2 | A2_Import_Wizard_Accounts_Mapping.png / A2_Bulk_Job_Accounts_Insert.png | Data Import Wizard: Accounts.csv mapped by name; bulk job 750g800000YEOq7 shows 4 processed, 0 failed (taken by the trainee) |
| A2 | A2_Import_Wizard_Products_Mapping.png / A2_Bulk_Job_Products_Insert.png | Data Import Wizard: Products.csv (Stock_Qty__c mapped to Stock Quantity); bulk job 750g800000YFD30 shows 6 processed, 0 failed (taken by the trainee) |
| A2 | A2_Data_Loader_Orders_Upsert_Mapping.png / A2_Data_Loader_Orders_Success_File.png | Data Loader upsert on Order_Reference__c, Account via Account__r:Customer_Code__c; success file 6 × Item Created (taken by the trainee; org host masked) |
| A2 | A2_Data_Loader_OrderItems_Insert_Mapping.png / A2_Data_Loader_OrderItems_Success_File.png | Data Loader insert, Order__r:Order_Reference__c + Product__r:Product_Code__c; success file 11 × Item Created (taken by the trainee; org host masked) |
| A3 | A3_Order_Validation_Rules.png / A3_Order_Item_Validation_Rules.png | Discount_Range, Cancellation_Reason_Required, Quantity_Greater_Than_Zero (all active) |
| A3 | A3_Discount_Validation_Error.png | Editing ORD-1002 to 35% is blocked: "Discount must be between 0 and 30 percent." (cancelled; record unchanged) |
| A4 | A4_Role_Hierarchy.png | Sales Manager > Sales Rep; Warehouse |
| A4 | A4_Users.png | Meera Nair, Karthik Kumar, Ravi Shankar (usernames masked) |
| A4 | A4_PermSet_Order_Entry_Order.png | Order Entry: Discount Percent read-only. Delete on Order is muted in the Sales Team group (Sales_Team_Muting) |
| A4 | A4_PermSet_Order_Approver_Order.png | Order Approver: Read/Edit; Discount Percent editable |
| A4 | A4_PermSet_Warehouse_Access_Order.png | Warehouse Access: Read only |
| A4 | A4_Permission_Set_Groups.png | Sales Team and Sales Manager Access groups |
| A4 | A4_Sharing_Settings_Order.png | Order OWD Private; rule Status = Approved → Warehouse Team, Read Only |
| A5 | A5_Record_Types.png / A5_Page_Layouts.png / A5_Compact_Layouts.png | Bulk and Standard record types, 2 layouts, Order_Compact as primary |
| A5 | A5_New_Bulk_Order_Layout.png / A5_New_Bulk_Order_Status_Values.png | New Bulk Order: Bulk Handling section; 4 statuses (no Cancelled) |
| A5 | A5_New_Standard_Order_Layout.png / A5_New_Standard_Order_Status_Values.png | New Standard Order: 5 statuses including Cancelled |
| A6 | A6_Flows.png / A6_Approval_Process.png | QuickDeal flows active; Order approval process |
| A6 | A6_Cancel_Order_Blank_Reason.png | Screen flow rejects a blank reason |
| A6 | A6_Cancel_Order_Confirmation.png / A6_ORD-1005_Cancelled_Record.png | "Order ORD-1005 has been cancelled." and the record afterwards. ORD-1005 was restored to Submitted (see `evidence/A6_cancel_flow_ui_run.txt`) |
| A7 | A7_OrderTrigger_Code.png / A7_OrderTriggerHandler_Code.png | OrderTrigger (after update, no logic, 100% covered) and OrderTriggerHandler (2 SOQL, running stock map, addError + LoggingLevel.ERROR, 1 DML) in Setup |
| A7 | A7_Trigger_Live_Ship_and_Insufficient_Stock.png | Live run on the real records inside a savepoint, then rolled back: ORD-1002 ship P003 120→110, P002 200→190; 50 × Laptop blocked "Insufficient stock… Available: 40, Requested: 50", no stock change; non-ship status no change; stock checked afterwards |
| A8 | A8_Apex_Test_Run_Coverage.png | `sf apex run test` OrderTriggerTest + OrderSummaryControllerTest: Passed, 100% pass rate; coverage handler 98%, trigger 100%, exception 100%, controller 100% |
| A8 | A8_Apex_Test_Execution.png / A8_OrderTriggerTest_Class.png | Setup > Application Test Execution: 8/8 OrderTriggerTest methods pass (method list); OrderTriggerTest class with @TestSetup |
| A9 | A9_DevConsole_1..5_*.png | Developer Console Query Editor results for the 4 SOQL queries and the SOSL query |
| A10 | A10_High_Value_Orders_Report.png / A10_Orders_by_Status_Report.png / A10_Industry_by_Status_Report.png | 3 reports (2 High Value orders; 6 orders, $484,500; industry by status matrix) |
| A10 | A10_Sales_Overview_Dashboard.png | Net 403,550; bar chart; 2 High Value orders |
| A10 | A10_Sales_Cloud_Opportunity.png | Zenith Logistics opportunity: $650,000, Prospecting, Laptop Pro 14 x 10 |
| A6/A12 | A6_A12_Agentforce_Formula_Prompt.png / A6_A12_Agentforce_Formula_Result.png / A6_A12_Agentforce_Check_Syntax.png | Einstein Formula Assistant on Days_Open__c: prompt, drafted formula, Check Syntax (no errors). Not saved |
| A12 | A12_Validation_Detail.png | Deployment Status: check-only validation 0Afg800000RBTMc, 83/83 components, 10/10 tests |
| A12 | A12_Deploy_Second_Org_CLI.png | Real `sf project deploy start` to the new Developer Edition org QuickDealTarget: Succeeded, 83/83 components, 10/10 tests (username masked) |
| A12 | A12_Target_Deployment_Status.png / A12_Target_Deploy_Detail.png | QuickDealTarget Setup > Deployment Status: deploy 0Affj00000egQez succeeded (83/83, 10/10); the cancelled first attempt (never started) also shows |
| A12 | A12_Target_Org_Deployed_Metadata.png | SOQL in QuickDealTarget: Order__c, Order_Item__c, Product__c, the 5 Apex classes and OrderTrigger are present |
| A12 | A12_Git_Commit_History.png / A12_SFDX_Project_Structure.png | `git log` with meaningful commit messages; `force-app/main/default` metadata folders |
| A11 | A11_ORD-1002_Record_Page.png / A11_ORD-1004_Record_Page.png | Dynamic Forms: Cancel Reason hidden on ORD-1002 and shown on cancelled ORD-1004; LWC card and table |

## Known limitations

- **A9_DevConsole_3:** the Developer Console shows the two-level lookup `Order__r.Account__r.Name` as "[object Object]". Product and quantity are visible. Full results, including account names, are in `evidence/A9_query_results.txt`.
- **A9 SOSL:** run in the Query Editor (Search Results), not Execute Anonymous.
- **A1_A3_A11_ORD-1001:** the Approval History list was still loading at the bottom of the page.

## Not captured, and why

| Item | Reason | Evidence instead |
|---|---|---|
| A4 login-as views (Meera, Karthik, Ravi) | Not done: login-as changes the session and needs manual UI | `QuickDealSecurityTest` (5/5 as real users), `evidence/A4_sharing_rule_check.txt` |
| A6 live approval submission | Would change the status of assessment records | Approval process metadata + screenshot |
