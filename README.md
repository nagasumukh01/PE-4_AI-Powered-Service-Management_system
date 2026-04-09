# 🤖 AI-Powered Smart CRM & Service Management System

[![Salesforce](https://img.shields.io/badge/Salesforce-00A1E0?style=for-the-badge&logo=salesforce&logoColor=white)](https://salesforce.com)
[![Apex](https://img.shields.io/badge/Apex-1797C0?style=for-the-badge&logo=salesforce&logoColor=white)](https://developer.salesforce.com/docs/atlas.en-us.apexcode.meta/apexcode/)
[![LWC](https://img.shields.io/badge/LWC-00A1E0?style=for-the-badge&logo=salesforce&logoColor=white)](https://developer.salesforce.com/docs/component-library/overview/components)
[![License](https://img.shields.io/badge/License-MIT-green?style=for-the-badge)](LICENSE)

> A comprehensive Salesforce capstone project that demonstrates an **end-to-end CRM system** with AI-powered case priority prediction, intelligent agent assignment, automated workflows, and a polished Lightning Web Component frontend.

---

## 📋 Table of Contents

- [Overview](#-overview)
- [Architecture](#-architecture)
- [Features](#-features)
- [Tech Stack](#-tech-stack)
- [Data Model](#-data-model)
- [AI Classification Logic](#-ai-classification-logic)
- [Project Structure](#-project-structure)
- [Getting Started](#-getting-started)
- [Deployment](#-deployment)
- [Testing](#-testing)
- [Demo Flow](#-demo-flow)
- [Documentation](#-documentation)

---

## 🎯 Overview

This project simulates a real-world **Customer Relationship Management (CRM)** system built entirely on the Salesforce platform. It showcases:

| Capability | Implementation |
|---|---|
| **Custom Data Model** | 4 custom objects with relationships |
| **AI-Like Logic** | Keyword-based priority classification |
| **Automation** | Triggers, batch processing, validation rules |
| **Frontend** | 3 Lightning Web Components with premium UI |
| **Integration** | REST API callout for notifications |
| **Testing** | 6 test classes with 75%+ code coverage |
| **DevOps** | SFDX project with Git version control |

---

## 🏗 Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                      SMART CRM SYSTEM                           │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│  ┌──────────┐    ┌──────────────────┐    ┌──────────────────┐  │
│  │ Customer  │───▶│  Service Case    │───▶│  Agent           │  │
│  │ (Custom)  │    │  + AI Priority   │    │  (Custom)        │  │
│  └──────────┘    │  + Auto-Assign   │    └──────────────────┘  │
│                  └────────┬─────────┘                           │
│                           │                                     │
│              ┌────────────┼────────────┐                       │
│              ▼            ▼            ▼                       │
│     ┌──────────────┐ ┌─────────┐ ┌─────────────┐             │
│     │ Approval     │ │Feedback │ │ Notification│             │
│     │ Process      │ │(Custom) │ │ REST API    │             │
│     └──────────────┘ └─────────┘ └─────────────┘             │
│                                                                 │
├─────────────────────────────────────────────────────────────────┤
│ LWC FRONTEND                                                    │
│  📊 Dashboard  │  ➕ Case Form  │  🏷️ Status Badge            │
├─────────────────────────────────────────────────────────────────┤
│ APEX BACKEND                                                    │
│  🧠 AI Classifier │ 🔄 Assignment │ ⏰ Batch │ 📡 Callout     │
└─────────────────────────────────────────────────────────────────┘
```

### Data Flow

```
Customer → Creates Case → AI Classifier Sets Priority → Agent Assigned
    → Agent Works on Case → Case Resolved → Notification Sent
    → Customer Submits Feedback → Dashboard Updates
```

---

## ✨ Features

### 🧠 AI-Powered Priority Classification
- Scans case Subject and Description for keywords
- **High Priority**: "urgent", "critical", "error", "failure", "crash", "down", "emergency", "outage"
- **Medium Priority**: "delay", "issue", "problem", "slow", "bug", "incorrect"
- Weighted scoring system (0-100 confidence score)
- Fully modular and reusable `CasePriorityClassifier` class

### 🤝 Intelligent Agent Assignment
- Least-loaded algorithm: assigns to agent with fewest open cases
- Only considers available agents (`Is_Available__c = true`)
- Automatically decrements agent load when cases are resolved

### ⚡ Automation
- **Trigger**: Single trigger per object pattern with handler class
- **Batch Job**: Auto-escalates stale cases (24+ hours in "New" status)
- **Validation Rules**: Required description, resolution notes on resolve, rating range
- **Recursion Guard**: Prevents infinite trigger loops

### 🎨 Premium LWC Dashboard
- **5 Summary Cards**: Total, New, In Progress, Escalated, Resolved
- **Priority Breakdown**: Color-coded with animated progress bars
- **Recent Cases Table**: Sortable datatable with relationship data
- Gradient cards with hover animations
- Real-time refresh capability

### 📡 REST API Integration
- `@future(callout=true)` for async notification delivery
- Structured JSON payloads for email/SMS services
- Named Credential support for secure authentication
- Mock class for test coverage

---

## 🛠 Tech Stack

| Technology | Usage |
|---|---|
| **Salesforce Platform** | Core CRM platform |
| **Apex** | Server-side logic, triggers, batch processing |
| **LWC** | Frontend components |
| **SOQL** | Database queries |
| **SLDS** | Salesforce Lightning Design System |
| **Salesforce CLI** | Development and deployment |
| **Git/GitHub** | Version control |

---

## 📊 Data Model

### Entity Relationship Diagram

```
┌─────────────────┐        ┌────────────────────┐        ┌──────────────┐
│   Customer__c   │        │  Service_Case__c   │        │   Agent__c   │
├─────────────────┤        ├────────────────────┤        ├──────────────┤
│ Name (AutoNum)  │◄──LK──│ Customer__c (LK)   │  LK──▶│ Name         │
│ Email__c        │        │ Assigned_Agent__c   │        │ Email__c     │
│ Phone__c        │        │ Subject__c          │        │ Specializ.   │
│ Company__c      │        │ Description__c      │        │ Is_Available │
│ Status__c       │        │ Priority__c (AI)    │        │ Cases_Assign │
│                 │        │ Status__c           │        └──────────────┘
│                 │        │ AI_Pred_Score__c    │
│                 │        │ Resolution_Notes__c │
│                 │        │ Resolved_Date__c    │
│                 │        └────────┬───────────┘
│                 │                 │ MD
│                 │        ┌────────▼───────────┐
│                 │        │   Feedback__c      │
│                 │        ├────────────────────┤
│                 │        │ Case__c (MD)       │
│                 │        │ Rating__c (1-5)    │
│                 │        │ Comments__c        │
│                 │        │ Submitted_Date__c  │
│                 │        └────────────────────┘
```

**LK** = Lookup Relationship  |  **MD** = Master-Detail Relationship

---

## 🧠 AI Classification Logic

```
┌──────────────────────────────────────────┐
│         CasePriorityClassifier           │
├──────────────────────────────────────────┤
│                                          │
│  Input: Subject + Description            │
│          ↓                               │
│  Convert to lowercase                    │
│          ↓                               │
│  Scan for HIGH keywords (20 pts each)    │
│  Scan for MEDIUM keywords (8 pts each)   │
│          ↓                               │
│  Calculate total score (cap at 100)      │
│          ↓                               │
│  Score ≥ 30  → HIGH priority             │
│  Score 10-29 → MEDIUM priority           │
│  Score < 10  → LOW priority              │
│          ↓                               │
│  Output: PredictionResult                │
│    { priority: "High", score: 73 }       │
└──────────────────────────────────────────┘
```

---

## 📁 Project Structure

```
Capstone-pe4/
├── sfdx-project.json          # SFDX project config
├── .gitignore                 # Git ignore rules
├── .forceignore               # Salesforce deploy ignore
├── README.md                  # This file
├── config/
│   └── project-scratch-def.json
├── docs/
│   ├── ARCHITECTURE.md        # System design details
│   ├── DATA_MODEL.md          # Object & field docs
│   ├── SETUP_GUIDE.md         # Step-by-step setup
│   └── DEMO_FLOW.md           # Demo instructions
├── scripts/
│   └── seed-data.apex         # Sample data script
└── force-app/main/default/
    ├── objects/               # 4 custom objects + fields
    ├── classes/               # 7 Apex classes + 7 test classes
    ├── triggers/              # 1 trigger (CaseTrigger)
    ├── lwc/                   # 3 LWC components
    ├── applications/          # Smart CRM app
    ├── tabs/                  # 4 custom tabs
    └── permissionsets/        # Smart CRM User permission set
```

---

## 🚀 Getting Started

### Prerequisites

1. **Salesforce Developer Account** (free)
   → Sign up at [developer.salesforce.com/signup](https://developer.salesforce.com/signup)

2. **Salesforce CLI** installed
   → [Install Guide](https://developer.salesforce.com/tools/salesforcecli)

3. **Visual Studio Code** with Salesforce Extension Pack
   → [VS Code](https://code.visualstudio.com/) + [Salesforce Extensions](https://marketplace.visualstudio.com/items?itemName=salesforce.salesforcedx-vscode)

4. **Git** installed
   → [Git Downloads](https://git-scm.com/downloads)

### Quick Start

```bash
# 1. Clone the repository
git clone https://github.com/YOUR_USERNAME/ai-smart-crm.git
cd ai-smart-crm

# 2. Authorize your Salesforce org
sf org login web --alias my-crm-org --set-default

# 3. Deploy to your org
sf project deploy start --target-org my-crm-org

# 4. Assign the permission set
sf org assign permset --name Smart_CRM_User --target-org my-crm-org

# 5. Load sample data
sf apex run --file scripts/seed-data.apex --target-org my-crm-org

# 6. Open the org
sf org open --target-org my-crm-org
```

📖 See [docs/SETUP_GUIDE.md](docs/SETUP_GUIDE.md) for detailed step-by-step instructions.

---

## 🧪 Testing

```bash
# Run all tests with code coverage
sf apex run test --target-org my-crm-org --code-coverage --result-format human --wait 10

# Run a specific test class
sf apex run test --target-org my-crm-org --tests CasePriorityClassifierTest --wait 10
```

### Test Classes

| Test Class | Covers | Tests |
|---|---|---|
| `CasePriorityClassifierTest` | AI Classifier | 8 tests: High/Medium/Low keywords, null input, bulk, case-insensitive |
| `CaseAssignmentHandlerTest` | Agent Assignment | 4 tests: Least-loaded, no agents, decrement |
| `CaseTriggerHandlerTest` | Trigger Handler | 5 tests: Insert, update, reclassify, resolve, bulk 200 |
| `NotificationServiceTest` | REST Callout | 4 tests: Success, server error, resolution notification |
| `CaseBatchProcessorTest` | Batch Processor | 4 tests: Escalate stale, ignore recent, schedulable, priority bump |
| `CaseDashboardControllerTest` | Dashboard Controller | 3 tests: Summary, recent cases, agents list |

---

## 🎬 Demo Flow

```
1. Open Smart CRM app in Salesforce
2. Navigate to the Case Dashboard (LWC)
3. Click "Create New Service Case"
4. Fill in:
   - Customer: Select from dropdown
   - Subject: "Urgent server crash"
   - Description: "Critical error causing system failure and outage"
5. Submit → See AI set priority to HIGH (Score: 73/100)
6. Verify agent was auto-assigned
7. Navigate to the case record → Set Status to "Resolved"
8. Add Resolution Notes → Save
9. Notification callout fires (check debug logs)
10. Go to Feedback tab → Create feedback for the resolved case
11. Return to Dashboard → See updated counts
```

📖 See [docs/DEMO_FLOW.md](docs/DEMO_FLOW.md) for the full demo script.

---

## 📚 Documentation

| Document | Description |
|---|---|
| [ARCHITECTURE.md](docs/ARCHITECTURE.md) | System design, component interactions |
| [DATA_MODEL.md](docs/DATA_MODEL.md) | Objects, fields, relationships explained |
| [SETUP_GUIDE.md](docs/SETUP_GUIDE.md) | Step-by-step: org creation → deployment |
| [DEMO_FLOW.md](docs/DEMO_FLOW.md) | How to demonstrate the full flow |

---

## 📄 License

This project is licensed under the MIT License.

---

## 🙏 Acknowledgments

- Salesforce Platform Documentation
- Lightning Web Components Developer Guide
- Apex Developer Guide

---

*Built with ❤️ as a Salesforce Capstone Project*
