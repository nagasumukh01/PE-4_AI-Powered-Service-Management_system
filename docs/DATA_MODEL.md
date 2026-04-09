# 📊 Data Model — AI-Powered Smart CRM

## Overview

The Smart CRM uses **4 custom objects** with carefully designed relationships:

| Object | API Name | Purpose |
|---|---|---|
| Customer | `Customer__c` | Stores customer information |
| Service Case | `Service_Case__c` | The core case/ticket object |
| Agent | `Agent__c` | Service agents who handle cases |
| Feedback | `Feedback__c` | Customer feedback after resolution |

---

## Relationship Types

| Relationship | Type | Why? |
|---|---|---|
| Service_Case → Customer | **Lookup** | Cases reference a customer, but customers can exist without cases. Lookup allows flexibility. |
| Service_Case → Agent | **Lookup** | Agent assignment is optional (may be null if no agents available). Using SetNull delete constraint so if an agent is removed, cases aren't lost. |
| Feedback → Service_Case | **Master-Detail** | Feedback cannot exist without a case. If a case is deleted, its feedback should also be deleted. The parent controls sharing. |

### Why Lookup vs Master-Detail?

| Feature | Lookup | Master-Detail |
|---|---|---|
| Required? | Optional (can be null) | Always required |
| Delete behavior | Configurable (Restrict/SetNull/Cascade) | Cascade delete (child deleted with parent) |
| Sharing | Independent | Controlled by parent |
| Reparenting | Always possible | Only if explicitly enabled |

We use **Master-Detail** for Feedback→Case because:
- Feedback doesn't make sense without a case
- When a case is deleted, feedback should go too
- Sharing is inherited (simpler security)

We use **Lookup** for Case→Customer and Case→Agent because:
- Cases should persist even if a customer is deactivated
- Agent assignment is optional and can change

---

## Object Details

### 1. Customer__c

| Field | API Name | Type | Required | Unique | Description |
|---|---|---|---|---|---|
| Customer ID | Name (standard) | AutoNumber `CUST-{0000}` | Auto | Yes | System-generated unique identifier |
| Email | Email__c | Email | ✅ | ✅ | Primary contact email |
| Phone | Phone__c | Phone | ❌ | ❌ | Contact phone number |
| Company | Company__c | Text(255) | ❌ | ❌ | Organization name |
| Status | Status__c | Picklist | ✅ | ❌ | Active or Inactive |

**Status Picklist Values**: `Active` (default), `Inactive`

### 2. Service_Case__c

| Field | API Name | Type | Required | Description |
|---|---|---|---|---|
| Case Number | Name (standard) | AutoNumber `CASE-{0000}` | Auto | Unique case identifier |
| Subject | Subject__c | Text(255) | ✅ | Brief title of the issue |
| Description | Description__c | Long Text(32000) | ✅* | Full issue details — **analyzed by AI** |
| Priority | Priority__c | Picklist | ❌ | **Set by AI classifier** automatically |
| Status | Status__c | Picklist | ✅ | Current lifecycle state |
| Customer | Customer__c | Lookup(Customer__c) | ✅ | Who raised this case |
| Assigned Agent | Assigned_Agent__c | Lookup(Agent__c) | ❌ | Who is handling it (auto-assigned) |
| Resolution Notes | Resolution_Notes__c | Long Text(32000) | ✅** | How it was resolved |
| Resolved Date | Resolved_Date__c | DateTime | ❌ | **Auto-set** when status → Resolved |
| AI Prediction Score | AI_Prediction_Score__c | Number(3,0) | ❌ | Confidence score 0-100 |

*Required by validation rule  
**Required by validation rule when Status = Resolved

**Priority Picklist**: `High`, `Medium`, `Low` (default)  
**Status Picklist**: `New` (default), `In Progress`, `Escalated`, `Resolved`, `Closed`

### 3. Agent__c

| Field | API Name | Type | Required | Unique | Description |
|---|---|---|---|---|---|
| Agent Name | Name (standard) | Text | ✅ | ❌ | Full name |
| Email | Email__c | Email | ✅ | ✅ | Contact email |
| Specialization | Specialization__c | Picklist | ✅ | ❌ | Area of expertise |
| Is Available | Is_Available__c | Checkbox | — | — | Toggle for accepting cases |
| Cases Assigned | Cases_Assigned__c | Number(5,0) | ❌ | ❌ | Current open case count |

**Specialization Picklist**: `Technical`, `Billing`, `General` (default), `Sales`

### 4. Feedback__c

| Field | API Name | Type | Required | Description |
|---|---|---|---|---|
| Feedback ID | Name (standard) | AutoNumber `FB-{0000}` | Auto | Unique identifier |
| Service Case | Case__c | Master-Detail(Service_Case__c) | ✅ | Parent case |
| Rating | Rating__c | Number(1,0) | ✅ | 1-5 star rating |
| Comments | Comments__c | Long Text(32000) | ❌ | Free-text feedback |
| Submitted Date | Submitted_Date__c | DateTime | ❌ | When submitted |

**Validation**: Rating must be between 1 and 5

---

## Validation Rules

| Rule | Object | Formula | Error Message |
|---|---|---|---|
| Require_Description | Service_Case__c | `ISBLANK(Description__c)` | Description is required for AI analysis |
| Require_Resolution_Notes | Service_Case__c | `Status = 'Resolved' AND ISBLANK(Resolution_Notes__c)` | Resolution notes required when resolving |
| Rating_Range | Feedback__c | `Rating < 1 OR Rating > 5` | Rating must be between 1 and 5 |
