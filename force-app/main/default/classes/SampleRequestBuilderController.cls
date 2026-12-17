public class SampleRequestBuilderController{

    //Lot ka option (dropdown ke liye)
    public class LotOption{
        @AuraEnabled public String value;
        @AuraEnabled public String label;
        @AuraEnabled public Id productId;
    }

    //Screen se aane wali ek line
    public class LineInput{
        @AuraEnabled public Id productId;
        @AuraEnabled public Id lotId;
        @AuraEnabled public Decimal quantity;
    }

    //Submit ka natija (screen ko ye milega)
    public class SubmitResult{
        @AuraEnabled public Boolean success;
        @AuraEnabled public String message;
        @AuraEnabled public Id requestId;
    }

    //Rep ke valid lots (Available, expire nahi hue, stock hai)
    @AuraEnabled(cacheable=true)
    public static List<LotOption> getAvailableLots(){
        List<LotOption> options = new List<LotOption>();
        for (Rep_Inventory__c lot : [SELECT Id, Lot_Number__c, Quantity_On_Hand__c, Expiry_Date__c, Sample_Product__c FROM Rep_Inventory__c WHERE Rep__c = :UserInfo.getUserId() AND Status__c = 'Available' AND Expiry_Date__c >= TODAY AND Quantity_On_Hand__c > 0 ORDER BY Expiry_Date__c]){
            LotOption opt = new LotOption();
            opt.value = lot.Id;
            opt.label = lot.Lot_Number__c + ' (' + lot.Quantity_On_Hand__c + ' units, exp ' + lot.Expiry_Date__c.format() + ')';
            opt.productId = lot.Sample_Product__c;
            options.add(opt);
        }
        return options;
    }

    //Screen isse bulati hai: lines text (JSON) me aati hain
    @AuraEnabled
    public static SubmitResult submitRequestJson(Id hcpId, String linesJson){
        List<LineInput> lines;
        try {
            lines = (List<LineInput>) JSON.deserialize(linesJson, List<LineInput>.class);
        }
        catch(Exception e){
            SubmitResult bad = new SubmitResult();
            bad.success = false;
            bad.message = 'Screen ka data padhne me dikkat aayi.';
            return bad;
        }
        return submitRequest(hcpId, lines);
    }

    //Request + lines ek saath banao aur Submit karo
    public static SubmitResult submitRequest(Id hcpId, List<LineInput> lines){
        SubmitResult result = new SubmitResult();
        result.success = false;

        //Sirf wo lines jinki quantity daali gayi hai
        List<LineInput> validLines = new List<LineInput>();
        if(lines != null){
            for(LineInput li : lines){
                if(li.quantity != null && li.quantity > 0){
                    validLines.add(li);
                }
            }
        }
        if(validLines.isEmpty()){
            result.message = 'Kam se kam ek product ki quantity daaliye.';
            return result;
        }
        for(LineInput li : validLines){
            if(li.lotId == null){
                result.message = 'Har product ke liye lot chuniye.';
                return result;
            }
        }

        Savepoint sp = Database.setSavepoint();
        try{
            //Request Draft me bana
            Sample_Request__c req = new Sample_Request__c(HCP__c = hcpId,Rep__c = UserInfo.getUserId(),Status__c = 'Draft');
            insert req;

            //Lines bana
            List<Sample_Request_Line__c> lineRecords = new List<Sample_Request_Line__c>();
            for (LineInput li : validLines){
                lineRecords.add(new Sample_Request_Line__c(Sample_Request__c = req.Id,Sample_Product__c = li.productId,Rep_Inventory__c = li.lotId,Quantity__c = li.quantity));
            }
            insert lineRecords;

            //Submit karo (Flow 1 yahin se chalta hai)
            update new Sample_Request__c(Id = req.Id, Status__c = 'Submitted');

            result.success = true;
            result.requestId = req.Id;
            result.message = 'Request submit ho gayi.';
        }
        catch (DmlException e){
            Database.rollback(sp);
            result.message = e.getDmlMessage(0);
        }
        return result;
    }
}
