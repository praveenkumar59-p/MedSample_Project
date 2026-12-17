public class SampleRequestController{
    //Har product ka allowance
    public class Allowance{
        @AuraEnabled public Id productId;
        @AuraEnabled public String productName;
        @AuraEnabled public Decimal annualLimit;
        @AuraEnabled public Decimal used;
        @AuraEnabled public Decimal remaining;
    }

    @AuraEnabled(cacheable=true)
    public static List<Allowance> getAllowances(Id hcpId){

        //Is saal ke used units (product ke hisaab se)
        Map<Id, Decimal> usedMap = new Map<Id, Decimal>();
        for (AggregateResult ar : [SELECT Sample_Product__c prod, SUM(Quantity__c) total FROM Sample_Request_Line__c WHERE Sample_Request__r.HCP__c = :hcpId AND ((Sample_Request__r.Status__c = 'Delivered' AND Sample_Request__r.Delivery_Date__c = THIS_YEAR) OR (Sample_Request__r.Status__c = 'Approved' AND Sample_Request__r.CreatedDate = THIS_YEAR)) GROUP BY Sample_Product__c]){
            usedMap.put((Id) ar.get('prod'), (Decimal) ar.get('total'));
        }

        //Active products aur unka remaining
        List<Allowance> result = new List<Allowance>();
        for (Sample_Product__c p : [SELECT Id, Name, Annual_Limit_Per_HCP__c FROM Sample_Product__c WHERE Is_Active__c = true ORDER BY Name]){
            Decimal limitUnits = p.Annual_Limit_Per_HCP__c == null ? 0 : p.Annual_Limit_Per_HCP__c;
            Decimal usedUnits = usedMap.containsKey(p.Id) ? usedMap.get(p.Id) : 0;

            Allowance a = new Allowance();
            a.productId = p.Id;
            a.productName = p.Name;
            a.annualLimit = limitUnits;
            a.used = usedUnits;
            a.remaining = Math.max(limitUnits - usedUnits, 0);
            result.add(a);
        }
        return result;
    }
}
