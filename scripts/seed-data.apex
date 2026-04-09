/**
 * seed-data.apex - Sample Data Seed Script
 * 
 * Run this in Anonymous Apex to populate your org with test data:
 *   sf apex run --file scripts/seed-data.apex --target-org my-crm-org
 * 
 * Creates:
 *   - 5 Customers
 *   - 3 Agents
 *   - 5 Service Cases (with AI classification & agent assignment)
 */

// ─── Step 1: Create Customers ───────────────────────────────────
System.debug('🏗 Creating customers...');

List<Customer__c> customers = new List<Customer__c>{
    new Customer__c(
        Email__c = 'john.doe@acmecorp.com',
        Phone__c = '555-0101',
        Company__c = 'Acme Corporation',
        Status__c = 'Active'
    ),
    new Customer__c(
        Email__c = 'jane.smith@globex.com',
        Phone__c = '555-0102',
        Company__c = 'Globex Industries',
        Status__c = 'Active'
    ),
    new Customer__c(
        Email__c = 'bob.wilson@initech.com',
        Phone__c = '555-0103',
        Company__c = 'Initech Solutions',
        Status__c = 'Active'
    ),
    new Customer__c(
        Email__c = 'alice.johnson@hooli.com',
        Phone__c = '555-0104',
        Company__c = 'Hooli Technologies',
        Status__c = 'Active'
    ),
    new Customer__c(
        Email__c = 'charlie.brown@piedpiper.com',
        Phone__c = '555-0105',
        Company__c = 'Pied Piper',
        Status__c = 'Active'
    )
};
insert customers;
System.debug('✅ Created ' + customers.size() + ' customers');

// ─── Step 2: Create Agents ──────────────────────────────────────
System.debug('🏗 Creating agents...');

List<Agent__c> agents = new List<Agent__c>{
    new Agent__c(
        Name = 'Sarah Connor',
        Email__c = 'sarah.connor@smartcrm.com',
        Specialization__c = 'Technical',
        Is_Available__c = true,
        Cases_Assigned__c = 0
    ),
    new Agent__c(
        Name = 'James Bond',
        Email__c = 'james.bond@smartcrm.com',
        Specialization__c = 'Billing',
        Is_Available__c = true,
        Cases_Assigned__c = 0
    ),
    new Agent__c(
        Name = 'Diana Prince',
        Email__c = 'diana.prince@smartcrm.com',
        Specialization__c = 'General',
        Is_Available__c = true,
        Cases_Assigned__c = 0
    )
};
insert agents;
System.debug('✅ Created ' + agents.size() + ' agents');

// ─── Step 3: Create Service Cases ───────────────────────────────
// Note: The trigger will automatically:
//   1. Classify priority using AI keywords
//   2. Assign an agent using least-loaded algorithm
System.debug('🏗 Creating service cases (AI will classify & assign)...');

List<Service_Case__c> cases = new List<Service_Case__c>{
    // Case 1: Should be HIGH priority (urgent, critical, failure)
    new Service_Case__c(
        Subject__c = 'Urgent: Production server failure',
        Description__c = 'Critical production outage. The main application server has crashed and all users are unable to access the system. This is an emergency and needs immediate attention. Error logs show memory failure.',
        Customer__c = customers[0].Id,
        Status__c = 'New'
    ),
    // Case 2: Should be MEDIUM priority (slow, delay)
    new Service_Case__c(
        Subject__c = 'Slow report generation',
        Description__c = 'Reports are taking much longer than usual to generate. There seems to be a delay of about 30 seconds for each report. This issue started after the last deployment.',
        Customer__c = customers[1].Id,
        Status__c = 'New'
    ),
    // Case 3: Should be LOW priority (no keywords)
    new Service_Case__c(
        Subject__c = 'Feature request: Dark mode',
        Description__c = 'We would love to have a dark mode option in the application. Many of our team members prefer working with darker color schemes, especially during evening hours.',
        Customer__c = customers[2].Id,
        Status__c = 'New'
    ),
    // Case 4: Should be HIGH priority (error, crash)
    new Service_Case__c(
        Subject__c = 'Login page shows error',
        Description__c = 'Users are getting a crash when trying to log in through the mobile app. The error message says "Authentication Failed" even with correct credentials. This is affecting multiple users.',
        Customer__c = customers[3].Id,
        Status__c = 'New'
    ),
    // Case 5: Should be MEDIUM priority (bug, incorrect)
    new Service_Case__c(
        Subject__c = 'Invoice calculations incorrect',
        Description__c = 'The invoice totals are showing incorrect amounts. There seems to be a bug in the tax calculation module. The problem appears when applying discount codes.',
        Customer__c = customers[4].Id,
        Status__c = 'New'
    )
};
insert cases;
System.debug('✅ Created ' + cases.size() + ' service cases');

// ─── Step 4: Verify AI Classification ──────────────────────────
System.debug('\n📊 Verifying AI Classification Results:');
System.debug('─────────────────────────────────────────');

List<Service_Case__c> createdCases = [
    SELECT Name, Subject__c, Priority__c, AI_Prediction_Score__c, 
           Status__c, Assigned_Agent__r.Name
    FROM Service_Case__c
    WHERE Id IN :cases
    ORDER BY Name ASC
];

for (Service_Case__c sc : createdCases) {
    System.debug(sc.Name + ' | Priority: ' + sc.Priority__c 
        + ' | AI Score: ' + sc.AI_Prediction_Score__c 
        + ' | Agent: ' + (sc.Assigned_Agent__r != null ? sc.Assigned_Agent__r.Name : 'Unassigned')
        + ' | Subject: ' + sc.Subject__c);
}

System.debug('\n🎉 Seed data loaded successfully!');
System.debug('Open the Smart CRM app to see the dashboard.');
