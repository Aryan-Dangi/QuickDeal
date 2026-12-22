# A2 data files (synthetic assessment data)

| File | Object | Tool | Result |
|---|---|---|---|
| Accounts.csv | Account (4) | Data Import Wizard | Bulk job 750g800000YEOq7: 4 processed, 0 failed |
| Products.csv | Product__c (6) | Data Import Wizard | Bulk job 750g800000YFD30: 6 processed, 0 failed |
| Orders.csv | Order__c (6) | Data Loader, Upsert on Order_Reference__c; Account via Account__r:Customer_Code__c | success121626030047651_Orders_upsert.csv: 6 created |
| OrderItems.csv | Order_Item__c (11) | Data Loader, Insert; Order via Order__r:Order_Reference__c, Product via Product__r:Product_Code__c | success121626030540524_OrderItems_insert.csv: 11 created |

- **Error files:** 0 errors in all four loads, so the error files were empty. The Import Wizard jobs show "Records Failed 0".
- **CSV headers vs field names:** the PDF headers `Order_Ref__c` and `Stock_Qty__c` were mapped to the org's fields `Order_Reference__c` and `Stock_Quantity__c` (A1 naming).
- **Screenshots:** `submission/evidence/Screenshots/A2_*.png`.
