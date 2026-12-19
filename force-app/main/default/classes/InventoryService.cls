public without sharing class InventoryService {
    public static void synchronize(List<Inventory__c> newRows,List<Inventory__c> oldRows) {
        Set<Id> products = new Set<Id>();
        if (newRows != null) for (Inventory__c inv : newRows) products.add(inv.HandsMen_Product__c);
        if (oldRows != null) for (Inventory__c inv : oldRows) products.add(inv.HandsMen_Product__c);
        if (products.isEmpty()) return;
        List<HandsMen_Product__c> updates = [SELECT Id,Stock_Quantity__c FROM HandsMen_Product__c WHERE Id IN :products FOR UPDATE];
        Map<Id,Decimal> totals = new Map<Id,Decimal>();
        for (AggregateResult ar : [SELECT HandsMen_Product__c productId,SUM(Stock_Quantity__c) qty FROM Inventory__c WHERE HandsMen_Product__c IN :products GROUP BY HandsMen_Product__c])
            totals.put((Id)ar.get('productId'),(Decimal)ar.get('qty'));
        List<HandsMen_Product__c> changed = new List<HandsMen_Product__c>();
        for (HandsMen_Product__c product : updates) {
            Decimal qty = totals.containsKey(product.Id) ? totals.get(product.Id) : 0;
            if (product.Stock_Quantity__c != qty) {
                product.Stock_Quantity__c = qty;
                changed.add(product);
            }
        }
        if (!changed.isEmpty()) update changed;
    }
}
