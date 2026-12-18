/**
 * Order__c trigger. No business logic here: delegates to OrderTriggerHandler.
 */
trigger OrderTrigger on Order__c (after update) {
    OrderTriggerHandler.handleShipped(Trigger.new, Trigger.oldMap);
}
