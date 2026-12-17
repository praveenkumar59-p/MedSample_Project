public class MyInventoryController{
    public class LotInfo{
        @AuraEnabled public Id id;
        @AuraEnabled public String lotNumber;
        @AuraEnabled public String productName;
        @AuraEnabled public Decimal quantity;
        @AuraEnabled public Date expiryDate;
        @AuraEnabled public String status;
        @AuraEnabled public Boolean expiringSoon;
        @AuraEnabled public Boolean lowStock;
    }

    @AuraEnabled(cacheable=true)
    public static List<LotInfo> getMyLots(){

        //Settings se din aur low stock level
        Sample_Setting__mdt setting = Sample_Setting__mdt.getInstance('Default');
        Date warningDate = Date.today().addDays(Integer.valueOf(setting.Expiry_Warning_Days__c));

        List<LotInfo> result = new List<LotInfo>();
        for (Rep_Inventory__c lot : [SELECT Id, Lot_Number__c, Quantity_On_Hand__c, Expiry_Date__c, Status__c, Sample_Product__r.Name FROM Rep_Inventory__c WHERE Rep__c = :UserInfo.getUserId() ORDER BY Expiry_Date__c LIMIT 200]){
            LotInfo info = new LotInfo();
            info.id = lot.Id;
            info.lotNumber = lot.Lot_Number__c;
            info.productName = lot.Sample_Product__r.Name;
            info.quantity = lot.Quantity_On_Hand__c;
            info.expiryDate = lot.Expiry_Date__c;
            info.status = lot.Status__c;
            info.expiringSoon = lot.Expiry_Date__c != null && lot.Expiry_Date__c >= Date.today() && lot.Expiry_Date__c <= warningDate;
            info.lowStock = lot.Quantity_On_Hand__c < setting.Low_Stock_Level__c;
            result.add(info);
        }
        return result;
    }
}
