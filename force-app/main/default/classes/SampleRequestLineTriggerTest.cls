@isTest
private class SampleRequestLineTriggerTest{

    //Positive: limit ke andar line save ho jaye
    @isTest
    static void underLimitSaves(){
        Contact hcp = TestDataFactory.createHcp();
        Sample_Product__c prod = TestDataFactory.createProduct(10, 10);
        Rep_Inventory__c lot = TestDataFactory.createLot(prod.Id, 100);

        Sample_Request__c r1 = TestDataFactory.createRequest(hcp.Id, 'Draft');
        TestDataFactory.createLine(r1.Id, prod.Id, lot.Id, 6);
        r1.Status__c = 'Approved';
        update r1;

        Sample_Request__c r2 = TestDataFactory.createRequest(hcp.Id, 'Draft');
        Sample_Request_Line__c line = TestDataFactory.createLine(r2.Id, prod.Id, lot.Id, 4);

        System.assertNotEquals(null, line.Id, '6 + 4 = 10 limit ke andar hai, save hona chahiye');
    }

    //Negative: limit cross ho to error aaye
    @isTest
    static void overLimitBlocked(){
        Contact hcp = TestDataFactory.createHcp();
        Sample_Product__c prod = TestDataFactory.createProduct(10, 10);
        Rep_Inventory__c lot = TestDataFactory.createLot(prod.Id, 100);

        Sample_Request__c r1 = TestDataFactory.createRequest(hcp.Id, 'Draft');
        TestDataFactory.createLine(r1.Id, prod.Id, lot.Id, 6);
        r1.Status__c = 'Approved';
        update r1;

        Sample_Request__c r2 = TestDataFactory.createRequest(hcp.Id, 'Draft');
        Boolean blocked = false;
        try {
            TestDataFactory.createLine(r2.Id, prod.Id, lot.Id, 6);
        } catch (DmlException e){
            blocked = true;
            System.assert(e.getMessage().contains('Annual limit exceeded'), 'Error message galat hai');
        }
        System.assert(blocked, '6 + 6 = 12 limit se zyada hai, block hona chahiye');
    }

    //Bulk: 150 lines ek saath, limit 100, to 100 save ho aur 50 fail ho
    @isTest
    static void bulkLines(){
        Contact hcp = TestDataFactory.createHcp();
        Sample_Product__c prod = TestDataFactory.createProduct(100, 10);
        Rep_Inventory__c lot = TestDataFactory.createLot(prod.Id, 1000);
        Sample_Request__c r = TestDataFactory.createRequest(hcp.Id, 'Draft');

        List<Sample_Request_Line__c> lines = new List<Sample_Request_Line__c>();
        for (Integer i = 0; i < 150; i++){
            lines.add(TestDataFactory.buildLine(r.Id, prod.Id, lot.Id, 1));
        }

        System.Test.startTest();
        List<Database.SaveResult> results = Database.insert(lines, false);
        System.Test.stopTest();

        Integer success = 0;
        Integer failed = 0;
        for (Database.SaveResult sr : results){
            if (sr.isSuccess()) success++; else failed++;
        }
        System.assertEquals(100, success, '100 lines save honi chahiye');
        System.assertEquals(50, failed, '50 lines limit ki wajah se fail honi chahiye');
    }
}
