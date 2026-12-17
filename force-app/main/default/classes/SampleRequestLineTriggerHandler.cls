public class SampleRequestLineTriggerHandler{
    public static void checkAnnualLimit(List<Sample_Request_Line__c> lines){

        Set<Id> requestIds = new Set<Id>();
        Set<Id> productIds = new Set<Id>();
        Set<Id> lineIds = new Set<Id>();
        for(Sample_Request_Line__c line : lines){
            requestIds.add(line.Sample_Request__c);
            productIds.add(line.Sample_Product__c);
            if (line.Id != null){
                lineIds.add(line.Id);
            }
      	}

        //Request se HCP, Product se Annual Limit
        Map<Id, Sample_Request__c> requestMap = new Map<Id, Sample_Request__c>([SELECT Id, HCP__c FROM Sample_Request__c WHERE Id IN :requestIds]);
		Map<Id, Sample_Product__c> productMap = new Map<Id, Sample_Product__c>([SELECT Id, Name, Annual_Limit_Per_HCP__c, Max_Units_Per_Request__c FROM Sample_Product__c WHERE Id IN :productIds]);
        Set<Id> hcpIds = new Set<Id>();
        for (Sample_Request__c r : requestMap.values()){
            hcpIds.add(r.HCP__c);
        }

        //Is saal ke Approved + Delivered units (HCP + Product ke hisab se)
        Map<String, Decimal> used = new Map<String, Decimal>();
        for (Sample_Request_Line__c old : [SELECT Sample_Product__c, Quantity__c, Sample_Request__r.HCP__c FROM Sample_Request_Line__c WHERE Sample_Product__c IN :productIds AND Sample_Request__r.HCP__c IN :hcpIds AND Sample_Request__r.Status__c IN ('Approved', 'Delivered') AND Sample_Request__r.CreatedDate = THIS_YEAR AND Id NOT IN :lineIds]){
            String key = old.Sample_Request__r.HCP__c + '_' + old.Sample_Product__c;
            Decimal total = used.containsKey(key) ? used.get(key) : 0;
            used.put(key, total + old.Quantity__c);
        }

        
        // Per Request + Product limit check
        Map<String, Decimal> requestProductTotals = new Map<String, Decimal>();
        for(Sample_Request_Line__c existingLine : [SELECT Sample_Request__c, Sample_Product__c, Quantity__c FROM Sample_Request_Line__c WHERE Sample_Request__c IN :requestIds AND Sample_Product__c IN :productIds AND Id NOT IN :lineIds]){
            String key = existingLine.Sample_Request__c + '_' + existingLine.Sample_Product__c;
            Decimal total = requestProductTotals.containsKey(key) ? requestProductTotals.get(key) : 0;
            requestProductTotals.put(key, total + existingLine.Quantity__c);
        }

        for(Sample_Request_Line__c line : lines){
            Sample_Product__c product = productMap.get(line.Sample_Product__c);
            if (product == null || product.Max_Units_Per_Request__c == null) continue;

            String key = line.Sample_Request__c + '_' + line.Sample_Product__c;
            Decimal total = requestProductTotals.containsKey(key) ? requestProductTotals.get(key) : 0;
            total += line.Quantity__c;

            if(total > product.Max_Units_Per_Request__c){
                line.addError('Maximum units per request exceeded for ' + product.Name + '. Limit: ' + product.Max_Units_Per_Request__c + ', requested total: ' + total);
            }
            else{
                requestProductTotals.put(key, total);
            }
        }	
        
        //Har line check karo
        for (Sample_Request_Line__c line : lines){
            Sample_Product__c product = productMap.get(line.Sample_Product__c);
            Sample_Request__c request = requestMap.get(line.Sample_Request__c);

            if (product == null || request == null || product.Annual_Limit_Per_HCP__c == null) continue;

            String key = request.HCP__c + '_' + product.Id;
            Decimal total = used.containsKey(key) ? used.get(key) : 0;
            total = total + line.Quantity__c;

            if (total > product.Annual_Limit_Per_HCP__c){
                line.addError('Annual limit exceeded for ' + product.Name + '. Limit: ' + product.Annual_Limit_Per_HCP__c + ', already used: ' + (total - line.Quantity__c) + ', requested now: ' + line.Quantity__c);
            }
            else{
                used.put(key, total);
            }
        }
    }
}
