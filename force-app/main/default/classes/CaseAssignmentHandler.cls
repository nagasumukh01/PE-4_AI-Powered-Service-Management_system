/**
 * CaseAssignmentHandler - Intelligent case-to-agent assignment engine
 * 
 * This class implements a least-loaded assignment algorithm:
 * 1. Queries all available agents (Is_Available__c = true)
 * 2. Sorts by Cases_Assigned__c (ascending) to find the least-loaded agent
 * 3. Assigns the case to that agent
 * 4. Increments the agent's Cases_Assigned__c counter
 * 
 * If no agents are available, the case remains unassigned (Assigned_Agent__c = null).
 * 
 * @author  Smart CRM Team
 * @version 1.0
 */
public with sharing class CaseAssignmentHandler {
    
    /**
     * Assigns agents to a list of new service cases using least-loaded logic.
     * This method is designed to be called from the afterInsert trigger context.
     * It performs a DML update on both the cases (to set agent) and agents (to update count).
     * 
     * @param caseIds Set of Service_Case__c Ids to assign agents to
     */
    public static void assignAgents(Set<Id> caseIds) {
        // Query cases that need assignment
        List<Service_Case__c> casesToAssign = [
            SELECT Id, Subject__c, Description__c, Priority__c, Assigned_Agent__c
            FROM Service_Case__c
            WHERE Id IN :caseIds
              AND Assigned_Agent__c = null
        ];
        
        if (casesToAssign.isEmpty()) {
            return;
        }
        
        // Query available agents, ordered by least cases assigned
        List<Agent__c> availableAgents = [
            SELECT Id, Name, Specialization__c, Cases_Assigned__c
            FROM Agent__c
            WHERE Is_Available__c = true
            ORDER BY Cases_Assigned__c ASC
        ];
        
        if (availableAgents.isEmpty()) {
            System.debug('CaseAssignmentHandler: No available agents found. Cases remain unassigned.');
            return;
        }
        
        // Track which agents to update and assign round-robin style
        Map<Id, Agent__c> agentsToUpdate = new Map<Id, Agent__c>();
        List<Service_Case__c> casesToUpdate = new List<Service_Case__c>();
        Integer agentIndex = 0;
        
        for (Service_Case__c sc : casesToAssign) {
            // Find the agent with the least cases (start from current index)
            Agent__c selectedAgent = findLeastLoadedAgent(availableAgents, agentIndex);
            
            if (selectedAgent != null) {
                // Assign the agent to the case
                sc.Assigned_Agent__c = selectedAgent.Id;
                casesToUpdate.add(sc);
                
                // Increment the agent's case count (in memory for subsequent assignments)
                if (selectedAgent.Cases_Assigned__c == null) {
                    selectedAgent.Cases_Assigned__c = 0;
                }
                selectedAgent.Cases_Assigned__c += 1;
                agentsToUpdate.put(selectedAgent.Id, selectedAgent);
                
                // Move to next agent for round-robin distribution
                agentIndex = Math.mod(agentIndex + 1, availableAgents.size());
            }
        }
        
        // Perform DML updates
        if (!casesToUpdate.isEmpty()) {
            update casesToUpdate;
        }
        if (!agentsToUpdate.isEmpty()) {
            update agentsToUpdate.values();
        }
    }
    
    /**
     * Finds the agent with the fewest assigned cases starting from a given index.
     * 
     * @param agents     List of available agents sorted by Cases_Assigned__c
     * @param startIndex Index to start searching from
     * @return The selected agent, or null if the list is empty
     */
    private static Agent__c findLeastLoadedAgent(List<Agent__c> agents, Integer startIndex) {
        if (agents == null || agents.isEmpty()) {
            return null;
        }
        
        // Since agents are already sorted by Cases_Assigned__c ASC,
        // re-sort in memory to account for increments during this transaction
        Agent__c leastLoaded = agents[0];
        for (Agent__c agent : agents) {
            Decimal currentCount = agent.Cases_Assigned__c != null ? agent.Cases_Assigned__c : 0;
            Decimal leastCount = leastLoaded.Cases_Assigned__c != null ? leastLoaded.Cases_Assigned__c : 0;
            if (currentCount < leastCount) {
                leastLoaded = agent;
            }
        }
        return leastLoaded;
    }
    
    /**
     * Decrements the Cases_Assigned__c counter when a case is resolved or closed.
     * Called from the afterUpdate trigger context when Status changes to Resolved/Closed.
     * 
     * @param agentIds Set of Agent__c Ids whose counters should be decremented
     */
    public static void decrementAgentCaseCount(Set<Id> agentIds) {
        if (agentIds == null || agentIds.isEmpty()) {
            return;
        }
        
        List<Agent__c> agents = [
            SELECT Id, Cases_Assigned__c
            FROM Agent__c
            WHERE Id IN :agentIds
        ];
        
        for (Agent__c agent : agents) {
            if (agent.Cases_Assigned__c != null && agent.Cases_Assigned__c > 0) {
                agent.Cases_Assigned__c -= 1;
            }
        }
        
        if (!agents.isEmpty()) {
            update agents;
        }
    }
}
