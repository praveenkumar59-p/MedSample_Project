@isTest
private class InventoryDeductionServiceTest{

    //Request ko Delivered karne ka chhota helper
    private static void markDelivered(List<Sample_Request__c> requests){
        for (Sample_Request__c r : requests){
            r.Status__c = 'Delivered';
            r.Delivery_Date__c = Date.today();
            r.Signature_Captured__c = true;
        }
        update requests;
    }

    //Positive: Delivered hone par stock kam ho
    @isTest
    static void deliveryDeductsStock(){
        Contact hcp = TestDataFactory.createHcp();
        Sample_Product__c prod = TestDataFactory.createProduct(100, 100);
        Rep_Inventory__c lot = TestDataFactory.createLot(prod.Id, 50);
        Sample_Request__c req = TestDataFactory.createRequest(hcp.Id, 'Draft');
        TestDataFactory.createLine(req.Id, prod.Id, lot.Id, 4);

        markDelivered(new List<Sample_Request__c>{ req });

        Rep_Inventory__c updated = [SELECT Quantity_On_Hand__c FROM Rep_Inventory__c WHERE Id = :lot.Id];
        System.assertEquals(46, updated.Quantity_On_Hand__c, '50 - 4 = 46 hona chahiye');
    }

    //Negative: stock kam ho to poori delivery rollback
    @isTest
    static void insufficientStockRollsBack(){
        Contact hcp = TestDataFactory.createHcp();
        Sample_Product__c prod = TestDataFactory.createProduct(100, 100);
        Rep_Inventory__c lot = TestDataFactory.createLot(prod.Id, 3);
        Sample_Request__c req = TestDataFactory.createRequest(hcp.Id, 'Draft');
        TestDataFactory.createLine(req.Id, prod.Id, lot.Id, 5);

        Boolean failed = false;
        try {
            markDelivered(new List<Sample_Request__c>{ req });
        } catch (DmlException e) {
            failed = true;
            System.assert(e.getMessage().contains('Delivery failed'), 'Error message galat hai');
        }
        System.assert(failed, 'Stock kam hai, delivery fail honi chahiye');

        Rep_Inventory__c unchanged = [SELECT Quantity_On_Hand__c FROM Rep_Inventory__c WHERE Id = :lot.Id];
        Sample_Request__c reqAfter = [SELECT Status__c FROM Sample_Request__c WHERE Id = :req.Id];
        System.assertEquals(3, unchanged.Quantity_On_Hand__c, 'Stock waisa hi rehna chahiye');
        System.assertEquals('Draft', reqAfter.Status__c, 'Status Draft hi rehna chahiye');
    }

    //Bulk: 20 requests ek saath Delivered
    @isTest
    static void bulkDelivery(){
        Contact hcp = TestDataFactory.createHcp();
        Sample_Product__c prod = TestDataFactory.createProduct(1000, 100);
        Rep_Inventory__c lot = TestDataFactory.createLot(prod.Id, 100);

        List<Sample_Request__c> requests = new List<Sample_Request__c>();
        for (Integer i = 0; i < 20; i++){
            requests.add(new Sample_Request__c(HCP__c = hcp.Id, Rep__c = UserInfo.getUserId(), Status__c = 'Draft'));
        }
        insert requests;

        List<Sample_Request_Line__c> lines = new List<Sample_Request_Line__c>();
        for (Sample_Request__c r : requests){
            lines.add(TestDataFactory.buildLine(r.Id, prod.Id, lot.Id, 1));
        }
        insert lines;

        System.Test.startTest();
		markDelivered(requests);
		System.Test.stopTest();

        Rep_Inventory__c updated = [SELECT Quantity_On_Hand__c FROM Rep_Inventory__c WHERE Id = :lot.Id];
        System.assertEquals(80, updated.Quantity_On_Hand__c, '100 - 20 = 80 hona chahiye');
    }

    //Do requests same lot se zyada maangein to dono rollback
    @isTest
    static void twoRequestsSameLotRollBack(){
        Contact hcp = TestDataFactory.createHcp();
        Sample_Product__c prod = TestDataFactory.createProduct(100, 100);
        Rep_Inventory__c lot = TestDataFactory.createLot(prod.Id, 10);

        Sample_Request__c r1 = TestDataFactory.createRequest(hcp.Id, 'Draft');
        Sample_Request__c r2 = TestDataFactory.createRequest(hcp.Id, 'Draft');
        TestDataFactory.createLine(r1.Id, prod.Id, lot.Id, 6);
        TestDataFactory.createLine(r2.Id, prod.Id, lot.Id, 6);

        Boolean failed = false;
        try {
            markDelivered(new List<Sample_Request__c>{ r1, r2 });
        } catch (DmlException e){
            failed = true;
        }
        System.assert(failed, '6 + 6 = 12 lot ke 10 se zyada hai, fail hona chahiye');

        Rep_Inventory__c unchanged = [SELECT Quantity_On_Hand__c FROM Rep_Inventory__c WHERE Id = :lot.Id];
        System.assertEquals(10, unchanged.Quantity_On_Hand__c, 'Stock waisa hi rehna chahiye');
    }
}
