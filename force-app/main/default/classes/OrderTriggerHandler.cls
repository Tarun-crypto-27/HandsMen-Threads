public without sharing class OrderTriggerHandler {
    public static void validateOrderQuantity(List<HandsMen_Order__c> rows) {
        for (HandsMen_Order__c o : rows) {
            Decimal q = o.Quantity__c;
            if (o.Status__c == 'Confirmed' && (q == null || q <= 500))
                o.Quantity__c.addError('For Status "Confirmed", Quantity must be more than 500.');
            else if (o.Status__c == 'Pending' && (q == null || q <= 200))
                o.Quantity__c.addError('For Status "Pending", Quantity must be more than 200.');
            else if (o.Status__c == 'Rejection' && (q == null || q != 0))
                o.Quantity__c.addError('For Status "Rejection", Quantity must be 0.');
        }
    }
    public static void prepare(List<HandsMen_Order__c> rows, Map<Id,HandsMen_Order__c> oldMap) {
        validateOrderQuantity(rows);
        Set<Id> products = new Set<Id>(), customers = new Set<Id>();
        for (HandsMen_Order__c o : rows) {
            if (o.Product__c != null) products.add(o.Product__c);
            if (o.Customer__c != null) customers.add(o.Customer__c);
        }
        Map<Id,HandsMen_Product__c> catalog = new Map<Id,HandsMen_Product__c>(
            [SELECT Id,Price__c FROM HandsMen_Product__c WHERE Id IN :products FOR UPDATE]);
        Map<Id,HandsMen_Customer__c> buyers = new Map<Id,HandsMen_Customer__c>(
            [SELECT Id,Email__c,Total_Purchases__c FROM HandsMen_Customer__c WHERE Id IN :customers FOR UPDATE]);
        Map<Id,List<Inventory__c>> inventory = new Map<Id,List<Inventory__c>>();
        for (Inventory__c inv : [SELECT Id,HandsMen_Product__c,Stock_Quantity__c FROM Inventory__c WHERE HandsMen_Product__c IN :products FOR UPDATE]) {
            if (!inventory.containsKey(inv.HandsMen_Product__c)) inventory.put(inv.HandsMen_Product__c,new List<Inventory__c>());
            inventory.get(inv.HandsMen_Product__c).add(inv);
        }
        Map<Id,Inventory__c> deductions = new Map<Id,Inventory__c>();
        Map<Id,HandsMen_Customer__c> changedBuyers = new Map<Id,HandsMen_Customer__c>();
        for (HandsMen_Order__c o : rows) {
            HandsMen_Order__c old = oldMap == null ? null : oldMap.get(o.Id);
            // Do not trust a caller-supplied processing flag.
            o.Processed__c = old != null && old.Processed__c;
            if (o.Processed__c) {
                if (o.Status__c != old.Status__c || o.Quantity__c != old.Quantity__c ||
                    o.Product__c != old.Product__c || o.Customer__c != old.Customer__c)
                    o.addError('Processed confirmed orders cannot be changed. Contact an administrator for corrections.');
                o.Total_Amount__c = old.Total_Amount__c;
                o.Customer_Email__c = old.Customer_Email__c;
                continue;
            }
            if (o.hasErrors()) continue;
            if (o.Status__c == 'Rejection') {
                o.Total_Amount__c = 0;
                continue;
            }
            if (!catalog.containsKey(o.Product__c) || !buyers.containsKey(o.Customer__c)) {
                o.addError('Select a customer and product.');
                continue;
            }
            HandsMen_Product__c product = catalog.get(o.Product__c);
            HandsMen_Customer__c buyer = buyers.get(o.Customer__c);
            o.Customer_Email__c = buyer.Email__c;
            o.Total_Amount__c = o.Quantity__c * product.Price__c;
            if (o.Status__c != 'Confirmed') continue;
            List<Inventory__c> bins = inventory.get(o.Product__c);
            Decimal available = 0;
            if (bins != null) for (Inventory__c bin : bins) available += bin.Stock_Quantity__c == null ? 0 : bin.Stock_Quantity__c;
            if (available < o.Quantity__c) {
                o.Quantity__c.addError('Insufficient inventory to confirm this order.');
                continue;
            }
            Decimal remaining = o.Quantity__c;
            for (Inventory__c bin : bins) {
                if (remaining <= 0) break;
                Decimal take = Math.min(remaining, bin.Stock_Quantity__c);
                if (take > 0) {
                    bin.Stock_Quantity__c -= take;
                    remaining -= take;
                    deductions.put(bin.Id,bin);
                }
            }
            buyer.Total_Purchases__c = (buyer.Total_Purchases__c == null ? 0 : buyer.Total_Purchases__c) + o.Total_Amount__c;
            changedBuyers.put(buyer.Id,buyer);
            o.Processed__c = true;
        }
        if (!deductions.isEmpty()) update deductions.values();
        if (!changedBuyers.isEmpty()) update changedBuyers.values();
    }
    public static void protectDelete(List<HandsMen_Order__c> rows) {
        for (HandsMen_Order__c o : rows) if (o.Processed__c)
            o.addError('Processed confirmed orders cannot be deleted.');
    }
}
