# 🎬 Demo Flow — AI-Powered Smart CRM

> Use this script to demonstrate the complete end-to-end flow of the Smart CRM system.  
> Estimated demo time: **10-15 minutes**

---

## Prerequisites

Before the demo, ensure:
- [x] Project is deployed to your Salesforce org
- [x] Permission set is assigned
- [x] Sample data is loaded (run `scripts/seed-data.apex`)
- [x] LWC components are on a Lightning App Page
- [x] Open the org: `sf org open --target-org my-crm-org`

---

## Demo Script

### 🎯 Part 1: Open the Smart CRM App (1 min)

1. Click the **App Launcher** (9-dot grid icon, top-left corner)
2. Type **"Smart CRM"** and select it
3. Point out the navigation tabs: **Home, Customers, Service Cases, Agents, Feedback**

> **Talking Point**: "This is our AI-powered CRM built entirely on Salesforce. It includes 4 custom objects, AI-driven priority prediction, and intelligent agent assignment."

---

### 🎯 Part 2: Review Existing Data (2 min)

1. Click the **Customers** tab → Show the list of sample customers
2. Click on a customer → Show the record detail page with related cases
3. Click the **Agents** tab → Show agents with different specializations and availability
4. Point out the **Cases Assigned** field — this drives the load-balancing algorithm

> **Talking Point**: "Each agent has a specialization and a case count. Our assignment algorithm always picks the agent with the fewest open cases."

---

### 🎯 Part 3: Navigate to the Dashboard (2 min)

1. Navigate to the **Dashboard** page (Lightning App Page with LWC)
2. Point out the **5 summary cards**:
   - Total Cases, New, In Progress, Escalated, Resolved
3. Show the **Priority Breakdown** section:
   - 🔴 High, 🟡 Medium, 🟢 Low with progress bars
4. Scroll down to the **Recent Cases Table**:
   - Sortable columns, AI Score column, Customer and Agent names

> **Talking Point**: "This dashboard is built with Lightning Web Components. It shows real-time metrics and is fully responsive. Notice the gradient cards and smooth animations."

---

### 🎯 Part 4: Create a HIGH Priority Case (3 min) ⭐

This is the **highlight** of the demo!

1. On the dashboard page, find the **"Create New Service Case"** component
2. Fill in the form:
   - **Customer**: Select "CUST-0001 — Acme Corporation"
   - **Subject**: `"Urgent server crash affecting all users"`
   - **Description**: `"Critical error on production server. The system went down this morning with a failure message. All users are experiencing outage. This is an emergency and we need immediate help."`
3. Point out the **AI Tip** text below the form
4. Click **Create Case**

5. **Show the result**:
   - 🎉 Success banner appears with animation
   - **Case Number**: CASE-XXXX (auto-generated)
   - **AI Priority**: 🔴 **HIGH** (because of keywords: urgent, critical, crash, error, failure, down, outage, emergency)
   - **AI Score**: ~100/100 (high confidence)
   - **Assigned To**: Agent name (least-loaded)

> **Talking Point**: "Watch what happens — the AI classifier in our Apex trigger analyzed the description, found 8 high-priority keywords, and set the priority to HIGH with a 100/100 confidence score. It also automatically assigned the agent with the fewest open cases."

---

### 🎯 Part 5: Create a MEDIUM Priority Case (1 min)

1. Click **"Create Another Case"**
2. Fill in:
   - **Customer**: Select another customer
   - **Subject**: `"Slow page loading"`
   - **Description**: `"The application has a delay when loading the reports page. It takes about 10 seconds. This issue started happening after the last update."`
3. Click **Create Case**
4. Show: AI set priority to **MEDIUM** (keywords: slow, delay, issue)

---

### 🎯 Part 6: Create a LOW Priority Case (1 min)

1. Click **"Create Another Case"**
2. Fill in:
   - **Customer**: Select any customer
   - **Subject**: `"How to export data"`
   - **Description**: `"I would like to know how to export my reports to Excel format. Can you guide me through the steps?"`
3. Click **Create Case**
4. Show: AI set priority to **LOW** (no priority keywords found, score: 0)

> **Talking Point**: "The classifier correctly identified this as a general inquiry with no urgency keywords, setting it to Low priority with 0 confidence score."

---

### 🎯 Part 7: Resolve a Case (2 min)

1. Navigate to **Service Cases** tab
2. Click on the HIGH priority case you created
3. Change the field values:
   - **Status**: `Resolved`
   - **Resolution Notes**: `"Server was restarted and the root cause (memory leak) was identified and fixed. Deployed hotfix v2.1.3."`
4. Click **Save**

5. Point out what happened automatically:
   - **Resolved Date** was set to now (by the trigger)
   - **Notification callout** was fired (check Debug Logs)
   - **Agent's Cases Assigned** was decremented

> **Talking Point**: "When a case is resolved, the trigger automatically sets the resolved date, sends an HTTP notification to our external service, and releases the agent's workload slot."

---

### 🎯 Part 8: Submit Feedback (1 min)

1. On the resolved case record, find the **Feedbacks** related list
2. Click **New Feedback**
3. Fill in:
   - **Rating**: `5`
   - **Comments**: `"Excellent support! Issue was resolved quickly and the team was very responsive."`
4. Click **Save**

> **Talking Point**: "Customers can submit feedback linked to their resolved cases. The rating (1-5) is enforced by a validation rule."

---

### 🎯 Part 9: Refresh the Dashboard (1 min)

1. Navigate back to the **Dashboard** page
2. Click the **Refresh** button
3. Show the updated counts:
   - Total cases increased
   - Resolved count increased
   - Priority breakdown changed

---

### 🎯 Part 10: Show the Code (2 min)

Open VS Code and briefly show:
1. **CasePriorityClassifier.cls** — The AI logic with keyword maps and scoring
2. **CaseTrigger.trigger** — Single trigger, delegates to handler
3. **CaseTriggerHandler.cls** — Before/After insert/update handlers
4. **caseDashboard.html** — LWC template with summary cards

---

## Key Points to Highlight

| Feature | Where It's Demonstrated |
|---|---|
| AI Priority Classification | Creating cases with different keywords |
| Keyword Scoring (0-100) | AI Score on the success screen |
| Intelligent Agent Assignment | Auto-assigned agent shown on case creation |
| Trigger Handler Pattern | All automation fires instantly on save |
| REST API Callout | Notification on case resolution |
| Batch Processing | Scheduled job for stale case escalation |
| Validation Rules | Try saving without description or resolution notes |
| LWC Dashboard | Summary cards, priority bars, data table |
| Master-Detail Relationship | Feedback linked to case |
| Permission Set | All access managed declaratively |

---

## Questions to Prepare For

1. **"Why not use the standard Case object?"**
   → We used a custom object to demonstrate full data model design including custom fields, relationships, and validation rules from scratch.

2. **"Is this real AI?"**
   → It's rule-based keyword classification that simulates AI. In production, you'd integrate with Salesforce Einstein or an external ML model via REST callout.

3. **"Why use @future for notifications?"**
   → Salesforce doesn't allow HTTP callouts in trigger context (synchronous DML). @future runs the callout asynchronously after the transaction completes.

4. **"What about governor limits?"**
   → All code is bulkified (handles 200+ records), uses efficient SOQL, and the batch processor handles background work within limits.
