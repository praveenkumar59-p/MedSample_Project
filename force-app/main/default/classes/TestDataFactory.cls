@isTest
public class TestDataFactory{

    //HCP doctor (valid licence ke saath)
    public static Contact createHcp(){
        Contact c = new Contact(LastName = 'Doctor', RecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('HCP').getRecordTypeId(), License_Number__c = 'LIC' + String.valueOf(Crypto.getRandomInteger()), License_Expiry__c = Date.today().addDays(365));
        insert c;
        return c;
    }

    //Active product
    public static Sample_Product__c createProduct(Decimal annualLimit, Decimal maxUnits){
        Sample_Product__c p = new Sample_Product__c(Name = 'Test Product', Product_Code__c = 'P' + String.valueOf(Crypto.getRandomInteger()), Strength__c = '10mg', Is_Active__c = true, Max_Units_Per_Request__c = maxUnits, Annual_Limit_Per_HCP__c = annualLimit);
        insert p;
        return p;
    }

    //Rep ka lot (stock)
    public static Rep_Inventory__c createLot(Id productId, Decimal qty){
        Rep_Inventory__c lot = new Rep_Inventory__c(Rep__c = UserInfo.getUserId(), Lot_Number__c = 'L' + String.valueOf(Crypto.getRandomInteger()), Quantity_On_Hand__c = qty, Expiry_Date__c = Date.today().addDays(365), Status__c = 'Available', Sample_Product__c = productId);
        insert lot;
        return lot;
    }

    //Request
    public static Sample_Request__c createRequest(Id hcpId, String status){
        Sample_Request__c r = new Sample_Request__c(HCP__c = hcpId, Rep__c = UserInfo.getUserId(), Status__c = status);
        insert r;
        return r;
    }

    //Line (alag se banane ke liye, insert nahi karti)
    public static Sample_Request_Line__c buildLine(Id requestId, Id productId, Id lotId, Decimal qty){
        return new Sample_Request_Line__c(Sample_Request__c = requestId, Sample_Product__c = productId, Rep_Inventory__c = lotId, Quantity__c = qty);
    }

    //Line banake insert bhi karti hai
    public static Sample_Request_Line__c createLine(Id requestId, Id productId, Id lotId, Decimal qty){
        Sample_Request_Line__c line = buildLine(requestId, productId, lotId, qty);
        insert line;
        return line;
    }
}
