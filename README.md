# MedSample Management

A Salesforce application for managing medical sample products, representative inventory, healthcare professional (HCP) sample requests, approvals, and deliveries.

## 1. Project Overview

MedSample Management supports the medical sample distribution lifecycle, including HCP validation, product management, sample request creation, manager approval, inventory tracking, and delivery.

## 2. Data Model

### Custom Objects

| Object | API Name | Purpose |
|---|---|---|
| Sample Product | `Sample_Product__c` | Stores sample product details and quantity limits. |
| Rep Inventory | `Rep_Inventory__c` | Tracks representative stock, lot numbers, expiry dates, and inventory status. |
| Sample Request | `Sample_Request__c` | Stores HCP sample requests, approval status, and delivery information. |
| Sample Request Line | `Sample_Request_Line__c` | Stores products, inventory lots, and quantities for each request. |

### Contact (HCP) Fields

- `License_Number__c`
- `License_Expiry__c`
- `Specialty__c`

### Sample Product Fields

- `Product_Code__c`
- `Strength__c`
- `Is_Active__c`
- `Max_Units_Per_Request__c`
- `Annual_Limit_Per_HCP__c`

### Rep Inventory Fields

- `Rep__c`
- `Lot_Number__c`
- `Quantity_On_Hand__c`
- `Expiry_Date__c`
- `Status__c`
- `Sample_Product__c`

### Sample Request Fields

- `Status__c`
- `Delivery_Date__c`
- `Signature_Captured__c`
- `HCP__c`
- `Rep__c`
- `Total_Units__c`
- `Approval_Threshold_Met__c`
- `Delivered_Quantity__c`

### Sample Request Line Fields

- `Sample_Request__c`
- `Sample_Product__c`
- `Rep_Inventory__c`
- `Quantity__c`

### ERD (Entity Relationship Diagram)
Suggested file location:

`docs/MedSample_ERD.png`

![MedSample ERD](docs/MedSample_ERD.png)

## 3. Design Decisions

- Separate custom objects are used to manage products, representative inventory, sample requests, and request lines.
- HCP information is maintained on Contact records.
- Product limits are stored on Sample Product records so that quantity validations can use configured values.
- Inventory lot numbers and expiry dates are tracked separately for stock management.
- Sample Request Line records represent individual products and quantities within a sample request.
- Manager approval is handled through a Salesforce Approval Process.
- Inventory deduction is handled through Apex automation when delivery is completed.

**Note:** Confirm the exact relationship types (Lookup or Master-Detail), roll-up summaries, and formula fields from the deployed object metadata before documenting them as final.

## 4. Validation Rules

The project includes five validation rules covering HCP eligibility, product limits, request data, and delivery requirements.

| Rule Name | Object | Error Message | Active |
|---|---|---|---|
| `VR1_HCP_License_Validation` | Sample Request | Cannot submit request. HCP licence is blank or expired. | Yes |
| `VR2_Quantity_Validation` | Sample Request Line | Quantity must be at least 1 and cannot exceed the product's maximum units per request. | Yes |
| `VR3_Inactive_Product` | Sample Request Line | This product is inactive and cannot be requested. | Yes |
| `VR4_Delivery_Validation` | Sample Request | Delivery Date and Signature Captured are required before marking a request as Delivered. | Yes |
| `VR5_Inventory_Lot_Validation` | Sample Request Line | Selected inventory lot is expired, quarantined, or belongs to a different product. | Yes |

## 5. Flows and Automation

The project includes five active Salesforce Flows.

| Flow Label | Flow API Name | Process Type |
|---|---|---|
| Request Approval Flow | `Request_Approval_Flow` | Autolaunched Flow |
| Record Delivery Flow | `Record_Delivery_Flow` | Screen Flow |
| Licence Expiry Reminder | `Licence_Expiry_Reminder` | Autolaunched Flow |
| Low Stock Alert | `Low_Stock_Alert` | Autolaunched Flow |
| Complete Low Stock Task Flow | `Complete_Low_Stock_Task_Flow` | Autolaunched Flow |

