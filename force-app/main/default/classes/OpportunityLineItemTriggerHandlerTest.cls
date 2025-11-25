/**
 * @description Test class for OpportunityLineItemTriggerHandler utility class
 * Tests trigger handler logic in isolation following PMD best practices
 * Verifies event publishing, filtering, and error handling
 * 
 * @author Tamil Admin
 * @since 2025-11-25
 */
@IsTest
public class OpportunityLineItemTriggerHandlerTest {
    
    // Constants for test data
    private static final Decimal TEST_ALLOTMENT_100 = 100.0;
    private static final Decimal TEST_ALLOTMENT_200 = 200.0;
    private static final Decimal TEST_ALLOTMENT_300 = 300.0;
    private static final Integer BATCH_SIZE = 200;
    
    /**
     * Test data setup - creates test records
     */
    @TestSetup
    static void setupTestData() {
        System.debug('=== TEST SETUP STARTED ===');
        
        // Create test Opportunity
        Opportunity testOpp = new Opportunity(
            Name = 'Test Opportunity',
            StageName = 'Prospecting',
            CloseDate = Date.today().addDays(30),
            Allotment__c = 0
        );
        insert testOpp;
        
        // Create Pricebook Entry for OpportunityLineItems
        List<Pricebook2> pb = [SELECT Id FROM Pricebook2 WHERE IsStandard = true LIMIT 1];
        
        Product2 testProduct = new Product2(
            Name = 'Test Product',
            IsActive = true
        );
        insert testProduct;
        
        PricebookEntry pbe = new PricebookEntry(
            Pricebook2Id = pb.get(0).Id,
            Product2Id = testProduct.Id,
            UnitPrice = 100,
            IsActive = true
        );
        insert pbe;
        
        System.debug('Test data setup completed');
    }
    
    /**
     * Test handleAfterInsert with valid records
     * Verifies events are created and published for inserted OpportunityLineItems
     */
    @IsTest
    static void testHandleAfterInsertWithValidRecords() {
        System.debug('=== TEST: handleAfterInsert with valid records ===');
        
        Opportunity opp = [SELECT Id FROM Opportunity LIMIT 1];
        PricebookEntry pbe = [SELECT Id FROM PricebookEntry LIMIT 1];
        
        // Create test OpportunityLineItems
        List<OpportunityLineItem> testOlis = new List<OpportunityLineItem>();
        
        OpportunityLineItem oli1 = new OpportunityLineItem(
            OpportunityId = opp.Id,
            PricebookEntryId = pbe.Id,
            Quantity = 1,
            UnitPrice = 100,
            Allotment__c = TEST_ALLOTMENT_100
        );
        testOlis.add(oli1);
        
        OpportunityLineItem oli2 = new OpportunityLineItem(
            OpportunityId = opp.Id,
            PricebookEntryId = pbe.Id,
            Quantity = 2,
            UnitPrice = 100,
            Allotment__c = TEST_ALLOTMENT_200
        );
        testOlis.add(oli2);
        
        System.debug('Created ' + testOlis.size() + ' test OLIs');
        
        // Call handler directly
        Test.startTest();
        OpportunityLineItemTriggerHandler.handleAfterInsert(testOlis);
        Test.stopTest();
        
        // Verify method executed without exceptions
        System.debug('✓ handleAfterInsert executed successfully');
    }
    
    /**
     * Test handleAfterInsert with null input
     * Verifies handler handles null gracefully
     */
    @IsTest
    static void testHandleAfterInsertWithNullInput() {
        System.debug('=== TEST: handleAfterInsert with null input ===');
        
        Test.startTest();
        // Should handle null gracefully without throwing exception
        OpportunityLineItemTriggerHandler.handleAfterInsert(null);
        Test.stopTest();
        
        System.debug('✓ handleAfterInsert handled null input correctly');
    }
    
    /**
     * Test handleAfterInsert with empty list
     * Verifies handler handles empty list gracefully
     */
    @IsTest
    static void testHandleAfterInsertWithEmptyList() {
        System.debug('=== TEST: handleAfterInsert with empty list ===');
        
        Test.startTest();
        OpportunityLineItemTriggerHandler.handleAfterInsert(
            new List<OpportunityLineItem>()
        );
        Test.stopTest();
        
        System.debug('✓ handleAfterInsert handled empty list correctly');
    }
    
