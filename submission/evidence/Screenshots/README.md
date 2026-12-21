# Screenshot shot list (take these yourself; save as PNG in this folder)

Naming: `A<n>_<short_name>.png`. Capture before the live demo changes data (A9/A10 first).

| File | Where | What must be visible |
|---|---|---|
| A1_schema_builder.png | Setup > Schema Builder (Account, Product__c, Order__c, Order_Item__c) | All 4 objects and their relationship lines |
| A1_ord1001_rollups.png | ORD-1001 record | Total Amount 134,000, Item Count 2, related list with 2 items |
| A2_record_counts.png | Orders list view "All" + Products tab | 6 orders, 6 products |
| A3_formulas.png | ORD-1001 Amounts section | Net 127,300, High Value, IT Services, Days Open |
| A3_vr_discount.png | Edit an order, Discount 35, Save | Error "Discount must be between 0 and 30 percent." (Cancel after) |
| A3_vr_cancel.png | Status Cancelled, reason blank, Save | Cancellation reason error (Cancel after) |
| A3_vr_quantity.png | Order item Quantity 0, Save | "Quantity must be greater than zero." (Cancel after) |
| A4_roles_users.png | Setup > Roles; Setup > Users | Hierarchy and 3 users on QuickDeal Minimum Access |
| A4_meera_discount_readonly.png | Login as Meera, open ORD-1002, Edit | Discount % read-only, no Delete button |
| A4_karthik_discount12.png | Login as Karthik, ORD-1002 Discount 12 | Saves (then set back to 0 as admin) |
| A4_ravi_list.png | Login as Ravi, Orders list | Only Approved + ORD-1005; no Edit |
| A4_psg_muting.png | Permission Set Groups > Sales_Team > Muting | Delete on Order muted |
| A4_sharing.png | Sharing Settings | Order OWD Private + Warehouse Team rule |
| A5_bulk_new.png / A5_standard_new.png | New Order with each record type | 4 vs 5 statuses; Bulk Handling section only on Bulk |
| A5_compact.png | Highlights panel | 5 compact fields |
| A6_flows.png | Setup > Flows | 3 QuickDeal flows active |
| A6_approval.png | Setup > Approval Processes > Order | Entry criteria and steps |
| A6_cancel_blank.png / A6_cancel_done.png | Cancel Order button on ORD-1005 | Required-reason error / confirmation text |
| A7_ship_error.png | Ship an order beyond stock (demo) | Insufficient stock message |
| A8_test_coverage.png | Setup > Apex Test Execution or VS Code | All pass, coverage % |
| A9_soql_1..4.png, A9_sosl.png | Developer Console Query Editor / Execute Anonymous | Results matching the PDF |
| A10_reports.png, A10_dashboard.png | QuickDeal Reports / Dashboards | 3 report outputs; dashboard 403,550 |
| A10_sales_cloud.png | Opportunity Zenith Logistics - Laptop Refresh | Amount 650,000, Prospecting |
| A11_ord1001.png, A11_ord1002.png, A11_ord1004.png | Order Record Page | LWC card/table; Cancel Reason hidden/visible |
| A12_deploy_output.png | VS Code terminal | Real deployment output |
| B_cli_S1_S11.png | Terminal running `main.py` | Login, report, ship rollback, export |
| B_unittest.png | Terminal | `Ran 29 tests ... OK` |
