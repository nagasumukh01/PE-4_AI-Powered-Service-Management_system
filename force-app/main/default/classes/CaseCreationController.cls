/**
 * CaseCreationController - Apex controller for the caseCreationForm LWC
 * 
 * Handles the server-side logic for creating new Service Cases from the
 * Lightning Web Component form. Returns the created case with its
 * AI-predicted priority for user feedback.
 * 
 * @author  Smart CRM Team
 * @version 1.0
 */
public with sharing class CaseCreationController {
    
    /**
     * Creates a new Service Case record.
     * The trigger will automatically:
     * 1. Classify the priority using AI keywords
     * 2. Assign an available agent
     * 
     * @param subject     The case subject
     * @param description The case description
     * @param customerId  The Id of the Customer__c record
     * @return The newly created Service_Case__c with all fields populated
     */
    @AuraEnabled
    public static Service_Case__c createCase(String subject, String description, Id customerId) {
        // Validate inputs
        if (String.isBlank(subject)) {
            throw new AuraHandledException('Subject is required.');
        }
        if (String.isBlank(description)) {
            throw new AuraHandledException('Description is required.');
        }
        if (customerId == null) {
            throw new AuraHandledException('Please select a customer.');
        }
        
        // Create the case record
        Service_Case__c newCase = new Service_Case__c(
            Subject__c = subject,
            Description__c = description,
            Customer__c = customerId,
            Status__c = 'New'
        );
        
        try {
            insert newCase;
            
            // Re-query to get all populated fields (including auto-number Name,
            // AI-set Priority, and assigned agent)
            newCase = [
                SELECT Id, Name, Subject__c, Description__c, Priority__c, 
                       Status__c, AI_Prediction_Score__c, Customer__c,
                       Assigned_Agent__c, Assigned_Agent__r.Name
                FROM Service_Case__c
                WHERE Id = :newCase.Id
            ];
            
            return newCase;
            
        } catch (DmlException e) {
            throw new AuraHandledException('Error creating case: ' + e.getMessage());
        }
    }
    
    /**
     * Returns a list of active customers for the lookup dropdown.
     * 
     * @return List of active Customer__c records
     */
    @AuraEnabled(cacheable=true)
    public static List<Customer__c> getActiveCustomers() {
        return [
            SELECT Id, Name, Email__c, Company__c
            FROM Customer__c
            WHERE Status__c = 'Active'
            ORDER BY Name ASC
            LIMIT 200
        ];
    }
}
