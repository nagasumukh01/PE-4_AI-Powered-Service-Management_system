/**
 * CaseBatchProcessor - Batch Apex for background case processing
 * 
 * This batch job runs periodically to find "stale" cases (cases that have been
 * in "New" status for more than 24 hours) and escalates them automatically.
 * 
 * WHAT IT DOES:
 * 1. Queries all Service_Case__c where Status = 'New' and CreatedDate < 24 hours ago
 * 2. Changes their Status to 'Escalated'  
 * 3. If Priority was 'Low', bumps it to 'Medium'
 * 4. If Priority was 'Medium', bumps it to 'High'
 * 
 * HOW TO SCHEDULE (run in Anonymous Apex):
 *   CaseBatchProcessor.scheduleHourly();
 * 
 * HOW TO RUN ONCE:
 *   Database.executeBatch(new CaseBatchProcessor(), 200);
 * 
 * @author  Smart CRM Team
 * @version 1.0
 */
public with sharing class CaseBatchProcessor implements Database.Batchable<SObject>, Schedulable {
    
    // ─── Batchable Interface ────────────────────────────────────────────
    
    /**
     * Start: Defines the query for stale cases.
     * Returns cases that have been in 'New' status for over 24 hours.
     */
    public Database.QueryLocator start(Database.BatchableContext bc) {
        DateTime twentyFourHoursAgo = DateTime.now().addHours(-24);
        
        return Database.getQueryLocator([
            SELECT Id, Name, Status__c, Priority__c, Subject__c, CreatedDate
            FROM Service_Case__c
            WHERE Status__c = 'New'
              AND CreatedDate < :twentyFourHoursAgo
        ]);
    }
    
    /**
     * Execute: Processes each batch of stale cases.
     * Escalates status and bumps priority.
     */
    public void execute(Database.BatchableContext bc, List<Service_Case__c> scope) {
        for (Service_Case__c sc : scope) {
            // Set status to Escalated
            sc.Status__c = 'Escalated';
            
            // Bump priority up one level
            if (sc.Priority__c == 'Low') {
                sc.Priority__c = 'Medium';
            } else if (sc.Priority__c == 'Medium') {
                sc.Priority__c = 'High';
            }
            // If already High, keep as High
        }
        
        // Update all records in the batch
        if (!scope.isEmpty()) {
            update scope;
        }
    }
    
    /**
     * Finish: Runs after all batches complete.
     * Logs completion details.
     */
    public void finish(Database.BatchableContext bc) {
        AsyncApexJob job = [
            SELECT Id, Status, NumberOfErrors, JobItemsProcessed, TotalJobItems
            FROM AsyncApexJob
            WHERE Id = :bc.getJobId()
        ];
        
        System.debug('CaseBatchProcessor completed.');
        System.debug('Batches processed: ' + job.JobItemsProcessed + ' of ' + job.TotalJobItems);
        System.debug('Errors: ' + job.NumberOfErrors);
    }
    
    // ─── Schedulable Interface ──────────────────────────────────────────
    
    /**
     * Execute (Schedulable): Kicks off the batch job when the scheduled time arrives.
     */
    public void execute(SchedulableContext sc) {
        Database.executeBatch(new CaseBatchProcessor(), 200);
    }
    
    // ─── Helper: Schedule the Job ───────────────────────────────────────
    
    /**
     * Convenience method to schedule this batch to run every hour.
     * Run this in Anonymous Apex: CaseBatchProcessor.scheduleHourly();
     */
    public static void scheduleHourly() {
        // CRON expression: every hour at minute 0
        String cronExp = '0 0 * * * ?';
        System.schedule('Smart CRM - Case Escalation (Hourly)', cronExp, new CaseBatchProcessor());
    }
    
    /**
     * Convenience method to schedule this batch to run daily at midnight.
     * Run this in Anonymous Apex: CaseBatchProcessor.scheduleDaily();
     */
    public static void scheduleDaily() {
        // CRON expression: midnight every day
        String cronExp = '0 0 0 * * ?';
        System.schedule('Smart CRM - Case Escalation (Daily)', cronExp, new CaseBatchProcessor());
    }
}
