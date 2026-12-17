@isTest
private class SampleRequestBuilderControllerTest{

    private static SampleRequestBuilderController.LineInput makeInput(Id productId, Id lotId, Decimal qty){
        SampleRequestBuilderController.LineInput li = new SampleRequestBuilderController.LineInput();
        li.productId = productId;
        li.lotId = lotId;
        li.quantity = qty;
        return li;
    }

    //Sirf valid lots aayein
    @isTest
    static void onlyValidLotsReturned(){
        Sample_Product__c prod = TestDataFactory.createProduct(100, 100);
        Rep_Inventory__c goodLot = TestDataFactory.createLot(prod.Id, 50);
        Rep_Inventory__c badLot = TestDataFactory.createLot(prod.Id, 50);
        badLot.Status__c = 'Quarantined';
        update badLot;

        List<SampleRequestBuilderController.LotOption> options = SampleRequestBuilderController.getAvailableLots();

        System.assertEquals(1, options.size(), 'Sirf Available lot aana chahiye');
        System.assertEquals(String.valueOf(goodLot.Id), options[0].value);
    }

    //Positive: request aur line ban jaye
    @isTest
    static void submitCreatesRequestAndLines(){
        Contact hcp = TestDataFactory.createHcp();
        Sample_Product__c prod = TestDataFactory.createProduct(100, 100);
        Rep_Inventory__c lot = TestDataFactory.createLot(prod.Id, 100);

        SampleRequestBuilderController.SubmitResult result = SampleRequestBuilderController.submitRequest(hcp.Id, new List<SampleRequestBuilderController.LineInput>{ makeInput(prod.Id, lot.Id, 5) });

        System.assertEquals(true, result.success, 'Submit sahi hona chahiye: ' + result.message);
        System.assertEquals(1, [SELECT COUNT() FROM Sample_Request_Line__c WHERE Sample_Request__c = :result.requestId], 'Ek line banni chahiye');
        String status = [SELECT Status__c FROM Sample_Request__c WHERE Id = :result.requestId].Status__c;
        System.assert(status == 'Submitted' || status == 'Approved', 'Status Submitted ya Approved hona chahiye, mila: ' + status);
    }

    //Negative: annual limit cross, sab rollback
    @isTest
    static void overLimitRollsBackEverything(){
        Contact hcp = TestDataFactory.createHcp();
        Sample_Product__c prod = TestDataFactory.createProduct(5, 100);
        Rep_Inventory__c lot = TestDataFactory.createLot(prod.Id, 100);

        SampleRequestBuilderController.SubmitResult result = SampleRequestBuilderController.submitRequest(hcp.Id, new List<SampleRequestBuilderController.LineInput>{ makeInput(prod.Id, lot.Id, 10) });

        System.assertEquals(false, result.success, 'Limit cross hui, fail hona chahiye');
        System.assert(result.message.contains('Annual limit exceeded'), 'Error galat hai: ' + result.message);
        System.assertEquals(0, [SELECT COUNT() FROM Sample_Request__c], 'Request bhi rollback honi chahiye');
    }

    //Negative: koi line nahi
    @isTest
    static void noLinesFails(){
        Contact hcp = TestDataFactory.createHcp();
        SampleRequestBuilderController.SubmitResult result = SampleRequestBuilderController.submitRequest(hcp.Id, new List<SampleRequestBuilderController.LineInput>());
        System.assertEquals(false, result.success, 'Bina line ke fail hona chahiye');
    }
}
