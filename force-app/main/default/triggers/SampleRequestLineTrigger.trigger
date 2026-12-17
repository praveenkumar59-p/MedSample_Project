trigger SampleRequestLineTrigger on Sample_Request_Line__c (before insert, before update){
     SampleRequestLineTriggerHandler.checkAnnualLimit(Trigger.new);
}