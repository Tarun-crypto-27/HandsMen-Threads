@IsTest
private class LoyaltyPointsBatchJobTest {
    @IsTest static void pointsComputed() {
        HandsMen_Customer__c c=HandsMenTestData.customer(1234);
        Test.startTest();
        Database.executeBatch(new LoyaltyPointsBatchJob(),200);
        Test.stopTest();
        System.assertEquals(123,[SELECT Loyalty_Points__c FROM HandsMen_Customer__c WHERE Id=:c.Id].Loyalty_Points__c);
    }
    @IsTest static void scheduleJob() {
        Test.startTest();
        System.schedule('HM test loyalty','0 0 0 ? * SUN',new LoyaltyPointsBatchJob());
        Test.stopTest();
    }
}
