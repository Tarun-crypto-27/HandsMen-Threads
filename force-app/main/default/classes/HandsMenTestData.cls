@IsTest
public class HandsMenTestData {
    public static HandsMen_Customer__c customer(Decimal purchases) {
        HandsMen_Customer__c c = new HandsMen_Customer__c(Name='Test Customer',FirstName__c='Test',LastName__c='Customer',Email__c='handsmen.test@gmail.com',Total_Purchases__c=purchases);
        insert c;
        return c;
    }
    public static HandsMen_Product__c product(Decimal stock) {
        HandsMen_Product__c p=new HandsMen_Product__c(Name='Test T-Shirt',SKU__c='TEST-'+String.valueOf(stock),Price__c=2);
        insert p;
        insert new Inventory__c(HandsMen_Product__c=p.Id,Warehouse__c='Main',Stock_Quantity__c=stock);
        return p;
    }
}