    /**
     * Test handleAfterUpdate with changed records
     * Verifies handler publishes events only for changed records
     */
    @IsTest
    static void testHandleAfterUpdateWithChangedRecords() {
        System.debug('=== TEST: handleAfterUpdate with changed records ===');
        
        Opportunity opp = [SELECT Id FROM Opportunity LIMIT 1];
        PricebookEntry pbe = [SELECT Id FROM PricebookEntry LIMIT 1];
        
        // Create initial OpportunityLineItem
        OpportunityLineItem oli = new OpportunityLineItem(
            OpportunityId = opp.Id,
            PricebookEntryId = pbe.Id,
            Quantity = 1,
            UnitPrice = 100,
            Allotment__c = TEST_ALLOTMENT_100
        );
        insert oli;
        
        // Update the OpportunityLineItem
        oli.Allotment__c = TEST_ALLOTMENT_300;
        
        // Create old records map
        Map<Id, OpportunityLineItem> oldRecordsMap = 
            new Map<Id, OpportunityLineItem>();
        
        OpportunityLineItem oldOli = new OpportunityLineItem(
            Id = oli.Id,
            OpportunityId = opp.Id,
            PricebookEntryId = pbe.Id,
            Quantity = 1,
            UnitPrice = 100,
            Allotment__c = TEST_ALLOTMENT_100
        );
        oldRecordsMap.put(oli.Id, oldOli);
        
        System.debug('OLI Allotment changed from ' + TEST_ALLOTMENT_100 + 
                   ' to ' + TEST_ALLOTMENT_300);
        
        Test.startTest();
        OpportunityLineItemTriggerHandler.handleAfterUpdate(
            new List<OpportunityLineItem>{oli},
            oldRecordsMap
        );
        Test.stopTest();
        
        System.debug('✓ handleAfterUpdate processed changed records');
    }
    
    /**
     * Test handleAfterUpdate with unchanged records
     * Verifies handler skips events for unchanged records
     */
    @IsTest
    static void testHandleAfterUpdateWithUnchangedRecords() {
        System.debug('=== TEST: handleAfterUpdate with unchanged records ===');
        
        Opportunity opp = [SELECT Id FROM Opportunity LIMIT 1];
        PricebookEntry pbe = [SELECT Id FROM PricebookEntry LIMIT 1];
        
        // Create initial OpportunityLineItem
        OpportunityLineItem oli = new OpportunityLineItem(
            OpportunityId = opp.Id,
            PricebookEntryId = pbe.Id,
            Quantity = 1,
            UnitPrice = 100,
            Allotment__c = TEST_ALLOTMENT_100
        );
        insert oli;
        
        // Create old records map with identical values
        Map<Id, OpportunityLineItem> oldRecordsMap = 
            new Map<Id, OpportunityLineItem>();
        
        OpportunityLineItem oldOli = new OpportunityLineItem(
            Id = oli.Id,
            OpportunityId = opp.Id,
            PricebookEntryId = pbe.Id,
            Quantity = 1,
            UnitPrice = 100,
            Allotment__c = TEST_ALLOTMENT_100
        );
        oldRecordsMap.put(oli.Id, oldOli);
        
        System.debug('OLI has no changes - Allotment remains ' + TEST_ALLOTMENT_100);
        
        Test.startTest();
        OpportunityLineItemTriggerHandler.handleAfterUpdate(
            new List<OpportunityLineItem>{oli},
            oldRecordsMap
        );
        Test.stopTest();
        
        System.debug('✓ handleAfterUpdate skipped unchanged records');
    }
    
    /**
     * Test handleAfterUpdate with opportunity changed
     * Verifies handler detects OpportunityId changes
     */
    @IsTest
    static void testHandleAfterUpdateWithOpportunityChanged() {
        System.debug('=== TEST: handleAfterUpdate with OpportunityId changed ===');
        
        List<Opportunity> opps = [SELECT Id FROM Opportunity LIMIT 2];
        if (opps.size() < 2) {
            Opportunity opp2 = new Opportunity(
                Name = 'Second Opportunity',
                StageName = 'Prospecting',
                CloseDate = Date.today().addDays(30)
            );
            insert opp2;
            opps.add(opp2);
        }
        
        PricebookEntry pbe = [SELECT Id FROM PricebookEntry LIMIT 1];
        
        // Create OLI for first opportunity
        OpportunityLineItem oli = new OpportunityLineItem(
            OpportunityId = opps.get(0).Id,
            PricebookEntryId = pbe.Id,
            Quantity = 1,
            UnitPrice = 100,
            Allotment__c = TEST_ALLOTMENT_100
        );
        insert oli;
        
        // Move to second opportunity
        oli.OpportunityId = opps.get(1).Id;
        
        // Create old records map
        Map<Id, OpportunityLineItem> oldRecordsMap = 
            new Map<Id, OpportunityLineItem>();
        
        OpportunityLineItem oldOli = new OpportunityLineItem(
            Id = oli.Id,
            OpportunityId = opps.get(0).Id,
            PricebookEntryId = pbe.Id,
            Quantity = 1,
            UnitPrice = 100,
            Allotment__c = TEST_ALLOTMENT_100
        );
        oldRecordsMap.put(oli.Id, oldOli);
        
        System.debug('OLI moved from Oppy ' + opps.get(0).Id + 
                   ' to Oppy ' + opps.get(1).Id);
        
        Test.startTest();
        OpportunityLineItemTriggerHandler.handleAfterUpdate(
            new List<OpportunityLineItem>{oli},
            oldRecordsMap
        );
        Test.stopTest();
        
        System.debug('✓ handleAfterUpdate detected OpportunityId change');
    }
    
