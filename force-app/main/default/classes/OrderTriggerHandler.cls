/**
 * Business logic for Order__c triggers.
 *
 * R6 - Stock reduces only when an order is Shipped. Shipping is all-or-nothing:
 * if any item of an order lacks stock, no stock changes for that order.
 *
 * Governor limits: 2 SOQL queries and at most 1 DML statement per batch (up to 200 orders),
 * no SOQL/DML inside loops. A running stock map lets several orders in the same save
 * compete correctly for the same product.
 */
public with sharing class OrderTriggerHandler {

    public static final String STATUS_SHIPPED = 'Shipped';

    public static void handleShipped(List<Order__c> newList, Map<Id, Order__c> oldMap) {
        // 1. Only orders whose status changed to Shipped
        List<Order__c> shipped = new List<Order__c>();
        for (Order__c o : newList) {
            Order__c old = oldMap == null ? null : oldMap.get(o.Id);
            if (o.Status__c == STATUS_SHIPPED && (old == null || old.Status__c != STATUS_SHIPPED)) {
                shipped.add(o);
            }
        }
        if (shipped.isEmpty()) {
            return;
        }

        // 2. SOQL 1: the items of those orders, grouped by order
        Map<Id, List<Order_Item__c>> itemsByOrder = new Map<Id, List<Order_Item__c>>();
        Set<Id> productIds = new Set<Id>();
        for (Order_Item__c item : [
            SELECT Id, Order__c, Product__c, Quantity__c
            FROM Order_Item__c
            WHERE Order__c IN :shipped
        ]) {
            if (!itemsByOrder.containsKey(item.Order__c)) {
                itemsByOrder.put(item.Order__c, new List<Order_Item__c>());
            }
            itemsByOrder.get(item.Order__c).add(item);
            productIds.add(item.Product__c);
        }

        // 3. SOQL 2: current stock, locked so concurrent shipments cannot oversell
        Map<Id, Product__c> products = new Map<Id, Product__c>([
            SELECT Id, Name, Stock_Quantity__c
            FROM Product__c
            WHERE Id IN :productIds
            FOR UPDATE
        ]);
        Map<Id, Decimal> runningStock = new Map<Id, Decimal>();
        for (Product__c p : products.values()) {
            runningStock.put(p.Id, p.Stock_Quantity__c == null ? 0 : p.Stock_Quantity__c);
        }

        // 4. Check each order completely before deducting anything for it (all-or-nothing)
        Set<Id> changedProducts = new Set<Id>();
        for (Order__c o : shipped) {
            List<Order_Item__c> items = itemsByOrder.get(o.Id);
            if (items == null) {
                continue;
            }
            try {
                Map<Id, Decimal> requested = new Map<Id, Decimal>();
                for (Order_Item__c item : items) {
                    Decimal qty = item.Quantity__c == null ? 0 : item.Quantity__c;
                    Decimal soFar = requested.containsKey(item.Product__c) ? requested.get(item.Product__c) : 0;
                    requested.put(item.Product__c, soFar + qty);
                }
                for (Id productId : requested.keySet()) {
                    Decimal available = runningStock.get(productId);
                    if (requested.get(productId) > available) {
                        throw InsufficientStockException.create(
                            products.get(productId).Name, available, requested.get(productId));
                    }
                }
                for (Id productId : requested.keySet()) {
                    runningStock.put(productId, runningStock.get(productId) - requested.get(productId));
                    changedProducts.add(productId);
                }
            } catch (InsufficientStockException e) {
                o.addError(e.getMessage());
                System.debug(LoggingLevel.ERROR, 'Ship failed for order ' + o.Name + ' (' + o.Id + '): ' + e.getMessage());
            }
        }

        // 5. DML 1: one update for all products whose stock changed
        if (!changedProducts.isEmpty()) {
            List<Product__c> toUpdate = new List<Product__c>();
            for (Id productId : changedProducts) {
                toUpdate.add(new Product__c(Id = productId, Stock_Quantity__c = runningStock.get(productId)));
            }
            update toUpdate;
        }
    }
}
