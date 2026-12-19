@IsTest
private class BulkOrderBatchJobTest {

    @IsTest
    static void doesNotRepeatConfirmedOrder() {

        HandsMen_Customer__c c =
            HandsMenTestData.customer(0);

        HandsMen_Product__c p =
            HandsMenTestData.product(605);

        HandsMen_Order__c o = new HandsMen_Order__c(
            Customer__c = c.Id,
            Product__c = p.Id,
            Quantity__c = 601,
            Status__c = 'Confirmed'
        );

        insert o;

        Test.startTest();

        BulkOrderBatchJob job = new BulkOrderBatchJob();

        List<SObject> scope = new List<SObject>();
        scope.add(o);

        job.execute(null, scope);

        Database.executeBatch(job, 100);

        Test.stopTest();

        System.assertEquals(
            4,
            [SELECT Stock_Quantity__c
             FROM HandsMen_Product__c
             WHERE Id = :p.Id].Stock_Quantity__c
        );

        System.assertEquals(
            1202,
            [SELECT Total_Purchases__c
             FROM HandsMen_Customer__c
             WHERE Id = :c.Id].Total_Purchases__c
        );
    }

    @IsTest
    static void scheduleJob() {
        Test.startTest();

        System.schedule(
            'HM test bulk',
            '0 0 0 * * ?',
            new BulkOrderBatchJob()
        );

        Test.stopTest();
    }
}