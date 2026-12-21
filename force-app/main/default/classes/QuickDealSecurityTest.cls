/**
 * A4 behavioural security checks. Runs as the real org users (Meera, Karthik, Ravi)
 * with USER_MODE DML/SOQL, so object permissions, field-level security and sharing
 * are enforced exactly as in the UI. Test data only; nothing in the org is changed.
 */
@isTest
private class QuickDealSecurityTest {

    static User user(String firstName, String lastName) {
        return [SELECT Id FROM User WHERE FirstName = :firstName AND LastName = :lastName AND IsActive = true LIMIT 1];
    }
    static User meera()   { return user('Meera', 'Nair'); }
    static User karthik() { return user('Karthik', 'Kumar'); }
    static User ravi()    { return user('Ravi', 'Shankar'); }

    @TestSetup
    static void setup() {
        Account acc = new Account(Name = 'Security Test Account');
        insert acc;
        Id meeraId = meera().Id;
        insert new List<Order__c>{
            new Order__c(Order_Reference__c = 'SEC-SUBMITTED', Account__c = acc.Id, Order_Date__c = Date.today(),
                         Status__c = 'Draft', Discount_Percent__c = 5, OwnerId = meeraId),
            new Order__c(Order_Reference__c = 'SEC-APPROVED', Account__c = acc.Id, Order_Date__c = Date.today(),
                         Status__c = 'Approved', Discount_Percent__c = 0, OwnerId = meeraId),
            new Order__c(Order_Reference__c = 'SEC-MANUAL', Account__c = acc.Id, Order_Date__c = Date.today(),
                         Status__c = 'Draft', Discount_Percent__c = 0, OwnerId = meeraId)
        };
    }

    static Order__c byRef(String ref) {
        return [SELECT Id, Discount_Percent__c FROM Order__c WHERE Order_Reference__c = :ref];
    }

    /** Meera opens her own order and tries to edit Discount %: field is read-only. */
    @isTest
    static void meera_cannotEditDiscount() {
        Order__c o = byRef('SEC-SUBMITTED');
        Boolean blocked = false;
        System.runAs(meera()) {
            try {
                Database.SaveResult r = Database.update(new Order__c(Id = o.Id, Discount_Percent__c = 8), false, AccessLevel.USER_MODE);
                blocked = !r.isSuccess();
            } catch (Exception e) {
                blocked = true;
            }
        }
        System.assert(blocked, 'Meera (Sales Team) must not be able to edit Discount %');
        System.assertEquals(5, byRef('SEC-SUBMITTED').Discount_Percent__c, 'Discount % must be unchanged');
    }

    /** Meera can still edit other fields of her own order (Order_Entry grants Edit). */
    @isTest
    static void meera_canEditOwnOrderOtherFields() {
        Order__c o = byRef('SEC-SUBMITTED');
        Database.SaveResult r;
        System.runAs(meera()) {
            r = Database.update(new Order__c(Id = o.Id, Bulk_Notes__c = 'edited by Meera'), false, AccessLevel.USER_MODE);
        }
        System.assert(r.isSuccess(), 'Meera should be able to edit her own order: ' + r.getErrors());
    }

    /** Meera looks for Delete on her own order: Delete is muted in Sales_Team. */
    @isTest
    static void meera_cannotDeleteOwnOrder() {
        Order__c o = byRef('SEC-SUBMITTED');
        Boolean blocked = false;
        System.runAs(meera()) {
            try {
                Database.DeleteResult r = Database.delete(o.Id, false, AccessLevel.USER_MODE);
                blocked = !r.isSuccess();
            } catch (Exception e) {
                blocked = true;
            }
        }
        System.assert(blocked, 'Delete on Order must be muted for Meera');
        System.assertEquals(1, [SELECT COUNT() FROM Order__c WHERE Id = :o.Id], 'Order must still exist');
    }

    /** Karthik opens Meera's order and sets Discount % to 12: record saves. */
    @isTest
    static void karthik_canSetDiscount12OnMeerasOrder() {
        Order__c o = byRef('SEC-SUBMITTED');
        Database.SaveResult r;
        System.runAs(karthik()) {
            r = Database.update(new Order__c(Id = o.Id, Discount_Percent__c = 12), false, AccessLevel.USER_MODE);
        }
        System.assert(r.isSuccess(), 'Karthik should save Discount 12 on Meera\'s order: ' + r.getErrors());
        System.assertEquals(12, byRef('SEC-SUBMITTED').Discount_Percent__c, 'Discount % should now be 12');
    }

    /** Ravi sees a manually shared order read-only and does not see an unshared order. */
    @isTest
    static void ravi_manualShare_readOnly_noOtherAccess() {
        Order__c manual = byRef('SEC-MANUAL');
        insert new Order__Share(ParentId = manual.Id, UserOrGroupId = ravi().Id, AccessLevel = 'Read', RowCause = Schema.Order__Share.RowCause.Manual);

        Set<String> visible = new Set<String>();
        Boolean editBlocked = false;
        System.runAs(ravi()) {
            for (Order__c o : [SELECT Order_Reference__c FROM Order__c WHERE Order_Reference__c LIKE 'SEC-%' WITH USER_MODE]) {
                visible.add(o.Order_Reference__c);
            }
            try {
                Database.SaveResult r = Database.update(new Order__c(Id = manual.Id, Bulk_Notes__c = 'x'), false, AccessLevel.USER_MODE);
                editBlocked = !r.isSuccess();
            } catch (Exception e) {
                editBlocked = true;
            }
        }
        // Criteria-based sharing rules are not calculated inside this Apex test context (first run
        // showed Ravi seeing only SEC-MANUAL), so the Approved-order rule is verified against live
        // data instead: evidence/A4_sharing_rule_check.txt (Warehouse Team share, RowCause Rule).
        System.assert(visible.contains('SEC-MANUAL'), 'Ravi should see the manually shared order. Visible: ' + visible);
        System.assert(!visible.contains('SEC-SUBMITTED'), 'Ravi must not see an unshared Draft order. Visible: ' + visible);
        System.assert(editBlocked, 'Ravi must have read-only access to the shared order');
    }
}
