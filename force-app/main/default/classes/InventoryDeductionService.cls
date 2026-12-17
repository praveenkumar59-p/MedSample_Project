public class InventoryDeductionService{
    public static void deductOnDelivery(List<Sample_Request__c> newList, Map<Id, Sample_Request__c> oldMap){

        //1Sirf wo requests jo abhi Delivered hui hain
        Map<Id, Sample_Request__c> delivered = new Map<Id, Sample_Request__c>();
        for (Sample_Request__c req : newList){
            if (req.Status__c == 'Delivered' && oldMap.get(req.Id).Status__c != 'Delivered'){
                delivered.put(req.Id, req);
            }
        }
        if(delivered.isEmpty()){
            return;
        }
            
        //In requests ki saari lines
        List<Sample_Request_Line__c> lines = [SELECT Sample_Request__c, Rep_Inventory__c, Quantity__c FROM Sample_Request_Line__c WHERE Sample_Request__c IN :delivered.keySet() AND Rep_Inventory__c != null];

        //Har lot se kitna stock kaatna hai (total)
        Map<Id, Decimal> lotTotal = new Map<Id, Decimal>();
        for (Sample_Request_Line__c line : lines){
            Decimal total = lotTotal.containsKey(line.Rep_Inventory__c) ? lotTotal.get(line.Rep_Inventory__c) : 0;
            lotTotal.put(line.Rep_Inventory__c, total + line.Quantity__c);
        }

        //Lots ko lock karke lao (FOR UPDATE)
        Map<Id, Rep_Inventory__c> lots = new Map<Id, Rep_Inventory__c>([SELECT Id, Lot_Number__c, Quantity_On_Hand__c FROM Rep_Inventory__c WHERE Id IN :lotTotal.keySet() FOR UPDATE]);

        //Kisi lot me stock kam ho to error (poori delivery rollback)
        Boolean failed = false;
        for (Sample_Request_Line__c line : lines){
            Rep_Inventory__c lot = lots.get(line.Rep_Inventory__c);
            if (lotTotal.get(lot.Id) > lot.Quantity_On_Hand__c){
                delivered.get(line.Sample_Request__c).addError('Delivery failed: Lot ' + lot.Lot_Number__c + ' me sirf ' + lot.Quantity_On_Hand__c + ' units hain, par ' + lotTotal.get(lot.Id) + ' chahiye. Delivery rollback ho gayi.');
                failed = true;
            }
        }
        if (failed) return;

        //Sab theek hai to stock kam karo
        for (Id lotId : lotTotal.keySet()){
            Rep_Inventory__c lot = lots.get(lotId);
            lot.Quantity_On_Hand__c = lot.Quantity_On_Hand__c - lotTotal.get(lotId);
        }
        update lots.values();
    }
}
