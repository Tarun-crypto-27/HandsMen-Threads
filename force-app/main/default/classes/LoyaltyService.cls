public without sharing class LoyaltyService {
    public static String tier(Decimal amount) {
        if (amount == null) amount = 0;
        if (amount > 1000) return 'Gold';
        if (amount >= 500) return 'Silver';
        return 'Bronze';
    }
    public static void updateStatus(List<HandsMen_Customer__c> customers,Map<Id,HandsMen_Customer__c> oldMap) {
        for (HandsMen_Customer__c c : customers) {
            if (oldMap == null || c.Total_Purchases__c != oldMap.get(c.Id).Total_Purchases__c)
                c.Loyalty_Status__c = tier(c.Total_Purchases__c);
        }
    }
}