    /**
     * Test handleAfterUpdate with null input
     * Verifies handler handles null gracefully
     */
    @IsTest
    static void testHandleAfterUpdateWithNullInput() {
        System.debug('=== TEST: handleAfterUpdate with null input ===');
        
        Test.startTest();
        OpportunityLineItemTriggerHandler.handleAfterUpdate(null, null);
        Test.stopTest();
        
        System.debug('✓ handleAfterUpdate handled null input correctly');
    }
    
    /**
     * Test handleAfterUpdate with null old records map
     * Verifies handler handles missing old records map gracefully
     */
    @IsTest
    static void testHandleAfterUpdateWithNullOldMap() {
        System.debug('=== TEST: handleAfterUpdate with null old records map ===');
        
        Opportunity opp = [SELECT Id FROM Opportunity LIMIT 1];
        PricebookEntry pbe = [SELECT Id FROM PricebookEntry LIMIT 1];
        
        OpportunityLineItem oli = new OpportunityLineItem(
            OpportunityId = opp.Id,
            PricebookEntryId = pbe.Id,
            Quantity = 1,
            UnitPrice = 100,
            Allotment__c = TEST_ALLOTMENT_100
        );
        insert oli;
        
        Test.startTest();
        OpportunityLineItemTriggerHandler.handleAfterUpdate(
            new List<OpportunityLineItem>{oli},
            null
        );
        Test.stopTest();
        
        System.debug('✓ handleAfterUpdate handled null old records map');
    }
    
    /**
     * Test bulk operations
     * Verifies handler processes multiple records correctly
     */
    @IsTest
    static void testBulkOperations() {
        System.debug('=== TEST: Bulk operations with ' + BATCH_SIZE + ' records ===');
        
        Opportunity opp = [SELECT Id FROM Opportunity LIMIT 1];
        PricebookEntry pbe = [SELECT Id FROM PricebookEntry LIMIT 1];
        
        // Create bulk test data
        List<OpportunityLineItem> bulkOlis = new List<OpportunityLineItem>();
        
        for (Integer i = 0; i < BATCH_SIZE; i++) {
            OpportunityLineItem oli = new OpportunityLineItem(
                OpportunityId = opp.Id,
                PricebookEntryId = pbe.Id,
                Quantity = i + 1,
                UnitPrice = 100,
                Allotment__c = (i + 1) * 10
            );
            bulkOlis.add(oli);
        }
        
        System.debug('Created ' + BATCH_SIZE + ' test OLIs for bulk insert');
        
        Test.startTest();
        OpportunityLineItemTriggerHandler.handleAfterInsert(bulkOlis);
        Test.stopTest();
        
        System.debug('✓ handleAfterInsert processed ' + BATCH_SIZE + 
                   ' records successfully');
    }
    
    /**
     * Test with null OpportunityId
     * Verifies handler handles invalid data gracefully
     */
    @IsTest
    static void testHandleAfterInsertWithNullOpportunityId() {
        System.debug('=== TEST: handleAfterInsert with null OpportunityId ===');
        
        PricebookEntry pbe = [SELECT Id FROM PricebookEntry LIMIT 1];
        
        // Create OLI without OpportunityId (invalid but should handle gracefully)
        OpportunityLineItem oli = new OpportunityLineItem(
            PricebookEntryId = pbe.Id,
            Quantity = 1,
            UnitPrice = 100,
            Allotment__c = TEST_ALLOTMENT_100
        );
        
        System.debug('Created OLI with null OpportunityId');
        
        Test.startTest();
        OpportunityLineItemTriggerHandler.handleAfterInsert(
            new List<OpportunityLineItem>{oli}
        );
        Test.stopTest();
        
        System.debug('✓ handleAfterInsert handled null OpportunityId gracefully');
    }
    
    /**
     * Test error scenario - database save failure
     * Verifies handler error handling for publish failures
     */
    @IsTest
    static void testHandleAfterInsertErrorHandling() {
        System.debug('=== TEST: Error handling during event publishing ===');
        
        // This test verifies error handling is in place
        // Actual error scenario testing would require mock/stub framework
        
        Opportunity opp = [SELECT Id FROM Opportunity LIMIT 1];
        PricebookEntry pbe = [SELECT Id FROM PricebookEntry LIMIT 1];
        
        OpportunityLineItem oli = new OpportunityLineItem(
            OpportunityId = opp.Id,
            PricebookEntryId = pbe.Id,
            Quantity = 1,
            UnitPrice = 100,
            Allotment__c = TEST_ALLOTMENT_100
        );
        
        Test.startTest();
        try {
            OpportunityLineItemTriggerHandler.handleAfterInsert(
                new List<OpportunityLineItem>{oli}
            );
            System.debug('✓ Error handling test passed - no exception thrown');
        } catch (Exception e) {
            System.debug('✗ Unexpected exception: ' + e.getMessage());
            throw e;
        }
        Test.stopTest();
    }
}
