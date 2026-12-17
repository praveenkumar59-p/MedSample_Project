@isTest
private class MyInventoryControllerTest{

    @isTest
    static void returnsMyLotsWithFlags(){
        Sample_Product__c prod = TestDataFactory.createProduct(100, 100);

        // Lot 1: stock kam (low stock)
        Rep_Inventory__c lowLot = TestDataFactory.createLot(prod.Id, 2);

        // Lot 2: jaldi expire hone wala
        Rep_Inventory__c soonLot = TestDataFactory.createLot(prod.Id, 100);
        soonLot.Expiry_Date__c = Date.today().addDays(5);
        update soonLot;

        List<MyInventoryController.LotInfo> result = MyInventoryController.getMyLots();

        System.assertEquals(2, result.size(), 'Dono lots aane chahiye');
        for (MyInventoryController.LotInfo info : result){
            if (info.id == lowLot.Id){
                System.assertEquals(true, info.lowStock, 'Low stock flag true hona chahiye');
            }
            if (info.id == soonLot.Id){
                System.assertEquals(true, info.expiringSoon, 'Expiring soon flag true hona chahiye');
                System.assertEquals(false, info.lowStock, 'Is lot me stock kaafi hai');
            }
        }
    }
}