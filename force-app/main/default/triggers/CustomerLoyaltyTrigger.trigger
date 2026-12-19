trigger CustomerLoyaltyTrigger on HandsMen_Customer__c (before insert,before update) {
    LoyaltyService.updateStatus(Trigger.new,Trigger.isInsert ? null : Trigger.oldMap);
}
