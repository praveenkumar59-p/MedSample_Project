trigger SampleRequestTrigger on Sample_Request__c (after update){
	InventoryDeductionService.deductOnDelivery(Trigger.new, Trigger.oldMap);
}