@isTest
private class OrderSummaryControllerTest {

    @TestSetup
    static void setup() {
        Account acc = new Account(Name = 'Apex Solutions', Customer_Code__c = 'C001', Industry = 'IT Services');
        insert acc;
        List<Product__c> products = new List<Product__c>{
            new Product__c(Name = 'Laptop Pro 14', Product_Code__c = 'P001', Category__c = 'Computers', Unit_Price__c = 65000, Stock_Quantity__c = 40),
            new Product__c(Name = 'Wireless Mouse', Product_Code__c = 'P002', Category__c = 'Accessories', Unit_Price__c = 800, Stock_Quantity__c = 200)
        };
        insert products;
        Order__c o = new Order__c(Order_Reference__c = 'TEST-1001', Account__c = acc.Id, Order_Date__c = Date.today(),
                                  Status__c = 'Draft', Discount_Percent__c = 5);
        insert o;
        insert new List<Order_Item__c>{
            new Order_Item__c(Order__c = o.Id, Product__c = products[0].Id, Quantity__c = 2, Unit_Price__c = 65000),
            new Order_Item__c(Order__c = o.Id, Product__c = products[1].Id, Quantity__c = 5, Unit_Price__c = 800)
        };
    }

    @isTest
    static void getSummary_returnsTotalsAndItems() {
        Id orderId = [SELECT Id FROM Order__c WHERE Order_Reference__c = 'TEST-1001'].Id;

        Test.startTest();
        OrderSummaryController.OrderSummary s = OrderSummaryController.getSummary(orderId);
        Test.stopTest();

        System.assertEquals(2, s.itemCount, 'Order has 2 items');
        System.assertEquals(134000, s.gross, 'Gross = 2 x 65,000 + 5 x 800');
        System.assertEquals(5, s.discount, 'Discount is 5%');
        System.assertEquals(127300, s.net, 'Net = 134,000 x 0.95');
        System.assertEquals('High Value', s.priority, 'Net >= 100,000 is High Value');
        System.assertEquals(2, s.items.size(), 'Two item rows returned');
        System.assertEquals('Laptop Pro 14', s.items[0].productName, 'Items sorted by product code');
        System.assertEquals(130000, s.items[0].lineTotal, 'Laptop line total = 2 x 65,000');
    }

    @isTest
    static void getSummary_unknownOrder_throws() {
        Id orderId = [SELECT Id FROM Order__c WHERE Order_Reference__c = 'TEST-1001'].Id;
        delete [SELECT Id FROM Order__c WHERE Id = :orderId];
        Boolean thrown = false;

        Test.startTest();
        try {
            OrderSummaryController.getSummary(orderId);
        } catch (AuraHandledException e) {
            thrown = true;
        }
        Test.stopTest();

        System.assert(thrown, 'A missing order must raise an AuraHandledException');
    }
}
