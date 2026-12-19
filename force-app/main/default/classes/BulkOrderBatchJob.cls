global without sharing class BulkOrderBatchJob implements Database.Batchable<SObject>, Schedulable {
    global Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([SELECT Id FROM HandsMen_Order__c WHERE Status__c='Confirmed' AND Processed__c=false]);
    }
    global void execute(Database.BatchableContext bc,List<SObject> scope) {
        Set<Id> ids = new Set<Id>();
        for (SObject row : scope) ids.add(row.Id);
        List<HandsMen_Order__c> pending = [SELECT Id,Status__c,Quantity__c,Product__c,Customer__c,Processed__c FROM HandsMen_Order__c WHERE Id IN :ids AND Status__c='Confirmed' AND Processed__c=false FOR UPDATE];
        // Uses the same order trigger; already processed orders are never charged again.
        if (!pending.isEmpty()) update pending;
    }
    global void finish(Database.BatchableContext bc) { System.debug('Bulk Order Reconciliation Completed'); }
    global void execute(SchedulableContext sc) { Database.executeBatch(new BulkOrderBatchJob(),100); }
}
