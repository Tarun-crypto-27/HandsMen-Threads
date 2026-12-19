trigger OrderTrigger on HandsMen_Order__c (before insert, before update, before delete) {
    if (Trigger.isDelete) OrderTriggerHandler.protectDelete(Trigger.old);
    else OrderTriggerHandler.prepare(Trigger.new, Trigger.isInsert ? null : Trigger.oldMap);
}
