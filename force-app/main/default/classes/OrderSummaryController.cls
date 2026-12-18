/**
 * Apex controller for the orderSummary LWC (A11).
 * Returns the order's item count, gross, discount, net amount, priority and its items.
 */
public with sharing class OrderSummaryController {

    public class ItemRow {
        @AuraEnabled public Id id;
        @AuraEnabled public String productName;
        @AuraEnabled public Decimal quantity;
        @AuraEnabled public Decimal unitPrice;
        @AuraEnabled public Decimal lineTotal;
    }

    public class OrderSummary {
        @AuraEnabled public Id orderId;
        @AuraEnabled public String orderName;
        @AuraEnabled public String status;
        @AuraEnabled public Integer itemCount;
        @AuraEnabled public Decimal gross;
        @AuraEnabled public Decimal discount;
        @AuraEnabled public Decimal net;
        @AuraEnabled public String priority;
        @AuraEnabled public List<ItemRow> items;
    }

    @AuraEnabled(cacheable=true)
    public static OrderSummary getSummary(Id orderId) {
        List<Order__c> orders = [
            SELECT Id, Name, Status__c, Item_Count__c, Total_Amount__c, Discount_Percent__c,
                   Net_Amount__c, Priority_Label__c,
                   (SELECT Id, Product__r.Name, Quantity__c, Unit_Price__c, Line_Total__c
                    FROM Order_Items__r ORDER BY Product__r.Product_Code__c)
            FROM Order__c
            WHERE Id = :orderId
            WITH USER_MODE
        ];
        if (orders.isEmpty()) {
            throw new AuraHandledException('Order not found or you do not have access to it.');
        }
        Order__c o = orders[0];

        OrderSummary s = new OrderSummary();
        s.orderId = o.Id;
        s.orderName = o.Name;
        s.status = o.Status__c;
        s.itemCount = o.Item_Count__c == null ? 0 : o.Item_Count__c.intValue();
        s.gross = o.Total_Amount__c == null ? 0 : o.Total_Amount__c;
        s.discount = o.Discount_Percent__c == null ? 0 : o.Discount_Percent__c;
        s.net = o.Net_Amount__c == null ? 0 : o.Net_Amount__c;
        s.priority = o.Priority_Label__c;
        s.items = new List<ItemRow>();
        for (Order_Item__c item : o.Order_Items__r) {
            ItemRow row = new ItemRow();
            row.id = item.Id;
            row.productName = item.Product__r.Name;
            row.quantity = item.Quantity__c;
            row.unitPrice = item.Unit_Price__c;
            row.lineTotal = item.Line_Total__c;
            s.items.add(row);
        }
        return s;
    }
}
