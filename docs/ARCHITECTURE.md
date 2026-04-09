# 🏗 Architecture — AI-Powered Smart CRM

## System Overview

The Smart CRM system is built on the **Salesforce Platform** using a layered architecture:

```
┌─────────────────────────────────────────────────────────────┐
│                    PRESENTATION LAYER                        │
│  Lightning Web Components (LWC)                             │
│  ┌──────────────┐ ┌─────────────────┐ ┌─────────────────┐  │
│  │ caseDashboard │ │ caseCreationForm│ │ caseStatusBadge │  │
│  └──────────────┘ └─────────────────┘ └─────────────────┘  │
├─────────────────────────────────────────────────────────────┤
│                    CONTROLLER LAYER                          │
│  Apex Controllers (AuraEnabled)                             │
│  ┌─────────────────────┐ ┌──────────────────────┐          │
│  │ CaseDashboardCtrl   │ │ CaseCreationCtrl     │          │
│  └─────────────────────┘ └──────────────────────┘          │
├─────────────────────────────────────────────────────────────┤
│                    BUSINESS LOGIC LAYER                      │
│  Core Apex Classes                                          │
│  ┌────────────────────┐ ┌──────────────────────┐           │
│  │ CasePriorityClass. │ │ CaseAssignmentHandler│           │
│  └────────────────────┘ └──────────────────────┘           │
│  ┌────────────────────┐ ┌──────────────────────┐           │
│  │ CaseTriggerHandler │ │ NotificationService  │           │
│  └────────────────────┘ └──────────────────────┘           │
│  ┌────────────────────┐                                     │
│  │ CaseBatchProcessor │                                     │
│  └────────────────────┘                                     │
├─────────────────────────────────────────────────────────────┤
│                    TRIGGER LAYER                             │
│  CaseTrigger → CaseTriggerHandler (delegates all logic)    │
├─────────────────────────────────────────────────────────────┤
│                    DATA LAYER                                │
│  Custom Objects + SOQL Queries                              │
│  ┌────────────┐ ┌──────────────┐ ┌─────────┐ ┌──────────┐ │
│  │ Customer   │ │ Service_Case │ │ Agent   │ │ Feedback │ │
│  └────────────┘ └──────────────┘ └─────────┘ └──────────┘ │
├─────────────────────────────────────────────────────────────┤
│                    EXTERNAL INTEGRATION                      │
│  REST API callout to notification service (email/SMS)       │
└─────────────────────────────────────────────────────────────┘
```

## Design Patterns Used

### 1. One Trigger Per Object
Only one trigger (`CaseTrigger`) exists on `Service_Case__c`. All logic is delegated to `CaseTriggerHandler`. This prevents trigger ordering issues and keeps the codebase maintainable.

### 2. Handler Pattern
`CaseTriggerHandler` is a static utility class that handles each trigger event. This separates the "what fires when" from the "what should happen."

### 3. Recursion Guard
A static boolean `isExecuting` prevents infinite trigger loops when the handler itself performs DML (e.g., assigning agents updates the case, which would re-fire the trigger).

### 4. Bulkification
All Apex code handles lists of records, not single records. This is critical for Salesforce governor limits (e.g., a data import of 200 records fires the trigger once with all 200).

### 5. Separation of Concerns
- **CasePriorityClassifier**: Only does keyword analysis → pure logic, no DML
- **CaseAssignmentHandler**: Only does agent assignment → queries and DML
- **NotificationService**: Only does callouts → HTTP logic
- **CaseBatchProcessor**: Only handles background escalation

### 6. Test Isolation
Each test class uses `@TestSetup` to create its own test data. Test classes use `Test.startTest()` and `Test.stopTest()` to reset governor limits and execute async operations.

## Component Interaction Diagram

```
User clicks "Create Case" in LWC
         │
         ▼
[caseCreationForm.js]
  │ Validates input
  │ Calls CaseCreationController.createCase()
  ▼
[CaseCreationController.cls]
  │ Creates Service_Case__c record
  │ INSERT triggers...
  ▼
[CaseTrigger.trigger]
  │ BEFORE INSERT → CaseTriggerHandler.handleBeforeInsert()
  │   └─▶ CasePriorityClassifier.classifyCases()
  │        └─▶ Sets Priority__c + AI_Prediction_Score__c
  │
  │ AFTER INSERT → CaseTriggerHandler.handleAfterInsert()
  │   └─▶ CaseAssignmentHandler.assignAgents()
  │        └─▶ Queries available agents
  │        └─▶ Assigns least-loaded agent
  │        └─▶ Updates agent's Cases_Assigned__c
  ▼
[CaseCreationController.cls]
  │ Re-queries the created case
  │ Returns to LWC with AI prediction + assigned agent
  ▼
[caseCreationForm.js]
  │ Displays success banner with:
  │   - Case Number
  │   - AI Priority (High/Medium/Low)
  │   - AI Score (0-100)
  │   - Assigned Agent name
  │ Shows Toast notification
  ▼
[caseDashboard.js]
  │ User clicks Refresh
  │ @wire calls re-fetch data
  │ Dashboard cards update with new counts
```

## Batch Processing Flow

```
Scheduled Job (every hour)
         │
         ▼
[CaseBatchProcessor.start()]
  │ Query: Service_Case__c WHERE Status = 'New'
  │        AND CreatedDate < 24 hours ago
  ▼
[CaseBatchProcessor.execute()]
  │ For each stale case:
  │   Status → 'Escalated'
  │   Low → Medium, Medium → High (priority bump)
  │ UPDATE cases
  ▼
[CaseBatchProcessor.finish()]
  │ Logs: batches processed, errors
```
