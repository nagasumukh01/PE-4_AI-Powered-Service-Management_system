/**
 * CaseBatchProcessorTest - Test class for the Batch Processor
 * 
 * Tests the batch escalation of stale cases.
 * 
 * @author  Smart CRM Team
 * @version 1.0
 */
@isTest
private class CaseBatchProcessorTest {
    
    @TestSetup
    static void setupData() {
        // Create customer
        Customer__c customer = new Customer__c(
            Email__c = 'batch.test@example.com',
            Company__c = 'Batch Test Corp',
            Status__c = 'Active'
        );
        insert customer;
        
        // Create agent
        Agent__c agent = new Agent__c(
            Name = 'Batch Test Agent',
            Email__c = 'batchagent@company.com',
            Specialization__c = 'General',
            Is_Available__c = true,
            Cases_Assigned__c = 0
        );
        insert agent;
    }
    
    /**
     * Test: Batch should escalate stale 'New' cases
     */
    @isTest
    static void testBatchEscalatesStaleCases() {
        Customer__c customer = [SELECT Id FROM Customer__c LIMIT 1];
        
        // Create cases
        List<Service_Case__c> cases = new List<Service_Case__c>();
        for (Integer i = 0; i < 5; i++) {
            cases.add(new Service_Case__c(
                Subject__c = 'Stale Case ' + i,
                Description__c = 'This case is getting old',
                Customer__c = customer.Id,
                Status__c = 'New'
            ));
        }
        insert cases;
        
        // Manually set CreatedDate to 25 hours ago (using Test.setCreatedDate)
        DateTime pastDate = DateTime.now().addHours(-25);
        for (Service_Case__c sc : cases) {
            Test.setCreatedDate(sc.Id, pastDate);
        }
        
        // Run the batch
        Test.startTest();
        Database.executeBatch(new CaseBatchProcessor(), 200);
        Test.stopTest();
        
        // Verify cases were escalated
        List<Service_Case__c> updatedCases = [
            SELECT Id, Status__c, Priority__c 
            FROM Service_Case__c 
            WHERE Subject__c LIKE 'Stale Case%'
        ];
        
        for (Service_Case__c sc : updatedCases) {
            System.assertEquals('Escalated', sc.Status__c, 'Stale cases should be escalated');
        }
    }
    
    /**
     * Test: Non-stale cases should not be affected
     */
    @isTest
    static void testBatchIgnoresRecentCases() {
        Customer__c customer = [SELECT Id FROM Customer__c LIMIT 1];
        
        // Create a recent case (just now)
        Service_Case__c recentCase = new Service_Case__c(
            Subject__c = 'Recent Case',
            Description__c = 'Just created',
            Customer__c = customer.Id,
            Status__c = 'New'
        );
        insert recentCase;
        
        // Run the batch
        Test.startTest();
        Database.executeBatch(new CaseBatchProcessor(), 200);
        Test.stopTest();
        
        // Verify the recent case was NOT escalated
        recentCase = [SELECT Id, Status__c FROM Service_Case__c WHERE Id = :recentCase.Id];
        System.assertEquals('New', recentCase.Status__c, 'Recent cases should not be escalated');
    }
    
    /**
     * Test: Schedulable execution
     */
    @isTest
    static void testSchedulable() {
        Test.startTest();
        String jobId = System.schedule(
            'Test Case Escalation',
            '0 0 0 * * ?',
            new CaseBatchProcessor()
        );
        Test.stopTest();
        
        // Verify the job was scheduled
        CronTrigger ct = [SELECT Id, State FROM CronTrigger WHERE Id = :jobId];
        System.assertNotEquals(null, ct, 'Scheduled job should exist');
    }
    
    /**
     * Test: Priority bump logic
     */
    @isTest
    static void testPriorityBump() {
        Customer__c customer = [SELECT Id FROM Customer__c LIMIT 1];
        
        // Create a Low priority case
        Service_Case__c lowCase = new Service_Case__c(
            Subject__c = 'Low priority stale',
            Description__c = 'General inquiry that went stale',
            Customer__c = customer.Id,
            Status__c = 'New'
        );
        insert lowCase;
        
        // The trigger may have set the priority; force it to Low
        lowCase.Priority__c = 'Low';
        update lowCase;
        
        // Set created date to past
        Test.setCreatedDate(lowCase.Id, DateTime.now().addHours(-25));
        
        Test.startTest();
        Database.executeBatch(new CaseBatchProcessor(), 200);
        Test.stopTest();
        
        lowCase = [SELECT Id, Priority__c, Status__c FROM Service_Case__c WHERE Id = :lowCase.Id];
        System.assertEquals('Medium', lowCase.Priority__c, 'Low should be bumped to Medium');
        System.assertEquals('Escalated', lowCase.Status__c, 'Status should be Escalated');
    }
}
