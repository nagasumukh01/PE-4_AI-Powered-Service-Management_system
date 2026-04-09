/**
 * CaseTriggerHandlerTest - Test class for the Trigger Handler
 * 
 * Tests the complete trigger flow:
 * - Insert: AI classification + agent assignment
 * - Update: Re-classification on description change
 * - Update: Resolved date set on resolution
 * - Bulk: 200 records
 * 
 * @author  Smart CRM Team
 * @version 1.0
 */
@isTest
private class CaseTriggerHandlerTest {
    
    @TestSetup
    static void setupData() {
        // Create customer
        Customer__c customer = new Customer__c(
            Email__c = 'trigger.test@example.com',
            Company__c = 'Trigger Test Corp',
            Status__c = 'Active'
        );
        insert customer;
        
        // Create agents
        List<Agent__c> agents = new List<Agent__c>{
            new Agent__c(
                Name = 'Trigger Agent 1',
                Email__c = 'triggeragent1@company.com',
                Specialization__c = 'Technical',
                Is_Available__c = true,
                Cases_Assigned__c = 0
            ),
            new Agent__c(
                Name = 'Trigger Agent 2',
                Email__c = 'triggeragent2@company.com',
                Specialization__c = 'General',
                Is_Available__c = true,
                Cases_Assigned__c = 0
            )
        };
        insert agents;
    }
    
    /**
     * Test: Insert should trigger AI classification and set priority
     */
    @isTest
    static void testInsertSetsAIPriority() {
        Customer__c customer = [SELECT Id FROM Customer__c LIMIT 1];
        
        Test.startTest();
        Service_Case__c testCase = new Service_Case__c(
            Subject__c = 'Urgent server crash',
            Description__c = 'Critical error causing system failure and outage',
            Customer__c = customer.Id,
            Status__c = 'New'
        );
        insert testCase;
        Test.stopTest();
        
        testCase = [SELECT Id, Priority__c, AI_Prediction_Score__c FROM Service_Case__c WHERE Id = :testCase.Id];
        System.assertEquals('High', testCase.Priority__c, 'AI should classify urgent/critical/error as High');
        System.assertNotEquals(null, testCase.AI_Prediction_Score__c, 'AI score should be set');
        System.assert(testCase.AI_Prediction_Score__c > 0, 'AI score should be positive');
    }
    
    /**
     * Test: Insert should trigger agent assignment
     */
    @isTest
    static void testInsertAssignsAgent() {
        Customer__c customer = [SELECT Id FROM Customer__c LIMIT 1];
        
        Test.startTest();
        Service_Case__c testCase = new Service_Case__c(
            Subject__c = 'General question',
            Description__c = 'How do I use the product?',
            Customer__c = customer.Id,
            Status__c = 'New'
        );
        insert testCase;
        Test.stopTest();
        
        testCase = [SELECT Id, Assigned_Agent__c FROM Service_Case__c WHERE Id = :testCase.Id];
        System.assertNotEquals(null, testCase.Assigned_Agent__c, 'Agent should be assigned after insert');
    }
    
    /**
     * Test: Updating description should re-classify priority
     */
    @isTest
    static void testUpdateReclassifiesPriority() {
        Customer__c customer = [SELECT Id FROM Customer__c LIMIT 1];
        
        // Create a Low priority case
        Service_Case__c testCase = new Service_Case__c(
            Subject__c = 'General question',
            Description__c = 'I have a question about features',
            Customer__c = customer.Id,
            Status__c = 'New'
        );
        insert testCase;
        
        testCase = [SELECT Id, Priority__c FROM Service_Case__c WHERE Id = :testCase.Id];
        System.assertEquals('Low', testCase.Priority__c, 'Initial priority should be Low');
        
        // Update description with high-priority keywords
        Test.startTest();
        testCase.Description__c = 'URGENT: Critical error causing system crash and failure';
        update testCase;
        Test.stopTest();
        
        testCase = [SELECT Id, Priority__c FROM Service_Case__c WHERE Id = :testCase.Id];
        System.assertEquals('High', testCase.Priority__c, 'Priority should be reclassified to High after description change');
    }
    
    /**
     * Test: Setting status to Resolved should set Resolved_Date__c
     */
    @isTest
    static void testResolvedDateSetOnResolution() {
        Customer__c customer = [SELECT Id FROM Customer__c LIMIT 1];
        
        Service_Case__c testCase = new Service_Case__c(
            Subject__c = 'Test resolution',
            Description__c = 'Testing resolved date',
            Customer__c = customer.Id,
            Status__c = 'New'
        );
        insert testCase;
        
        Test.startTest();
        testCase.Status__c = 'Resolved';
        testCase.Resolution_Notes__c = 'Issue was resolved by restarting the server.';
        update testCase;
        Test.stopTest();
        
        testCase = [SELECT Id, Resolved_Date__c FROM Service_Case__c WHERE Id = :testCase.Id];
        System.assertNotEquals(null, testCase.Resolved_Date__c, 'Resolved date should be set when status becomes Resolved');
    }
    
    /**
     * Test: Bulk insert of 200 records should not fail
     */
    @isTest
    static void testBulkInsert() {
        Customer__c customer = [SELECT Id FROM Customer__c LIMIT 1];
        
        List<Service_Case__c> bulkCases = new List<Service_Case__c>();
        for (Integer i = 0; i < 200; i++) {
            bulkCases.add(new Service_Case__c(
                Subject__c = 'Bulk Test Case ' + i,
                Description__c = 'Bulk testing with various keywords. Case number ' + i,
                Customer__c = customer.Id,
                Status__c = 'New'
            ));
        }
        
        Test.startTest();
        insert bulkCases;
        Test.stopTest();
        
        // Verify all cases were created with priorities set
        List<Service_Case__c> createdCases = [
            SELECT Id, Priority__c, AI_Prediction_Score__c 
            FROM Service_Case__c 
            WHERE Subject__c LIKE 'Bulk Test Case%'
        ];
        System.assertEquals(200, createdCases.size(), 'All 200 cases should be created');
        
        for (Service_Case__c sc : createdCases) {
            System.assertNotEquals(null, sc.Priority__c, 'Priority should be set for all bulk cases');
        }
    }
}
