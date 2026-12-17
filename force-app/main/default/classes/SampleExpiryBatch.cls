public class SampleExpiryBatch implements Database.Batchable<SObject>, Database.Stateful, Schedulable{

    //Har rep ke expiring lots ki list (emails ke liye)
    private Map<Id, List<String>> repLots = new Map<Id, List<String>>();

    //Roz chalane ke liye (Schedulable)
    public void execute(SchedulableContext sc){
        Database.executeBatch(new SampleExpiryBatch());
    }

    //Wo lots lao jo expire ho chuke hain ya jaldi expire honge
    public Database.QueryLocator start(Database.BatchableContext bc){
        Decimal days = Sample_Setting__mdt.getInstance('Default').Expiry_Warning_Days__c;
        Date cutoff = Date.today().addDays(Integer.valueOf(days));
        return Database.getQueryLocator([SELECT Id, Lot_Number__c, Expiry_Date__c, Status__c, Rep__c FROM Rep_Inventory__c WHERE Status__c = 'Available' AND Expiry_Date__c <= :cutoff]);
    }

    //Expired ko Quarantined karo, baaki ko rep ki list me daalo
    public void execute(Database.BatchableContext bc, List<Rep_Inventory__c> lots){
        List<Rep_Inventory__c> expired = new List<Rep_Inventory__c>();

        for(Rep_Inventory__c lot : lots){
            if(lot.Expiry_Date__c < Date.today()){
                lot.Status__c = 'Quarantined';
                expired.add(lot);
            }
            else{
                if(!repLots.containsKey(lot.Rep__c)){
                    repLots.put(lot.Rep__c, new List<String>());
                }
                repLots.get(lot.Rep__c).add('Lot ' + lot.Lot_Number__c + ' expires on ' + lot.Expiry_Date__c.format());
            }
        }
        update expired;
    }

    //Har rep ko ek email bhejo
    public void finish(Database.BatchableContext bc){
        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();

        for(Id repId : repLots.keySet()){
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            mail.setTargetObjectId(repId);
            mail.setSaveAsActivity(false);
            mail.setSubject('Sample lots expiring soon');
            mail.setPlainTextBody('These lots are expiring soon:\n' + String.join(repLots.get(repId), '\n'));
            emails.add(mail);
        }

        if(!emails.isEmpty()){
            Messaging.sendEmail(emails);
        }
    }
}
