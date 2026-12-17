@isTest
private class SampleExpiryBatchTest{

    //Positive: expired lot Quarantined ho, baaki Available rahein
    @isTest
    static void expiredLotQuarantined(){
        Sample_Product__c prod = TestDataFactory.createProduct(100, 100);

        Rep_Inventory__c expired = TestDataFactory.createLot(prod.Id, 20);
        expired.Expiry_Date__c = Date.today().addDays(-5);

        Rep_Inventory__c soon = TestDataFactory.createLot(prod.Id, 20);
        soon.Expiry_Date__c = Date.today().addDays(10);

        Rep_Inventory__c far = TestDataFactory.createLot(prod.Id, 20);
        far.Expiry_Date__c = Date.today().addDays(300);

        update new List<Rep_Inventory__c>{ expired, soon, far };

        Test.startTest();
        Database.executeBatch(new SampleExpiryBatch());
        Test.stopTest();

        System.assertEquals('Quarantined', [SELECT Status__c FROM Rep_Inventory__c WHERE Id = :expired.Id].Status__c, 'Expired lot Quarantined hona chahiye');
        System.assertEquals('Available', [SELECT Status__c FROM Rep_Inventory__c WHERE Id = :soon.Id].Status__c, 'Jaldi expire hone wala lot Available rehna chahiye');
        System.assertEquals('Available', [SELECT Status__c FROM Rep_Inventory__c WHERE Id = :far.Id].Status__c, 'Door ki expiry wala lot Available rehna chahiye');
    }

    //Bulk: 100 expired lots ek saath
    @isTest
    static void bulkExpiredLots(){
        Sample_Product__c prod = TestDataFactory.createProduct(100, 100);

        List<Rep_Inventory__c> lots = new List<Rep_Inventory__c>();
        for (Integer i = 0; i < 100; i++){
            lots.add(new Rep_Inventory__c(
                Rep__c = UserInfo.getUserId(),
                Lot_Number__c = 'BULK' + i,
                Quantity_On_Hand__c = 10,
                Expiry_Date__c = Date.today().addDays(-1),
                Status__c = 'Available',
                Sample_Product__c = prod.Id));
        }
        insert lots;

        Test.startTest();
        Database.executeBatch(new SampleExpiryBatch());
        Test.stopTest();

        Integer count = [SELECT COUNT() FROM Rep_Inventory__c WHERE Status__c = 'Quarantined'];
        System.assertEquals(100, count, '100 lots Quarantined hone chahiye');
    }

    //Schedule: nightly job ban sake
    @isTest
    static void scheduleWorks(){
        String cron = '0 0 1 * * ?';
        Test.startTest();
        Id jobId = System.schedule('Test Expiry Schedule', cron, new SampleExpiryBatch());
        Test.stopTest();

        CronTrigger ct = [SELECT CronExpression FROM CronTrigger WHERE Id = :jobId];
        System.assertEquals(cron, ct.CronExpression, 'Schedule sahi banna chahiye');
    }
}