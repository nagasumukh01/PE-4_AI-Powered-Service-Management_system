/**
 * CaseDashboardController - Apex controller for the caseDashboard LWC
 * 
 * Provides data to the dashboard component including:
 * - Aggregate counts by status (New, In Progress, Escalated, Resolved, Closed)
 * - Aggregate counts by priority (High, Medium, Low)
 * - List of recent cases for the data table
 * 
 * All methods use @AuraEnabled(cacheable=true) for Lightning Data Service caching.
 * Uses 'with sharing' to respect org security.
 * 
 * @author  Smart CRM Team
 * @version 1.0
 */
public with sharing class CaseDashboardController {
    
    /**
     * Returns a summary of case metrics for the dashboard cards.
     * Includes counts by status and by priority.
     * 
     * @return Map with keys: 'total', 'new', 'inProgress', 'escalated', 'resolved', 
     *         'closed', 'high', 'medium', 'low'
     */
    @AuraEnabled(cacheable=true)
    public static Map<String, Integer> getCaseSummary() {
        Map<String, Integer> summary = new Map<String, Integer>{
            'total'      => 0,
            'new_count'  => 0,
            'inProgress' => 0,
            'escalated'  => 0,
            'resolved'   => 0,
            'closed'     => 0,
            'high'       => 0,
            'medium'     => 0,
            'low'        => 0
        };
        
        // Count by Status
        List<AggregateResult> statusCounts = [
            SELECT Status__c, COUNT(Id) cnt
            FROM Service_Case__c
            GROUP BY Status__c
        ];
        
        Integer total = 0;
        for (AggregateResult ar : statusCounts) {
            String status = (String) ar.get('Status__c');
            Integer cnt = (Integer) ar.get('cnt');
            total += cnt;
            
            if (status == 'New') summary.put('new_count', cnt);
            else if (status == 'In Progress') summary.put('inProgress', cnt);
            else if (status == 'Escalated') summary.put('escalated', cnt);
            else if (status == 'Resolved') summary.put('resolved', cnt);
            else if (status == 'Closed') summary.put('closed', cnt);
        }
        summary.put('total', total);
        
        // Count by Priority
        List<AggregateResult> priorityCounts = [
            SELECT Priority__c, COUNT(Id) cnt
            FROM Service_Case__c
            GROUP BY Priority__c
        ];
        
        for (AggregateResult ar : priorityCounts) {
            String priority = (String) ar.get('Priority__c');
            Integer cnt = (Integer) ar.get('cnt');
            
            if (priority == 'High') summary.put('high', cnt);
            else if (priority == 'Medium') summary.put('medium', cnt);
            else if (priority == 'Low') summary.put('low', cnt);
        }
        
        return summary;
    }
    
    /**
     * Returns recent service cases for the dashboard data table.
     * 
     * @return List of the 50 most recent Service_Case__c records
     */
    @AuraEnabled(cacheable=true)
    public static List<Service_Case__c> getRecentCases() {
        return [
            SELECT Id, Name, Subject__c, Priority__c, Status__c, 
                   AI_Prediction_Score__c, CreatedDate,
                   Customer__r.Name, Assigned_Agent__r.Name
            FROM Service_Case__c
            ORDER BY CreatedDate DESC
            LIMIT 50
        ];
    }
    
    /**
     * Returns the list of available agents for display.
     * 
     * @return List of Agent__c records
     */
    @AuraEnabled(cacheable=true)
    public static List<Agent__c> getAgents() {
        return [
            SELECT Id, Name, Email__c, Specialization__c, 
                   Is_Available__c, Cases_Assigned__c
            FROM Agent__c
            ORDER BY Name ASC
        ];
    }
}
