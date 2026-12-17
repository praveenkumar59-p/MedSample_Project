# MedSample Management

A Salesforce application for managing medical sample products, representative inventory, healthcare professional (HCP) sample requests, approvals, and deliveries.

## Project Overview

MedSample Management supports the medical sample distribution lifecycle, including HCP validation, product management, sample request creation, approval, inventory tracking, and delivery.

## Data Model

### Custom Objects

| Object | API Name | Purpose |
|---|---|---|
| Sample Product | `Sample_Product__c` | Stores sample product details |
| Rep Inventory | `Rep_Inventory__c` | Tracks representative stock |
| Sample Request | `Sample_Request__c` | Stores HCP sample requests |
| Sample Request Line | `Sample_Request_Line__c` | Stores products and quantities for each request |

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

### Sample Request Line Fields

- `Sample_Request__c`
- `Sample_Product__c`
- `Rep_Inventory__c`
- `Quantity__c`

## Main Features

- HCP license validation.
- Sample product and representative inventory management.
- Sample requests with multiple product lines.
- Per-request and annual HCP quantity limit validation.
- Inventory lot and expiry validation.
- Manager approval process.
- Record delivery and signature capture.
- Inventory deduction during delivery.
- Expired inventory processing through batch Apex.
- Representative-specific inventory view.

## Apex Components

| Component | Purpose |
|---|---|
| `SampleRequestBuilderController` | Supports sample request building |
| `SampleRequestController` | Handles sample request operations |
| `MyInventoryController` | Retrieves representative inventory |
| `InventoryDeductionService` | Handles inventory deduction |
| `SampleExpiryBatch` | Processes expired inventory |
| `SampleRequestLineTriggerHandler` | Handles request line trigger logic |
| `SampleRequestLineTrigger` | Request line trigger |
| `SampleRequestTrigger` | Sample request trigger |
| `TestDataFactory` | Creates reusable test data |

## Automation

- Sample Request Manager Approval Process.
- Sample request and delivery automation.
- Record-triggered and screen flows configured in the Salesforce org.

## Testing Results

The Apex test suite completed successfully.

| Test Result | Value |
|---|---:|
| Tests Run | 21 |
| Tests Passed | 21 |
| Tests Failed | 0 |
| Org-Wide Code Coverage | 98% |

### Run Apex Tests

```powershell
sf apex run test --target-org your-org-alias --code-coverage --result-format human --wait 30
```

## Prerequisites

- Salesforce Developer Edition org.
- Salesforce CLI.
- Visual Studio Code.
- Salesforce Extension Pack.

## Setup and Deployment

### 1. Authenticate to Salesforce

```powershell
sf org login web --alias your-org-alias
```

### 2. Deploy Metadata

```powershell
sf project deploy start --target-org your-org-alias
```

### 3. Run Tests

```powershell
sf apex run test --target-org your-org-alias --code-coverage --result-format human --wait 30
```

Replace `your-org-alias` with your configured Salesforce org alias.

## Project Structure

```text
MedSampleProject/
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
├── sfdx-project.json
└── README.md
```

## Development Status

- Metadata deployment: Successful.
- Apex tests: 21 passed, 0 failed.
- Org-wide code coverage: 98%.
