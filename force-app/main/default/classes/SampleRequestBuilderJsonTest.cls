@isTest
private class SampleRequestBuilderJsonTest{

    //Text (JSON) se request ban jaye
    @isTest
    static void jsonSubmitWorks(){
        Contact hcp = TestDataFactory.createHcp();
        Sample_Product__c prod = TestDataFactory.createProduct(100, 100);
        Rep_Inventory__c lot = TestDataFactory.createLot(prod.Id, 100);

        String linesJson = '[{"productId":"' + prod.Id + '","lotId":"' + lot.Id + '","quantity":5}]';
        SampleRequestBuilderController.SubmitResult result = SampleRequestBuilderController.submitRequestJson(hcp.Id, linesJson);
        System.assertEquals(true, result.success, 'Submit sahi hona chahiye: ' + result.message);
        System.assertEquals(1, [SELECT COUNT() FROM Sample_Request_Line__c WHERE Sample_Request__c = :result.requestId]);
    }

    //Galat text aaye to saaf message mile
    @isTest
    static void badJsonFails(){
        Contact hcp = TestDataFactory.createHcp();
        SampleRequestBuilderController.SubmitResult result = SampleRequestBuilderController.submitRequestJson(hcp.Id, 'ye json nahi hai');
        System.assertEquals(false, result.success, 'Galat data par fail hona chahiye');
    }
}
