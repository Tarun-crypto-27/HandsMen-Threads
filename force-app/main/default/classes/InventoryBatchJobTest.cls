@IsTest
private class InventoryBatchJobTest {
    @IsTest static void restocksOnlyLow() {
        HandsMen_Product__c low=HandsMenTestData.product(4);
        HandsMen_Product__c high=HandsMenTestData.product(10);
        HandsMen_Product__c empty=new HandsMen_Product__c(Name='Empty',Price__c=10);
        insert empty;
        Test.startTest();
        Database.executeBatch(new InventoryBatchJob(),200);
        Test.stopTest();
        System.assertEquals(54,[SELECT Stock_Quantity__c FROM HandsMen_Product__c WHERE Id=:low.Id].Stock_Quantity__c);
        System.assertEquals(10,[SELECT Stock_Quantity__c FROM HandsMen_Product__c WHERE Id=:high.Id].Stock_Quantity__c);
        System.assertEquals(50,[SELECT Stock_Quantity__c FROM HandsMen_Product__c WHERE Id=:empty.Id].Stock_Quantity__c);
    }
    @IsTest static void syncDeleteRestore() {
        HandsMen_Product__c p=HandsMenTestData.product(6);
        Inventory__c inv=[SELECT Id FROM Inventory__c WHERE HandsMen_Product__c=:p.Id];
        delete inv;
        System.assertEquals(0,[SELECT Stock_Quantity__c FROM HandsMen_Product__c WHERE Id=:p.Id].Stock_Quantity__c);
        undelete inv;
        System.assertEquals(6,[SELECT Stock_Quantity__c FROM HandsMen_Product__c WHERE Id=:p.Id].Stock_Quantity__c);
    }
    @IsTest static void scheduleJob() {
        Test.startTest();
        String id=System.schedule('HM test inventory','0 0 2 * * ?',new InventoryBatchJob());
        System.assertNotEquals(null,id);
        Test.stopTest();
    }
}
