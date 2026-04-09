/**
 * CaseTrigger - Single trigger for Service_Case__c object
 * 
 * BEST PRACTICE: Only ONE trigger per object. All logic is delegated
 * to the CaseTriggerHandler class. This trigger only routes events.
 * 
 * EVENTS:
 * - before insert  → AI priority classification
 * - after insert   → Agent assignment
 * - before update  → Re-classify if description changed, set resolved date
 * - after update   → Send notifications, decrement agent counts
 * 
 * @author  Smart CRM Team
 * @version 1.0
 */
trigger CaseTrigger on Service_Case__c (
    before insert, 
    after insert, 
    before update, 
    after update
) {
    // ─── Recursion Guard ────────────────────────────────────────────
    // Skip if this is a recursive invocation (e.g., from assignment DML)
    if (CaseTriggerHandler.isRecursive()) {
        return;
    }
    
    try {
        // ─── Before Insert ──────────────────────────────────────────
        if (Trigger.isBefore && Trigger.isInsert) {
            CaseTriggerHandler.handleBeforeInsert(Trigger.new);
        }
        
        // ─── After Insert ───────────────────────────────────────────
        if (Trigger.isAfter && Trigger.isInsert) {
            CaseTriggerHandler.handleAfterInsert(Trigger.new);
        }
        
        // ─── Before Update ──────────────────────────────────────────
        if (Trigger.isBefore && Trigger.isUpdate) {
            CaseTriggerHandler.handleBeforeUpdate(Trigger.new, Trigger.oldMap);
        }
        
        // ─── After Update ───────────────────────────────────────────
        if (Trigger.isAfter && Trigger.isUpdate) {
            CaseTriggerHandler.handleAfterUpdate(Trigger.new, Trigger.oldMap);
        }
        
    } finally {
        // Always reset the recursion guard at the end
        CaseTriggerHandler.resetRecursion();
    }
}
