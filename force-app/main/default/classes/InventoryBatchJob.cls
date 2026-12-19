global without sharing class InventoryBatchJob implements Database.Batchable<SObject>, Schedulable {
    global Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([SELECT Id FROM HandsMen_Product__c WHERE Stock_Quantity__c < 10]);
    }
    global void execute(Database.BatchableContext bc,List<SObject> scope) {
        Set<Id> ids = new Set<Id>();
        for (SObject row : scope) ids.add(row.Id);
        Map<Id,HandsMen_Product__c> products = new Map<Id,HandsMen_Product__c>(
            [SELECT Id,Stock_Quantity__c FROM HandsMen_Product__c WHERE Id IN :ids FOR UPDATE]);
        Map<Id,Inventory__c> bins = new Map<Id,Inventory__c>();
        for (Inventory__c inv : [SELECT Id,HandsMen_Product__c,Stock_Quantity__c FROM Inventory__c WHERE HandsMen_Product__c IN :ids FOR UPDATE])
            if (!bins.containsKey(inv.HandsMen_Product__c)) bins.put(inv.HandsMen_Product__c,inv);
        List<Inventory__c> restock = new List<Inventory__c>();
        for (HandsMen_Product__c p : products.values()) {
            if (p.Stock_Quantity__c >= 10) continue;
            Inventory__c bin = bins.get(p.Id);
            if (bin == null) bin = new Inventory__c(HandsMen_Product__c=p.Id,Warehouse__c='Main Warehouse',Stock_Quantity__c=0);
            bin.Stock_Quantity__c += 50;
            restock.add(bin);
        }
        if (!restock.isEmpty()) upsert restock;
    }
    global void finish(Database.BatchableContext bc) { System.debug('Inventory Sync Completed'); }
    global void execute(SchedulableContext sc) { Database.executeBatch(new InventoryBatchJob(),200); }
}
