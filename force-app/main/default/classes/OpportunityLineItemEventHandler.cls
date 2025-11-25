/**
 * @description Event handler for OpportunityLineItemEvent__e platform event
 * Subscribes to events published by OpportunityLineItemTrigger
 * Aggregates Allotment__c values from OpportunityLineItems and updates parent Opportunity
 * Executes asynchronously to avoid transaction limits
 * 
 * @author Tamil Admin
 * @since 2025-11-25
 */
public class OpportunityLineItemEventHandler implements Database.Batchable<SObject>, Database.AllowsCallouts {
    
    private List<OpportunityLineItemEvent__e> platformEvents;
    
    /**
     * Constructor to accept platform events
     */
    public OpportunityLineItemEventHandler(List<OpportunityLineItemEvent__e> events) {
        this.platformEvents = events;
    }
    
    /**
     * Start method of Batchable interface
     */
    public Iterable<SObject> start(Database.BatchableContext batchContext) {
        return platformEvents;
    }
    
    /**
     * Execute method - processes events in batches
     */
    public void execute(Database.BatchableContext batchContext, List<SObject> scope) {
        System.debug('=== OpportunityLineItemEventHandler Execute Started ===');
        System.debug('Processing ' + scope.size() + ' platform events');
        
        Set<String> opportunityIds = new Set<String>();
        
        // Extract unique Opportunity IDs from events
        for (SObject sobj : scope) {
            OpportunityLineItemEvent__e event = (OpportunityLineItemEvent__e) sobj;
            System.debug('Processing event - OpptyId: ' + event.OpportunityId__c + 
                        ', OLI Id: ' + event.OpportunityLineItemId__c + 
                        ', Action: ' + event.RecordAction__c);
            
            if (event.OpportunityId__c != null) {
                opportunityIds.add(event.OpportunityId__c);
            }
        }
        
        System.debug('Unique Opportunity IDs to process: ' + opportunityIds.size());
        System.debug('Opportunity IDs: ' + opportunityIds);
        
        if (!opportunityIds.isEmpty()) {
            updateOpportunityAllotment(opportunityIds);
        }
        
        System.debug('=== OpportunityLineItemEventHandler Execute Ended ===');
    }
    
    /**
     * Finish method of Batchable interface
     */
    public void finish(Database.BatchableContext batchContext) {
        System.debug('=== OpportunityLineItemEventHandler Batch Finished ===');
    }
    
    /**
     * Private method to aggregate Allotment values and update Opportunity
     * 
     * @param opportunityIds Set of Opportunity IDs to update
     */
    private void updateOpportunityAllotment(Set<String> opportunityIds) {
        System.debug('=== Updating Opportunity Allotments ===');
        
        // Query Opportunity records with their related OpportunityLineItems
        List<Opportunity> opportunities = [
            SELECT Id, Allotment__c,
                   (SELECT Id, Allotment__c FROM OpportunityLineItems)
            FROM Opportunity
            WHERE Id IN :opportunityIds
        ];
        
        System.debug('Retrieved ' + opportunities.size() + ' opportunities');
        
        List<Opportunity> opportunitiesToUpdate = new List<Opportunity>();
        
        // Calculate total Allotment for each Opportunity
        for (Opportunity opp : opportunities) {
            Decimal totalAllotment = 0;
            
            System.debug('Processing Opportunity: ' + opp.Id);
            System.debug('Current Allotment__c value: ' + opp.Allotment__c);
            System.debug('Related OpportunityLineItems count: ' + opp.OpportunityLineItems.size());
            
            for (OpportunityLineItem oli : opp.OpportunityLineItems) {
                Decimal allotmentValue = oli.Allotment__c != null ? oli.Allotment__c : 0;
                System.debug('OLI Id: ' + oli.Id + ', Allotment__c: ' + allotmentValue);
                totalAllotment += allotmentValue;
            }
            
            System.debug('Total Allotment calculated: ' + totalAllotment);
            
            // Update Opportunity with new total if it has changed
            if (opp.Allotment__c != totalAllotment) {
                opp.Allotment__c = totalAllotment;
                opportunitiesToUpdate.add(opp);
                System.debug('Opportunity ' + opp.Id + ' marked for update with new total: ' + totalAllotment);
            } else {
                System.debug('Opportunity ' + opp.Id + ' total unchanged at: ' + totalAllotment);
            }
        }
        
        // Update Opportunities
        if (!opportunitiesToUpdate.isEmpty()) {
            System.debug('Updating ' + opportunitiesToUpdate.size() + ' opportunities...');
            
            try {
                List<Database.SaveResult> updateResults = Database.update(opportunitiesToUpdate, false);
                
                for (Database.SaveResult result : updateResults) {
                    if (result.isSuccess()) {
                        System.debug('Successfully updated Opportunity: ' + result.getId());
                    } else {
                        System.debug('Failed to update Opportunity: ' + result.getId());
                        for (Database.Error error : result.getErrors()) {
                            System.debug('Error Code: ' + error.getStatusCode() + 
                                       ', Message: ' + error.getMessage() + 
                                       ', Fields: ' + error.getFields());
                        }
                    }
                }
            } catch (Exception e) {
                System.debug('Exception occurred during Opportunity update: ' + e.getMessage());
                System.debug('Stack Trace: ' + e.getStackTraceString());
            }
        } else {
            System.debug('No opportunities required updates');
        }
        
        System.debug('=== Opportunity Allotments Update Completed ===');
    }
}
