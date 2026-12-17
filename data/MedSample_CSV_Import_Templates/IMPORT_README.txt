MedSample CSV import templates

This package contains 6 CSV templates:
01 Accounts: 5 Hospitals
02 Contacts: 20 HCP contacts
03 Sample Products: 5 products
04 Rep Inventories: 5 lots
05 Sample Requests: 20 parent requests
06 Sample Request Lines: 60 child lines

IMPORTANT:
- Blank lookup columns are intentional placeholders. Salesforce record IDs are generated only after import.
- Import in this order: Accounts -> Contacts -> Sample Products -> Rep Inventories -> Sample Requests -> Sample Request Lines.
- After importing Accounts, export the Account IDs and fill AccountId in the Contacts CSV.
- Fill RecordTypeId in Contacts with the HCP Contact Record Type ID from your org.
- Fill Rep__c in Rep Inventories and Sample Requests with the Salesforce User ID of the rep.
- After importing Products, export their IDs and fill Sample_Product__c in Rep Inventories and Sample Request Lines.
- After importing Contacts, export their IDs and fill HCP__c in Sample Requests.
- After importing Rep Inventories, export their IDs and fill Rep_Inventory__c in Sample Request Lines.
- After importing Sample Requests, export their IDs and fill Sample_Request__c in Sample Request Lines.
- Do not map blank lookup columns until they have been filled with valid Salesforce IDs.
- Check picklist values and required fields in your org before importing.
- These are CSV templates and have not been imported into Salesforce.
