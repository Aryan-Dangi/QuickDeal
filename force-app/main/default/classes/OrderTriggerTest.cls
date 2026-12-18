/**
 * Tests for OrderTrigger / OrderTriggerHandler (R6 shipping rule) and the R3 discount validation rule.
 */
@isTest
private class OrderTriggerTest {

    private static final String MSG_LAPTOP_40_50 =
        'Insufficient stock for Laptop Pro 14. Available: 40, Requested: 50';

    @TestSetup
    static void setup() {
        Account acc = new Account(Name = 'Apex Solutions', Customer_Code__c = 'C001', Industry = 'IT Services');
        insert acc;

        List<Product__c> products = new List<Product__c>{
            new Product__c(Name = 'Mechanical Keyboard', Product_Code__c = 'P003', Category__c = 'Accessories',
                           Unit_Price__c = 3500, Stock_Quantity__c = 120, Active__c = true),
            new Product__c(Name = 'Wireless Mouse', Product_Code__c = 'P002', Category__c = 'Accessories',
                           Unit_Price__c = 800, Stock_Quantity__c = 200, Active__c = true)
        };
        insert products;

        Order__c order = new Order__c(Order_Reference__c = 'TEST-1002', Account__c = acc.Id,
                                      Order_Date__c = Date.today(), Status__c = 'Draft', Discount_Percent__c = 0);
        insert order;
        insert new List<Order_Item__c>{
            new Order_Item__c(Order__c = order.Id, Product__c = products[0].Id, Quantity__c = 10, Unit_Price__c = 3500),
            new Order_Item__c(Order__c = order.Id, Product__c = products[1].Id, Quantity__c = 10, Unit_Price__c = 800)
        };
    }

    // ---------- helpers ----------
    private static Decimal stockOf(String code) {
        return [SELECT Stock_Quantity__c FROM Product__c WHERE Product_Code__c = :code].Stock_Quantity__c;
    }

    private static Order__c sampleOrder() {
        return [SELECT Id, Name FROM Order__c WHERE Order_Reference__c = 'TEST-1002'];
    }

    private static Order__c newOrder(String ref, Id productId, Decimal qty) {
        Order__c o = new Order__c(Order_Reference__c = ref,
                                  Account__c = [SELECT Id FROM Account WHERE Customer_Code__c = 'C001'].Id,
                                  Order_Date__c = Date.today(), Status__c = 'Draft', Discount_Percent__c = 0);
        insert o;
        insert new Order_Item__c(Order__c = o.Id, Product__c = productId, Quantity__c = qty, Unit_Price__c = 1);
        return o;
    }

    // ---------- tests ----------
    @isTest
    static void shipOrder_reducesStock() {
        Order__c order = sampleOrder();

        Test.startTest();
        update new Order__c(Id = order.Id, Status__c = 'Shipped');
        Test.stopTest();

        System.assertEquals(110, stockOf('P003'), 'P003 should drop from 120 to 110 after shipping 10 units');
        System.assertEquals(190, stockOf('P002'), 'P002 should drop from 200 to 190 after shipping 10 units');
    }

    @isTest
    static void shipOrder_insufficientStock_blocked() {
        Product__c laptop = new Product__c(Name = 'Laptop Pro 14', Product_Code__c = 'P001', Category__c = 'Computers',
                                           Unit_Price__c = 65000, Stock_Quantity__c = 40, Active__c = true);
        insert laptop;
        Order__c order = newOrder('TEST-1008', laptop.Id, 50);

        Test.startTest();
        Database.SaveResult result = Database.update(new Order__c(Id = order.Id, Status__c = 'Shipped'), false);
        Test.stopTest();

        System.assert(!result.isSuccess(), 'Shipping 50 laptops with only 40 in stock must fail');
        System.assertEquals(MSG_LAPTOP_40_50, result.getErrors()[0].getMessage(),
            'Error message should name the product, the available stock and the requested quantity');
        System.assertEquals(40, stockOf('P001'), 'Stock must stay at 40 when shipping fails');
        System.assertEquals('Draft', [SELECT Status__c FROM Order__c WHERE Id = :order.Id].Status__c,
            'Order status must not change when shipping fails');
    }

    @isTest
    static void shipOrder_insufficientStock_isAllOrNothing() {
        // P003 has enough stock, P001 does not: P003 must not be reduced either (R6 all-or-nothing)
        Product__c laptop = new Product__c(Name = 'Laptop Pro 14', Product_Code__c = 'P001', Category__c = 'Computers',
                                           Unit_Price__c = 65000, Stock_Quantity__c = 40, Active__c = true);
        insert laptop;
        Order__c order = newOrder('TEST-1008B', laptop.Id, 50);
        insert new Order_Item__c(Order__c = order.Id, Quantity__c = 3, Unit_Price__c = 3500,
                                 Product__c = [SELECT Id FROM Product__c WHERE Product_Code__c = 'P003'].Id);

        Test.startTest();
        Database.SaveResult result = Database.update(new Order__c(Id = order.Id, Status__c = 'Shipped'), false);
        Test.stopTest();

        System.assert(!result.isSuccess(), 'Order must not be saved when one item lacks stock');
        System.assertEquals(120, stockOf('P003'), 'P003 must remain 120: no partial deduction for a failed order');
        System.assertEquals(40, stockOf('P001'), 'P001 must remain 40');
    }

