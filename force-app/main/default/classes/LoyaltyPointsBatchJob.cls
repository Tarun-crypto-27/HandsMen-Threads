global without sharing class LoyaltyPointsBatchJob implements Database.Batchable<SObject>, Schedulable {
    global Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([SELECT Id FROM HandsMen_Customer__c]);
    }
    global void execute(Database.BatchableContext bc,List<SObject> scope) {
        Set<Id> ids = new Set<Id>();
        for (SObject row : scope) ids.add(row.Id);
        List<HandsMen_Customer__c> changed = new List<HandsMen_Customer__c>();
        for (HandsMen_Customer__c c : [SELECT Id,Total_Purchases__c,Loyalty_Points__c FROM HandsMen_Customer__c WHERE Id IN :ids FOR UPDATE]) {
            Decimal points = ((c.Total_Purchases__c == null ? 0 : c.Total_Purchases__c)/10).setScale(0,RoundingMode.FLOOR);
            if (c.Loyalty_Points__c != points) {
                c.Loyalty_Points__c = points;
                changed.add(c);
            }
        }
        if (!changed.isEmpty()) update changed;
    }
    global void finish(Database.BatchableContext bc) { System.debug('Loyalty Points Completed'); }
    global void execute(SchedulableContext sc) { Database.executeBatch(new LoyaltyPointsBatchJob(),200); }
}