All five Flows were verified as active in Salesforce Setup.

### Approval Process

- Approval Process: `Sample_Request__c.Sample_Request_Manager_Approval`
- Approval condition: `Approval_Threshold_Met__c = True`
- Manager approval and rejection are handled by the designated manager user.
## 6. Apex Components

| Component | Purpose |
|---|---|
| `SampleRequestBuilderController` | Supports sample request building. |
| `SampleRequestController` | Handles sample request operations. |
| `MyInventoryController` | Retrieves representative inventory. |
| `InventoryDeductionService` | Handles inventory deduction. |
| `SampleExpiryBatch` | Processes expired inventory. |
| `SampleRequestLineTriggerHandler` | Handles request line trigger logic. |
| `SampleRequestLineTrigger` | Request line trigger. |
| `SampleRequestTrigger` | Sample request trigger. |
| `TestDataFactory` | Creates reusable test data. |

## 7. Lightning Web Components

| LWC | Purpose |
|---|---|
| `myInventory` | Displays representative inventory and expiry information. |
| `sampleRequestBuilder` | Helps users create sample requests and select available inventory lots. |

## 8. Permission Set and Access Control

The project uses permission sets to provide role-based access.

- Representative users perform their normal inventory and sample request operations.
- Manager access is intended for approval and rejection activities.
- Object and Apex class access should follow the least-privilege principle.

**Documentation pending:** Add the exact permission set API names and verified object, field, and Apex class permissions.

## 9. Sample Data

Sample data is maintained through CSV import templates.

The project includes CSV templates for:

- Hospital Accounts
- HCP Contacts
- Sample Products
- Representative Inventory
- Sample Requests
- Sample Request Lines

**Acceptance requirement:** At least 20 parent records and 50 child records. Record the final verified counts here after checking Salesforce.

## Apex Test Results

- Total Tests Run: 128
- Tests Passed: 122
- Tests Failed: 6
- Pass Rate: 95%
- Org-Wide Code Coverage: 19%
- MedSample Apex Classes Coverage: 91%–100%

Note: Six failures are from unrelated practice classes. All three SampleRequestLineTriggerTest methods passed.


### Run Apex Tests

```powershell
sf apex run test --target-org medsample --code-coverage --result-format human --wait 30
```

## 11. Prerequisites

- Salesforce Developer Edition org
- Salesforce CLI
- Visual Studio Code
- Salesforce Extension Pack

## 12. Setup and Deployment

### 1. Authenticate to Salesforce

```powershell
sf org login web --alias medsample
```

### 2. Deploy Metadata

```powershell
sf project deploy start --target-org medsample
```

### 3. Run Tests

```powershell
sf apex run test --target-org medsample --code-coverage --result-format human --wait 30
```

The target org must be authenticated before deployment.

## 13. Project Structure

```text
MedSample_Project/
├── force-app/
│   └── main/
│       └── default/
│           ├── classes/
│           ├── triggers/
│           ├── objects/
│           ├── flows/
│           ├── approvalProcesses/
│           ├── layouts/
│           └── lwc/
├── config/
├── manifest/
├── docs/
│   └── MedSample_ERD.png
├── sfdx-project.json
└── README.md
```

## 14. Known Gaps and Final Verification

The following items must be verified before final submission:

- Add the actual ERD screenshot.
- Document exact validation rule API names and error messages.
- Document all four Flow API names and their configurations.
- Verify Lookup and Master-Detail relationships, roll-ups, and formula fields.
- Verify permission set object, field, and Apex class access.
- Confirm at least 20 parent and 50 child records.
- Verify deployment to a fresh Salesforce org with one command.
- Run the final Apex test suite and attach its report.
- Confirm the expired inventory batch automatically changes expired Available records to Quarantined.

## 15. Development Status

MedSample Management includes custom Salesforce objects, validation rules, flows, Apex automation, Lightning Web Components, approval processing, and CSV data templates.

Final acceptance status will be confirmed after completing the verification items above.