    @isTest
    static void shipOrders_competeForSameStock_partialSuccess() {
        Product__c laptop = new Product__c(Name = 'Laptop Pro 14', Product_Code__c = 'P001', Category__c = 'Computers',
                                           Unit_Price__c = 65000, Stock_Quantity__c = 40, Active__c = true);
        insert laptop;
        Order__c orderA = newOrder('TEST-A', laptop.Id, 25);
        Order__c orderB = newOrder('TEST-B', laptop.Id, 25);

        Test.startTest();
        List<Database.SaveResult> results = Database.update(new List<Order__c>{
            new Order__c(Id = orderA.Id, Status__c = 'Shipped'),
            new Order__c(Id = orderB.Id, Status__c = 'Shipped')
        }, false);
        Test.stopTest();

        System.assert(results[0].isSuccess(), 'First order should ship');
        System.assert(!results[1].isSuccess(), 'Second order should fail: only 15 left');
        System.assertEquals('Insufficient stock for Laptop Pro 14. Available: 15, Requested: 25',
            results[1].getErrors()[0].getMessage(), 'Second order must see the stock left after the first order');
        System.assertEquals(15, stockOf('P001'), 'Only the first order should be deducted (40 - 25 = 15)');
    }

    @isTest
    static void shipOrders_bulk200() {
        Product__c bulkProduct = new Product__c(Name = 'Bulk Test Product', Product_Code__c = 'PBULK',
                                                Category__c = 'Accessories', Unit_Price__c = 100,
                                                Stock_Quantity__c = 1000, Active__c = true);
        insert bulkProduct;
        Id accId = [SELECT Id FROM Account WHERE Customer_Code__c = 'C001'].Id;

        List<Order__c> orders = new List<Order__c>();
        for (Integer i = 0; i < 200; i++) {
            orders.add(new Order__c(Order_Reference__c = 'BULK-' + i, Account__c = accId,
                                    Order_Date__c = Date.today(), Status__c = 'Draft', Discount_Percent__c = 0));
        }
        insert orders;
        List<Order_Item__c> items = new List<Order_Item__c>();
        for (Order__c o : orders) {
            items.add(new Order_Item__c(Order__c = o.Id, Product__c = bulkProduct.Id, Quantity__c = 1, Unit_Price__c = 100));
        }
        insert items;
        for (Order__c o : orders) {
            o.Status__c = 'Shipped';
        }

        Test.startTest();
        update orders;
        Integer queries = Limits.getQueries();
        Integer dml = Limits.getDmlStatements();
        Test.stopTest();

        System.assertEquals(800, stockOf('PBULK'), '200 orders x 1 unit should reduce stock from 1000 to 800');
        System.assert(queries <= 2, 'Handler must use at most 2 SOQL queries for 200 orders, used ' + queries);
        System.assert(dml <= 2, 'Expected the order update plus at most 1 product DML, got ' + dml);
    }

    @isTest
    static void nonShipStatus_noStockChange() {
        Order__c order = sampleOrder();

        Test.startTest();
        update new Order__c(Id = order.Id, Status__c = 'Submitted');
        Test.stopTest();

        System.assertEquals(120, stockOf('P003'), 'P003 must not change when the order is only Submitted');
        System.assertEquals(200, stockOf('P002'), 'P002 must not change when the order is only Submitted');
    }

    @isTest
    static void alreadyShipped_noDoubleDeduction() {
        Order__c order = sampleOrder();
        update new Order__c(Id = order.Id, Status__c = 'Shipped');

        Test.startTest();
        update new Order__c(Id = order.Id, Bulk_Notes__c = 'Edited after shipping');
        Test.stopTest();

        System.assertEquals(110, stockOf('P003'), 'Editing a shipped order must not deduct stock again');
    }

    @isTest
    static void discountValidation_blocksAbove30() {
        Order__c order = new Order__c(Order_Reference__c = 'TEST-DISC',
                                      Account__c = [SELECT Id FROM Account WHERE Customer_Code__c = 'C001'].Id,
                                      Order_Date__c = Date.today(), Status__c = 'Draft', Discount_Percent__c = 35);
        String message;

        Test.startTest();
        try {
            insert order;
        } catch (DmlException e) {
            message = e.getDmlMessage(0);
        }
        Test.stopTest();

        System.assertEquals('Discount must be between 0 and 30 percent.', message,
            'Insert with a 35% discount must be blocked by the Discount_Range validation rule');
    }
}
