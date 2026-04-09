/**
 * CaseDashboardControllerTest - Test class for the Dashboard Controller
 * 
 * Tests the aggregate query methods that power the LWC dashboard.
 * 
 * @author  Smart CRM Team
 * @version 1.0
 */
@isTest
private class CaseDashboardControllerTest {
    
    @TestSetup
    static void setupData() {
        // Create customer
        Customer__c customer = new Customer__c(
            Email__c = 'dashboard.test@example.com',
            Company__c = 'Dashboard Test Corp',
            Status__c = 'Active'
        );
        insert customer;
        
        // Create agents
        Agent__c agent = new Agent__c(
            Name = 'Dashboard Agent',
            Email__c = 'dashagent@company.com',
            Specialization__c = 'General',
            Is_Available__c = true,
            Cases_Assigned__c = 0
        );
        insert agent;
        
        // Create cases with different statuses and priorities
        List<Service_Case__c> cases = new List<Service_Case__c>{
            new Service_Case__c(
                Subject__c = 'Urgent crash',
                Description__c = 'Critical error causing system failure',
                Customer__c = customer.Id,
                Status__c = 'New'
            ),
            new Service_Case__c(
                Subject__c = 'Slow performance',
                Description__c = 'Application has a delay loading',
                Customer__c = customer.Id,
                Status__c = 'New'
            ),
            new Service_Case__c(
                Subject__c = 'General question',
                Description__c = 'How do I export data?',
                Customer__c = customer.Id,
                Status__c = 'New'
            )
        };
        insert cases;
    }
    
    /**
     * Test: getCaseSummary returns correct counts
     */
    @isTest
    static void testGetCaseSummary() {
        Test.startTest();
        Map<String, Integer> summary = CaseDashboardController.getCaseSummary();
        Test.stopTest();
        
        System.assertNotEquals(null, summary, 'Summary should not be null');
        System.assert(summary.get('total') >= 3, 'Total should be at least 3');
        System.assert(summary.containsKey('new_count'), 'Should contain new_count key');
        System.assert(summary.containsKey('high'), 'Should contain high key');
        System.assert(summary.containsKey('medium'), 'Should contain medium key');
        System.assert(summary.containsKey('low'), 'Should contain low key');
    }
    
    /**
     * Test: getRecentCases returns a list of cases
     */
    @isTest
    static void testGetRecentCases() {
        Test.startTest();
        List<Service_Case__c> cases = CaseDashboardController.getRecentCases();
        Test.stopTest();
        
        System.assert(cases.size() >= 3, 'Should return at least 3 cases');
        // Verify ordering (most recent first)
        if (cases.size() >= 2) {
            System.assert(
                cases[0].CreatedDate >= cases[1].CreatedDate,
                'Cases should be ordered by CreatedDate DESC'
            );
        }
    }
    
    /**
     * Test: getAgents returns agents
     */
    @isTest
    static void testGetAgents() {
        Test.startTest();
        List<Agent__c> agents = CaseDashboardController.getAgents();
        Test.stopTest();
        
        System.assert(agents.size() >= 1, 'Should return at least 1 agent');
    }
}
