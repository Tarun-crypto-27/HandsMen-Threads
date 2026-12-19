@IsTest
private class OrderTriggerHandlerTest {
    @IsTest static void confirmedOnlyOnce() {
        HandsMen_Customer__c c=HandsMenTestData.customer(0);
        HandsMen_Product__c p=HandsMenTestData.product(605);
        HandsMen_Order__c o=new HandsMen_Order__c(Customer__c=c.Id,Product__c=p.Id,Quantity__c=601,Status__c='Pending');
        insert o;
        Test.startTest();
        o.Status__c='Confirmed';
        update o;
        update o;
        Test.stopTest();
        o=[SELECT Processed__c,Total_Amount__c FROM HandsMen_Order__c WHERE Id=:o.Id];
        System.assertEquals(true,o.Processed__c);
        System.assertEquals(1202,o.Total_Amount__c);
        System.assertEquals(4,[SELECT Stock_Quantity__c FROM HandsMen_Product__c WHERE Id=:p.Id].Stock_Quantity__c);
        c=[SELECT Total_Purchases__c,Loyalty_Status__c FROM HandsMen_Customer__c WHERE Id=:c.Id];
        System.assertEquals(1202,c.Total_Purchases__c);
        System.assertEquals('Gold',c.Loyalty_Status__c);
        o.Quantity__c=602;
        System.assertEquals(false,Database.update(o,false).isSuccess());
        System.assertEquals(false,Database.delete(o,false).isSuccess());
    }
    @IsTest static void statusesAndStock() {
        HandsMen_Customer__c c=HandsMenTestData.customer(0);
        HandsMen_Product__c p=HandsMenTestData.product(501);
        List<HandsMen_Order__c> rows=new List<HandsMen_Order__c>{
            new HandsMen_Order__c(Status__c='Confirmed',Quantity__c=500,Customer__c=c.Id,Product__c=p.Id),
            new HandsMen_Order__c(Status__c='Pending',Quantity__c=200,Customer__c=c.Id,Product__c=p.Id),
            new HandsMen_Order__c(Status__c='Rejection',Quantity__c=1),
            new HandsMen_Order__c(Status__c='Rejection',Quantity__c=0),
            new HandsMen_Order__c(Status__c='Confirmed',Quantity__c=502,Customer__c=c.Id,Product__c=p.Id),
            new HandsMen_Order__c(Status__c='Pending',Quantity__c=201)
        };
        Database.SaveResult[] r=Database.insert(rows,false);
        for (Integer i=0;i<r.size();i++) System.assertEquals(i==3,r[i].isSuccess(),'row '+i);
        System.assertEquals(501,[SELECT Stock_Quantity__c FROM HandsMen_Product__c WHERE Id=:p.Id].Stock_Quantity__c);
    }
    @IsTest static void bulkAndBoundaries() {
        HandsMen_Customer__c c=HandsMenTestData.customer(0);
        HandsMen_Product__c p=HandsMenTestData.product(1200);
        insert new List<HandsMen_Order__c>{
            new HandsMen_Order__c(Customer__c=c.Id,Product__c=p.Id,Quantity__c=550,Status__c='Confirmed'),
            new HandsMen_Order__c(Customer__c=c.Id,Product__c=p.Id,Quantity__c=550,Status__c='Confirmed')
        };
        System.assertEquals(100,[SELECT Stock_Quantity__c FROM HandsMen_Product__c WHERE Id=:p.Id].Stock_Quantity__c);
        System.assertEquals(2200,[SELECT Total_Purchases__c FROM HandsMen_Customer__c WHERE Id=:c.Id].Total_Purchases__c);
        System.assertEquals('Bronze',LoyaltyService.tier(499));
        System.assertEquals('Silver',LoyaltyService.tier(500));
        System.assertEquals('Silver',LoyaltyService.tier(1000));
        System.assertEquals('Gold',LoyaltyService.tier(1001));
    }
}
