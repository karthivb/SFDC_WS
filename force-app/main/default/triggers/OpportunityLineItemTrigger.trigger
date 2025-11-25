/**
 * @description Trigger on OpportunityLineItem object
 * Delegates all business logic to OpportunityLineItemTriggerHandler utility class
 * Fires on AFTER INSERT and AFTER UPDATE events to publish platform events
 * for asynchronous aggregation of Allotment values to parent Opportunity
 * 
 * APEX PMD Rule: No complex logic in triggers
 * All business logic is in OpportunityLineItemTriggerHandler class
 * 
 * @author Tamil Admin
 * @since 2025-11-25
 */
trigger OpportunityLineItemTrigger on OpportunityLineItem (after insert, after update) {
    
    // PMD Rule: Keep trigger logic minimal, delegate to handler
    if (Trigger.isAfter) {
        if (Trigger.isInsert) {
            OpportunityLineItemTriggerHandler.handleAfterInsert(Trigger.new);
        }
        
        if (Trigger.isUpdate) {
            OpportunityLineItemTriggerHandler.handleAfterUpdate(
                Trigger.new,
                Trigger.oldMap
            );
        }
    }
}

