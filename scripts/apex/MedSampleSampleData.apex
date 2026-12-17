// MedSample sample data script
String tag = String.valueOf(Math.abs(Crypto.getRandomInteger())).left(5);
Id hcpType = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('HCP').getRecordTypeId();

// 1. Hospitals (5)
List<Account> accounts = new List<Account>();
for (Integer i = 1; i <= 5; i++) {
    accounts.add(new Account(Name = 'Demo Hospital ' + tag + '-' + i));
}
insert accounts;

// 2. HCP doctors (20)
List<Contact> hcps = new List<Contact>();
for (Integer i = 1; i <= 20; i++) {
    hcps.add(new Contact(
        LastName = 'Demo HCP ' + i,
        AccountId = accounts[Math.mod(i, 5)].Id,
        RecordTypeId = hcpType,
        License_Number__c = 'DEMO-LIC-' + tag + '-' + i,
        License_Expiry__c = Date.today().addDays(365)));
}
insert hcps;

// 3. Products (5)
List<Sample_Product__c> products = new List<Sample_Product__c>();
for (Integer i = 1; i <= 5; i++) {
    products.add(new Sample_Product__c(
        Name = 'Demo Sample ' + i,
        Product_Code__c = 'DEMO' + tag + i,
        Strength__c = (i * 5) + 'mg',
        Is_Active__c = true,
        Max_Units_Per_Request__c = 20,
        Annual_Limit_Per_HCP__c = 100));
}
insert products;

// 4. Lots (5), har product ka ek
List<Rep_Inventory__c> lots = new List<Rep_Inventory__c>();
for (Integer i = 0; i < 5; i++) {
    lots.add(new Rep_Inventory__c(
        Rep__c = UserInfo.getUserId(),
        Lot_Number__c = 'DEMO-LOT-' + tag + '-' + (i + 1),
        Quantity_On_Hand__c = 1000,
        Expiry_Date__c = Date.today().addDays(365),
        Status__c = 'Available',
        Sample_Product__c = products[i].Id));
}
insert lots;

// 5. Requests (20, Draft)
List<Sample_Request__c> requests = new List<Sample_Request__c>();
for (Integer i = 0; i < 20; i++) {
    requests.add(new Sample_Request__c(
        HCP__c = hcps[i].Id,
        Rep__c = UserInfo.getUserId(),
        Status__c = 'Draft'));
}
insert requests;

// 6. Lines (60), har request me 3
List<Sample_Request_Line__c> lines = new List<Sample_Request_Line__c>();
for (Integer i = 0; i < 20; i++) {
    for (Integer j = 0; j < 3; j++) {
        Integer p = Math.mod(i + j, 5);
        lines.add(new Sample_Request_Line__c(
            Sample_Request__c = requests[i].Id,
            Sample_Product__c = products[p].Id,
            Rep_Inventory__c = lots[p].Id,
            Quantity__c = 5));
    }
}
insert lines;

// 7. Kuch requests ka status badlo (5 Approved, 5 Delivered)
for (Integer i = 0; i < 5; i++) {
    requests[i].Status__c = 'Approved';
}
for (Integer i = 5; i < 10; i++) {
    requests[i].Status__c = 'Delivered';
    requests[i].Delivery_Date__c = Date.today();
    requests[i].Signature_Captured__c = true;
}
update requests;

System.debug('SAMPLE DATA READY: accounts=' + accounts.size() + ' hcps=' + hcps.size() + ' products=' + products.size()
    + ' lots=' + lots.size() + ' requests=' + requests.size() + ' lines=' + lines.size());
