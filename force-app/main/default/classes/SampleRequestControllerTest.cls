@isTest
private class SampleRequestControllerTest{

    //Product ID se uska allowance dhundne ka helper
    private static SampleRequestController.Allowance find(List<SampleRequestController.Allowance> list1, Id productId){
        for (SampleRequestController.Allowance a : list1){
            if (a.productId == productId){
                return a;
            }
        }
        return null;
    }

    //Approved units gine jayein
    @isTest
    static void approvedUnitsCounted(){
        Contact hcp = TestDataFactory.createHcp();
        Sample_Product__c prod = TestDataFactory.createProduct(10, 10);
        Rep_Inventory__c lot = TestDataFactory.createLot(prod.Id, 100);
        Sample_Request__c req = TestDataFactory.createRequest(hcp.Id, 'Draft');
        TestDataFactory.createLine(req.Id, prod.Id, lot.Id, 6);
        req.Status__c = 'Approved';
        update req;

        SampleRequestController.Allowance a = find(SampleRequestController.getAllowances(hcp.Id), prod.Id);

        System.assertEquals(10, a.annualLimit);
        System.assertEquals(6, a.used, '6 units Approved hain');
        System.assertEquals(4, a.remaining, '10 - 6 = 4 bachna chahiye');
    }

    //Delivered units gine jayein
    @isTest
    static void deliveredUnitsCounted(){
        Contact hcp = TestDataFactory.createHcp();
        Sample_Product__c prod = TestDataFactory.createProduct(20, 20);
        Rep_Inventory__c lot = TestDataFactory.createLot(prod.Id, 100);
        Sample_Request__c req = TestDataFactory.createRequest(hcp.Id, 'Draft');
        TestDataFactory.createLine(req.Id, prod.Id, lot.Id, 5);
        req.Status__c = 'Delivered';
        req.Delivery_Date__c = Date.today();
        req.Signature_Captured__c = true;
        update req;

        SampleRequestController.Allowance a = find(SampleRequestController.getAllowances(hcp.Id), prod.Id);

        System.assertEquals(5, a.used, '5 units Delivered hain');
        System.assertEquals(15, a.remaining, '20 - 5 = 15 bachna chahiye');
    }

    //Draft request ke units nahi ginne chahiye
    @isTest
    static void draftUnitsNotCounted(){
        Contact hcp = TestDataFactory.createHcp();
        Sample_Product__c prod = TestDataFactory.createProduct(10, 10);
        Rep_Inventory__c lot = TestDataFactory.createLot(prod.Id, 100);
        Sample_Request__c req = TestDataFactory.createRequest(hcp.Id, 'Draft');
        TestDataFactory.createLine(req.Id, prod.Id, lot.Id, 3);

        SampleRequestController.Allowance a = find(SampleRequestController.getAllowances(hcp.Id), prod.Id);

        System.assertEquals(0, a.used, 'Draft ke units nahi ginne chahiye');
        System.assertEquals(10, a.remaining);
    }

    //Inactive product list me nahi aana chahiye
    @isTest
    static void inactiveProductNotListed(){
        Contact hcp = TestDataFactory.createHcp();
        Sample_Product__c prod = TestDataFactory.createProduct(10, 10);
        prod.Is_Active__c = false;
        update prod;

        System.assertEquals(null, find(SampleRequestController.getAllowances(hcp.Id), prod.Id), 'Inactive product nahi dikhna chahiye');
    }
}