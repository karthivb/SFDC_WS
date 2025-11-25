/**
 * @description Event handler subscriber for OpportunityLineItemEvent__e platform event
 * This class subscribes to platform events and delegates to batch processor for async handling
 * 
 * @author Tamil Admin
 * @since 2025-11-25
 */
public class OpportunityLineItemEventSubscriber implements Database.AllowsCallouts {
    
    /**
     * Subscribe to OpportunityLineItemEvent__e events
     * Called when platform events are published
     * 
     * @param events List of OpportunityLineItemEvent__e records
     */
    public static void handleEvents(List<OpportunityLineItemEvent__e> events) {
        System.debug('=== OpportunityLineItemEventSubscriber Started ===');
        System.debug('Received ' + events.size() + ' events');
        
        if (events.isEmpty()) {
            System.debug('No events to process');
            return;
        }
        
        // Log event details
        for (OpportunityLineItemEvent__e event : events) {
            System.debug('Event Details - OpptyId: ' + event.OpportunityId__c + 
                        ', OLI Id: ' + event.OpportunityLineItemId__c + 
                        ', Action: ' + event.RecordAction__c);
        }
        
        try {
            // Execute batch job asynchronously
            System.debug('Enqueuing batch job for event processing...');
            Database.executeBatch(
                new OpportunityLineItemEventHandler(events), 
                200
            );
            System.debug('Batch job enqueued successfully');
        } catch (Exception e) {
            System.debug('Exception while enqueuing batch: ' + e.getMessage());
            System.debug('Stack Trace: ' + e.getStackTraceString());
        }
        
        System.debug('=== OpportunityLineItemEventSubscriber Ended ===');
    }
}
