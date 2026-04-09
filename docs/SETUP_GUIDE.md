# 📖 Setup Guide — AI-Powered Smart CRM

> Step-by-step instructions to set up and deploy the project from scratch.  
> Estimated time: **30-45 minutes**

---

## Step 1: Create a Salesforce Developer Account (FREE)

1. Go to [developer.salesforce.com/signup](https://developer.salesforce.com/signup)
2. Fill in all fields:
   - First Name, Last Name
   - Email (use a valid email — verification required)
   - Role: Developer
   - Company: Your name or school
   - Country
   - Username: This is your **login** (must be email format, e.g., `yourname@smartcrm.dev`)
3. Click **Sign Me Up**
4. Check your email → Click the verification link → Set your password
5. **Save your username and password** — you'll need these to connect

---

## Step 2: Install Salesforce CLI

The Salesforce CLI (`sf`) is the command-line tool to deploy code.

### Windows:
```powershell
# Option A: Download installer
# Go to: https://developer.salesforce.com/tools/salesforcecli
# Download the Windows installer (.exe) and run it

# Option B: Using npm (if you have Node.js)
npm install -g @salesforce/cli
```

### Verify installation:
```powershell
sf --version
# Should show: @salesforce/cli/X.X.X ...
```

---

## Step 3: Install Visual Studio Code + Salesforce Extensions

1. Download VS Code: [code.visualstudio.com](https://code.visualstudio.com/)
2. Open VS Code → Extensions (Ctrl+Shift+X)
3. Search and install: **"Salesforce Extension Pack"**
   - This installs: Apex, LWC, SOQL, and deployment tools
4. Also install: **"Apex PMD"** (optional, helps with code quality)

---

## Step 4: Clone the Project

```powershell
# Navigate to where you want the project
cd C:\Users\YourName\Desktop

# Clone from GitHub (replace with your repo URL)
git clone https://github.com/YOUR_USERNAME/Capstone-pe4.git

# Open in VS Code
cd Capstone-pe4
code .
```

If you already have the project folder, just open it in VS Code.

---

## Step 5: Authorize Your Salesforce Org

This connects your local project to your Salesforce Developer Org.

```powershell
# Open a terminal in VS Code (Ctrl+`)

# Authorize the org (opens a browser login page)
sf org login web --alias my-crm-org --set-default

# This will:
# 1. Open your browser
# 2. Ask you to log into Salesforce
# 3. Click "Allow" to grant access
# 4. You'll see "Authentication Successful" in the terminal
```

### Verify the connection:
```powershell
sf org list
# Should show your org with alias "my-crm-org"
```

---

## Step 6: Deploy the Project

```powershell
# Deploy all metadata to your org
sf project deploy start --target-org my-crm-org

# Wait for it to complete (usually 1-3 minutes)
# You should see: "Deploy Succeeded"
```

### If you get errors:
- Check the error message — it usually tells you exactly which file has an issue
- Common first deployment issues:
  - **Validation Rule errors**: The `Require_Description` rule may block test data. The test classes handle this.
  - **Field dependency errors**: Objects deploy in alphabetical order, but relationships need the referenced object first. Re-running the deploy usually fixes this.

---

## Step 7: Assign the Permission Set

```powershell
# Give yourself access to all Smart CRM objects and fields
sf org assign permset --name Smart_CRM_User --target-org my-crm-org
```

---

## Step 8: Load Sample Data

```powershell
# Run the seed data script to create test records
sf apex run --file scripts/seed-data.apex --target-org my-crm-org
```

This creates:
- 5 sample customers
- 3 agents (with different specializations)
- 5 sample service cases (with AI classification)

---

## Step 9: Open Your Org and Explore

```powershell
# Open the org in your browser
sf org open --target-org my-crm-org
```

### Navigate to the Smart CRM app:
1. Click the **App Launcher** (grid icon, top-left)
2. Search for **"Smart CRM"**
3. Click on it

### You should see tabs for:
- Home
- Customers
- Service Cases
- Agents
- Feedback

---

## Step 10: Add LWC to App Page (Manual Step)

The LWC components need to be placed on a Lightning page:

1. Go to **Setup** → Search "App Builder" → Click **Lightning App Builder**
2. Click **New** → **App Page** → Enter name: "Smart CRM Dashboard" → **One Region** layout
3. In the component panel (left), search for:
   - **Case Dashboard** — drag it to the page
   - **Case Creation Form** — drag it below the dashboard
4. Click **Save** → **Activate** → Choose "Smart CRM" app → **Save**
5. Click **Back** to exit App Builder

Now the Dashboard tab in Smart CRM shows your components!

---

## Step 11: Configure Approval Process (Optional, Manual Step)

For high-priority case approval:

1. Go to **Setup** → Search "Approval Processes"
2. Select object: **Service Case**
3. Click **Create New Approval Process** → **Use Jump Start Wizard**
4. Configure:
   - **Name**: High Priority Case Approval
   - **Entry Criteria**: `Priority__c EQUALS High`
   - **Approver**: Select yourself (for demo) or a manager role
5. Set **Final Approval Actions**:
   - Field Update: Status → "In Progress"
6. Set **Final Rejection Actions**:
   - Field Update: Status → "Closed"
7. **Activate** the approval process

---

## Step 12: Set Up Remote Site Setting (For REST Callout)

The NotificationService makes HTTP callouts. Salesforce blocks external URLs by default.

1. Go to **Setup** → Search "Remote Site Settings"
2. Click **New Remote Site**
3. Fill in:
   - **Remote Site Name**: `Notification_API`
   - **Remote Site URL**: `https://api.example.com`
   - **Active**: ✅
4. Click **Save**

> **Note**: For a real demo, you can use a free webhook service like [webhook.site](https://webhook.site) to receive and view the notification payloads. Replace the URL in `NotificationService.cls` with your webhook URL.

---

## Step 13: Schedule the Batch Job (Optional)

To automatically escalate stale cases:

```powershell
# Run in Anonymous Apex (Setup → Developer Console → Debug → Open Execute Anonymous)
CaseBatchProcessor.scheduleHourly();
```

Or via CLI:
```powershell
sf apex run --target-org my-crm-org
# Then type: CaseBatchProcessor.scheduleHourly();
# Press Ctrl+D to execute
```

---

## Step 14: Run Tests

```powershell
# Run all tests
sf apex run test --target-org my-crm-org --code-coverage --result-format human --wait 10

# Check that all tests pass and coverage is ≥ 75%
```

---

## 🎉 You're Done!

Your Smart CRM is fully deployed and ready for demonstration. See [DEMO_FLOW.md](DEMO_FLOW.md) for the full demo script.

---

## Troubleshooting

| Issue | Solution |
|---|---|
| `sf: command not found` | Reinstall Salesforce CLI, restart terminal |
| `ERROR: This command requires a project` | Make sure you're in the project root (contains `sfdx-project.json`) |
| `FIELD_INTEGRITY_EXCEPTION` | Dependent object may not be deployed yet. Run deploy again. |
| `CANNOT_INSERT_UPDATE_ACTIVATE_ENTITY` | Check validation rules — description may be missing |
| `No available agents` | Run the seed data script to create agents first |
| LWC not showing | Ensure you added it to a Lightning App Page (Step 10) |
