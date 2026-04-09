/**
 * CaseTriggerHandler - Centralized trigger handler for Service_Case__c
 * 
 * Follows the "One Trigger Per Object" best practice pattern.
 * All logic is delegated to this handler class from the CaseTrigger.
 * 
 * TRIGGER EVENTS HANDLED:
 * - beforeInsert:  AI priority classification
 * - afterInsert:   Agent assignment
 * - beforeUpdate:  Re-classify priority if description changed; set resolved date
 * - afterUpdate:   Send notification on resolution; decrement agent count
 * 
 * Includes a recursion guard to prevent infinite loops.
 * 
 * @author  Smart CRM Team
 * @version 1.0
 */
public with sharing class CaseTriggerHandler {
    
    // ─── Recursion Guard ────────────────────────────────────────────────
    // Prevents the trigger from firing recursively (e.g., when we update
    // cases inside the afterInsert to set the agent)
    private static Boolean isExecuting = false;
    
    /**
     * Check and set the recursion guard.
     * @return true if this is a recursive call (should skip), false if first call
     */
    public static Boolean isRecursive() {
        if (isExecuting) {
            return true;
        }
        isExecuting = true;
        return false;
    }
    
    /**
     * Reset the recursion guard. Call this at the end of trigger execution.
     */
    public static void resetRecursion() {
        isExecuting = false;
    }
    
    // ─── Before Insert ──────────────────────────────────────────────────
    /**
     * Runs AI priority classification on all new cases BEFORE they are saved.
     * This sets Priority__c and AI_Prediction_Score__c directly on the records
     * (no DML needed since it's before context).
     * 
     * @param newCases List of Service_Case__c being inserted
     */
    public static void handleBeforeInsert(List<Service_Case__c> newCases) {
        // Use the AI classifier to set priority and confidence score
        CasePriorityClassifier.classifyCases(newCases);
    }
    
    // ─── After Insert ───────────────────────────────────────────────────
    /**
     * Assigns agents to newly created cases AFTER they are saved.
     * Requires after context because we need the record Ids for the
     * assignment handler to query and update.
     * 
     * @param newCases List of Service_Case__c that were just inserted
     */
    public static void handleAfterInsert(List<Service_Case__c> newCases) {
        Set<Id> caseIds = new Set<Id>();
        for (Service_Case__c sc : newCases) {
            caseIds.add(sc.Id);
        }
        
        // Assign agents using least-loaded algorithm
        CaseAssignmentHandler.assignAgents(caseIds);
    }
    
    // ─── Before Update ──────────────────────────────────────────────────
    /**
     * Re-classifies priority if the description is modified.
     * Also sets the Resolved_Date__c when status changes to "Resolved".
     * 
     * @param newCases List of Service_Case__c with new values
     * @param oldMap   Map of old Service_Case__c values (Trigger.oldMap)
     */
    public static void handleBeforeUpdate(List<Service_Case__c> newCases, Map<Id, Service_Case__c> oldMap) {
        List<Service_Case__c> casesToReclassify = new List<Service_Case__c>();
        
        for (Service_Case__c sc : newCases) {
            Service_Case__c oldCase = oldMap.get(sc.Id);
            
            // Re-classify if description has changed
            if (sc.Description__c != oldCase.Description__c) {
                casesToReclassify.add(sc);
            }
            
            // Set resolved date when status changes to Resolved
            if (sc.Status__c == 'Resolved' && oldCase.Status__c != 'Resolved') {
                sc.Resolved_Date__c = DateTime.now();
            }
        }
        
        // Re-classify priorities for modified descriptions
        if (!casesToReclassify.isEmpty()) {
            CasePriorityClassifier.classifyCases(casesToReclassify);
        }
    }
    
    // ─── After Update ───────────────────────────────────────────────────
    /**
     * Handles post-update actions:
     * 1. Sends notification when a case is resolved
     * 2. Decrements the agent's case count when case is resolved/closed
     * 
     * @param newCases List of Service_Case__c with new values
     * @param oldMap   Map of old Service_Case__c values
     */
    public static void handleAfterUpdate(List<Service_Case__c> newCases, Map<Id, Service_Case__c> oldMap) {
        Set<Id> agentIdsToDecrement = new Set<Id>();
        List<Service_Case__c> resolvedCases = new List<Service_Case__c>();
        
        for (Service_Case__c sc : newCases) {
            Service_Case__c oldCase = oldMap.get(sc.Id);
            
            // Check if case was just resolved
            if (sc.Status__c == 'Resolved' && oldCase.Status__c != 'Resolved') {
                resolvedCases.add(sc);
                
                // Track agent for case count decrement
                if (sc.Assigned_Agent__c != null) {
                    agentIdsToDecrement.add(sc.Assigned_Agent__c);
                }
            }
            
            // Also decrement on close (if it wasn't resolved first)
            if (sc.Status__c == 'Closed' && oldCase.Status__c != 'Closed' && oldCase.Status__c != 'Resolved') {
                if (sc.Assigned_Agent__c != null) {
                    agentIdsToDecrement.add(sc.Assigned_Agent__c);
                }
            }
        }
        
        // Send notifications for resolved cases
        for (Service_Case__c rc : resolvedCases) {
            String message = 'Case ' + rc.Name + ' has been resolved. '
                           + 'Subject: ' + rc.Subject__c;
            NotificationService.sendNotification(message);
        }
        
        // Decrement agent case counts
        if (!agentIdsToDecrement.isEmpty()) {
            CaseAssignmentHandler.decrementAgentCaseCount(agentIdsToDecrement);
        }
    }
}
