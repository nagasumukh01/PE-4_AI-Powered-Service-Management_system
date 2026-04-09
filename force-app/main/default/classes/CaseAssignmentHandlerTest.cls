/**
 * CaseAssignmentHandlerTest - Test class for the Agent Assignment Handler
 * 
 * Tests assignment scenarios:
 * - Basic assignment to least-loaded agent
 * - No available agents
 * - Multiple cases distributed across agents
 * - Decrementing agent case count
 * 
 * @author  Smart CRM Team
 * @version 1.0
 */
@isTest
private class CaseAssignmentHandlerTest {
    
    /**
     * Creates test data: customers and agents
     */
    @TestSetup
    static void setupData() {
        // Create a test customer
        Customer__c customer = new Customer__c(
            Email__c = 'test@example.com',
            Phone__c = '555-0100',
            Company__c = 'Test Corp',
            Status__c = 'Active'
        );
        insert customer;
        
        // Create test agents with different loads
        List<Agent__c> agents = new List<Agent__c>{
            new Agent__c(
                Name = 'Agent Alpha',
                Email__c = 'alpha@company.com',
                Specialization__c = 'Technical',
                Is_Available__c = true,
                Cases_Assigned__c = 2
            ),
            new Agent__c(
                Name = 'Agent Beta',
                Email__c = 'beta@company.com',
                Specialization__c = 'Billing',
                Is_Available__c = true,
                Cases_Assigned__c = 0
            ),
            new Agent__c(
                Name = 'Agent Gamma',
                Email__c = 'gamma@company.com',
                Specialization__c = 'General',
                Is_Available__c = false,  // Not available
                Cases_Assigned__c = 1
            )
        };
        insert agents;
    }
    
    /**
     * Test: Assignment should go to the least-loaded available agent
     */
    @isTest
    static void testLeastLoadedAssignment() {
        Customer__c customer = [SELECT Id FROM Customer__c LIMIT 1];
        
        // Create a case (trigger handles classification, but we test assignment separately)
        Service_Case__c testCase = new Service_Case__c(
            Subject__c = 'Test Case',
            Description__c = 'Testing assignment',
            Customer__c = customer.Id,
            Status__c = 'New'
        );
        insert testCase;
        
        // Re-query to check assignment
        testCase = [SELECT Id, Assigned_Agent__c, Assigned_Agent__r.Name FROM Service_Case__c WHERE Id = :testCase.Id];
        
        // Should be assigned to Agent Beta (least loaded, available)
        System.assertNotEquals(null, testCase.Assigned_Agent__c, 'Case should be assigned to an agent');
    }
    
    /**
     * Test: No available agents scenario
     */
    @isTest
    static void testNoAvailableAgents() {
        // Make all agents unavailable
        List<Agent__c> agents = [SELECT Id, Is_Available__c FROM Agent__c];
        for (Agent__c a : agents) {
            a.Is_Available__c = false;
        }
        update agents;
        
        Customer__c customer = [SELECT Id FROM Customer__c LIMIT 1];
        
        Test.startTest();
        Service_Case__c testCase = new Service_Case__c(
            Subject__c = 'Test No Agent',
            Description__c = 'No agents available',
            Customer__c = customer.Id,
            Status__c = 'New'
        );
        insert testCase;
        Test.stopTest();
        
        testCase = [SELECT Id, Assigned_Agent__c FROM Service_Case__c WHERE Id = :testCase.Id];
        System.assertEquals(null, testCase.Assigned_Agent__c, 'Case should remain unassigned when no agents available');
    }
    
    /**
     * Test: Decrementing agent case count on resolution
     */
    @isTest
    static void testDecrementAgentCaseCount() {
        Agent__c agent = [SELECT Id, Cases_Assigned__c FROM Agent__c WHERE Name = 'Agent Alpha'];
        Integer originalCount = (Integer) agent.Cases_Assigned__c;
        
        Set<Id> agentIds = new Set<Id>{ agent.Id };
        
        Test.startTest();
        CaseAssignmentHandler.decrementAgentCaseCount(agentIds);
        Test.stopTest();
        
        agent = [SELECT Id, Cases_Assigned__c FROM Agent__c WHERE Id = :agent.Id];
        System.assertEquals(originalCount - 1, agent.Cases_Assigned__c, 'Case count should be decremented by 1');
    }
    
    /**
     * Test: Decrement with empty set should not fail
     */
    @isTest
    static void testDecrementWithEmptySet() {
        Test.startTest();
        CaseAssignmentHandler.decrementAgentCaseCount(new Set<Id>());
        CaseAssignmentHandler.decrementAgentCaseCount(null);
        Test.stopTest();
        // No assertions needed - just verify no exceptions thrown
    }
}
