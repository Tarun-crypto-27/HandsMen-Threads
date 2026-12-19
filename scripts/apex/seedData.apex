// Run with email flows still Draft. Use only test data; one-time seed.
if ([SELECT COUNT() FROM HandsMen_Product__c WHERE SKU__c LIKE 'HM-DEMO-%'] > 0) {
    System.debug('Demo data already exists. No changes made.');
} else {
    HandsMen_Customer__c buyer=new HandsMen_Customer__c(Name='Demo Customer',FirstName__c='Demo',LastName__c='Customer',Email__c='handsmen.demo@gmail.com',Phone__c='9000000000',Total_Purchases__c=0);
    insert buyer;
    HandsMen_Product__c shirt=new HandsMen_Product__c(Name='Cotton T-Shirt',SKU__c='HM-DEMO-TSHIRT',Price__c=2);
    HandsMen_Product__c jacket=new HandsMen_Product__c(Name='Denim Jacket',SKU__c='HM-DEMO-JACKET',Price__c=25);
    insert new List<HandsMen_Product__c>{shirt,jacket};
    insert new List<Inventory__c>{
        new Inventory__c(HandsMen_Product__c=shirt.Id,Warehouse__c='Main Warehouse',Stock_Quantity__c=605),
        new Inventory__c(HandsMen_Product__c=jacket.Id,Warehouse__c='Main Warehouse',Stock_Quantity__c=4)
    };
    insert new HandsMen_Order__c(Customer__c=buyer.Id,Product__c=shirt.Id,Status__c='Pending',Quantity__c=601);
    insert new Marketing_Campaign__c(HandsMen_Customer__c=buyer.Id,Start_Date__c=Date.today(),End_Date__c=Date.today().addDays(30));
    System.debug('Demo data created. Change demo customer email to your own verified Gmail before enabling emails.');
}
