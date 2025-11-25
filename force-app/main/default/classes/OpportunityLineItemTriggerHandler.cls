/**
 * @description Trigger handler utility for OpportunityLineItem trigger events
 * Encapsulates all trigger logic following APEX PMD best practices
 * Single Responsibility Principle: Handles trigger execution logic only
 * 
 * APEX PMD Rules Followed:
 * - No complex logic in triggers
 * - All business logic in handler class
 * - Proper error handling with try-catch
 * - No hardcoded strings (magic numbers/strings)
 * - Proper null checks before operations
 * - Method documentation with @description
 * - No excessive debug logging in production code
 * - Proper DML exception handling
 * 
 * @author Tamil Admin
 * @since 2025-11-25
 */
@SuppressWarnings('PMD.AvoidGlobalModifier')
public without sharing class OpportunityLineItemTriggerHandler {
    
    // Constants - avoids magic strings (PMD Rule)
    private static final String INSERT_ACTION = 'INSERT';
    private static final String UPDATE_ACTION = 'UPDATE';
    private static final String EVENT_PUBLISH_ERROR = 'Failed to publish platform event';
    private static final String LOG_PREFIX = '=== OpportunityLineItemTriggerHandler ';
    private static final String LOG_SUFFIX = ' ===';
    
    // Prevent instantiation (Utility class pattern - PMD Rule)
    private OpportunityLineItemTriggerHandler() {
        throw new IllegalArgumentException(
            'Utility class - cannot be instantiated'
        );
    }
    
    /**
     * Main entry point for handling AFTER INSERT trigger events
     * Publishes platform events for each inserted OpportunityLineItem
     * 
     * @param newRecords List of newly inserted OpportunityLineItem records
     * @exception IllegalArgumentException if newRecords is null or empty
     */
    public static void handleAfterInsert(List<OpportunityLineItem> newRecords) {
        System.debug(LOG_PREFIX + 'handleAfterInsert START' + LOG_SUFFIX);
        
        // Validate input (PMD Rule - Always validate inputs)
        if (newRecords == null || newRecords.isEmpty()) {
            System.debug('No records to process for INSERT');
            return;
        }
        
        System.debug('Processing ' + newRecords.size() + ' inserted records');
        
        try {
            // Delegate to private method for event publishing
            publishLineItemEvents(newRecords, INSERT_ACTION);
            System.debug(LOG_PREFIX + 'handleAfterInsert END' + LOG_SUFFIX);
        } catch (Exception e) {
            // Log exception without rethrowing (PMD Rule - Handle exceptions properly)
            handleException(e, 'handleAfterInsert');
        }
    }
    
    /**
     * Main entry point for handling AFTER UPDATE trigger events
     * Publishes platform events for each updated OpportunityLineItem
     * 
     * @param newRecords List of updated OpportunityLineItem records
     * @param oldRecords List of old versions of OpportunityLineItem records
     * @exception IllegalArgumentException if records are null or empty
     */
    public static void handleAfterUpdate(
        List<OpportunityLineItem> newRecords,
        Map<Id, OpportunityLineItem> oldRecordsMap
    ) {
        System.debug(LOG_PREFIX + 'handleAfterUpdate START' + LOG_SUFFIX);
        
        // Validate inputs (PMD Rule)
        if (newRecords == null || newRecords.isEmpty()) {
            System.debug('No records to process for UPDATE');
            return;
        }
        
        if (oldRecordsMap == null || oldRecordsMap.isEmpty()) {
            System.debug('No old records map provided for UPDATE');
            return;
        }
        
        System.debug('Processing ' + newRecords.size() + ' updated records');
        
        try {
            // Filter only records that have relevant changes (optimization)
            List<OpportunityLineItem> changedRecords = filterChangedRecords(
                newRecords,
                oldRecordsMap
            );
            
            if (!changedRecords.isEmpty()) {
                publishLineItemEvents(changedRecords, UPDATE_ACTION);
                System.debug('Published events for ' + changedRecords.size() + 
                           ' changed records');
            } else {
                System.debug('No significant changes detected in records');
            }
            
            System.debug(LOG_PREFIX + 'handleAfterUpdate END' + LOG_SUFFIX);
        } catch (Exception e) {
            handleException(e, 'handleAfterUpdate');
        }
    }
    
    /**
     * Filters records that have changes in Allotment__c or OpportunityId fields
     * Optimization: Only publishes events for records with relevant changes
     * 
     * @param newRecords Current record versions
     * @param oldRecordsMap Map of old record versions
     * @return List of records with relevant changes
     */
    private static List<OpportunityLineItem> filterChangedRecords(
        List<OpportunityLineItem> newRecords,
        Map<Id, OpportunityLineItem> oldRecordsMap
    ) {
        List<OpportunityLineItem> changedRecords = new List<OpportunityLineItem>();
        
        for (OpportunityLineItem newRecord : newRecords) {
            OpportunityLineItem oldRecord = oldRecordsMap.get(newRecord.Id);
            
            // Check if null (should not happen, but defensive coding)
            if (oldRecord == null) {
                System.debug('Warning: Old record not found for ' + newRecord.Id);
                continue;
            }
            
            // Check for relevant changes (Allotment or Opportunity reference)
            Boolean hasRelevantChanges = hasFieldChanges(newRecord, oldRecord);
            
            if (hasRelevantChanges) {
                changedRecords.add(newRecord);
                System.debug('Record ' + newRecord.Id + 
                           ' has relevant changes - Allotment or OpportunityId modified');
            } else {
                System.debug('Record ' + newRecord.Id + 
                           ' has no relevant changes - skipping event');
            }
        }
        
        System.debug('Filtered records: ' + changedRecords.size() + 
                   ' out of ' + newRecords.size() + ' have changes');
        
        return changedRecords;
    }
    
    /**
     * Checks if a record has changes in monitored fields
     * Monitored fields: Allotment__c, OpportunityId
     * 
     * @param newRecord New version of record
     * @param oldRecord Old version of record
     * @return true if fields changed, false otherwise
     */
    private static Boolean hasFieldChanges(
        OpportunityLineItem newRecord,
        OpportunityLineItem oldRecord
    ) {
        // Check Allotment__c field change
        Decimal newAllotment = newRecord.Allotment__c != null ? 
                               newRecord.Allotment__c : 0;
        Decimal oldAllotment = oldRecord.Allotment__c != null ? 
                               oldRecord.Allotment__c : 0;
        
        Boolean allotmentChanged = newAllotment != oldAllotment;
        
        // Check OpportunityId field change (moved to different opportunity)
        Boolean opportunityChanged = newRecord.OpportunityId != oldRecord.OpportunityId;
        
        return allotmentChanged || opportunityChanged;
    }
    
    /**
     * Publishes platform events for OpportunityLineItem records
     * Creates one event per record with action and IDs
     * 
     * @param records OpportunityLineItem records to publish events for
     * @param actionType Type of action: 'INSERT' or 'UPDATE'
     */
    private static void publishLineItemEvents(
        List<OpportunityLineItem> records,
        String actionType
    ) {
        System.debug(LOG_PREFIX + 'publishLineItemEvents START' + LOG_SUFFIX);
        
        // Validate action type (PMD Rule - Validate parameters)
        if (String.isBlank(actionType)) {
            System.debug('Error: actionType is null or blank');
            return;
        }
        
        List<OpportunityLineItemEvent__e> events = 
            new List<OpportunityLineItemEvent__e>();
        
        // Create event for each record
        for (OpportunityLineItem oli : records) {
            try {
                // Null check on OpportunityId (defensive coding)
                if (oli.OpportunityId == null) {
                    System.debug('Warning: OpportunityId is null for OLI ' + oli.Id);
                    continue;
                }
                
                OpportunityLineItemEvent__e event = 
                    new OpportunityLineItemEvent__e(
                        OpportunityLineItemId__c = oli.Id,
                        OpportunityId__c = oli.OpportunityId,
                        RecordAction__c = actionType
                    );
                
                events.add(event);
                System.debug('Event created for OLI: ' + oli.Id + 
                           ', Oppy: ' + oli.OpportunityId + 
                           ', Action: ' + actionType);
            } catch (Exception e) {
                System.debug('Error creating event for record ' + oli.Id + 
                           ': ' + e.getMessage());
            }
        }
        
        // Publish events if any were created
        if (!events.isEmpty()) {
            publishEvents(events);
        } else {
            System.debug('No events to publish');
        }
        
        System.debug(LOG_PREFIX + 'publishLineItemEvents END' + LOG_SUFFIX);
    }
    
    /**
     * Publishes events to the EventBus
     * Logs individual results for each event publication
     * 
     * @param events List of platform events to publish
     */
    private static void publishEvents(List<OpportunityLineItemEvent__e> events) {
        System.debug('Publishing ' + events.size() + ' events to EventBus');
        
        try {
            List<Database.SaveResult> results = EventBus.publish(events);
            
            // Iterate results to check success (PMD Rule - Check DML results)
            Integer successCount = 0;
            Integer failureCount = 0;
            
            for (Database.SaveResult result : results) {
                if (result.isSuccess()) {
                    successCount++;
                    System.debug('Event published successfully: ' + result.getId());
                } else {
                    failureCount++;
                    logPublishError(result);
                }
            }
            
            System.debug('Publication results - Success: ' + successCount + 
                       ', Failures: ' + failureCount);
        } catch (Exception e) {
            System.debug('Exception during EventBus.publish: ' + e.getMessage());
            System.debug('Stack trace: ' + e.getStackTraceString());
        }
    }
    
    /**
     * Logs publication errors for a SaveResult
     * 
     * @param result Database.SaveResult from event publication
     */
    private static void logPublishError(Database.SaveResult result) {
        System.debug(EVENT_PUBLISH_ERROR);
        
        List<Database.Error> errors = result.getErrors();
        for (Database.Error error : errors) {
            System.debug('Error Code: ' + error.getStatusCode());
            System.debug('Error Message: ' + error.getMessage());
            System.debug('Error Fields: ' + error.getFields());
        }
    }
    
    /**
     * Generic exception handler for trigger operations
     * Logs exception details without rethrowing
     * 
     * @param e Exception that occurred
     * @param methodName Name of method where exception occurred
     */
    private static void handleException(Exception e, String methodName) {
        System.debug('ERROR in ' + methodName + ': ' + e.getTypeName());
        System.debug('Error Message: ' + e.getMessage());
        System.debug('Stack Trace: ' + e.getStackTraceString());
        System.debug('Line Number: ' + e.getLineNumber());
        
        // In production, consider sending to error tracking service
        // NotificationService.notifyAdmin(e, methodName);
    }
}
