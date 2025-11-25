/**
 * @description Test class for OpportunityLineItem Allotment aggregation functionality
 * Tests the complete flow: OLI create/update -> Platform event -> Opportunity allotment update
 * Includes comprehensive debug logging for verification
 * 
 * @author Tamil Admin
 * @since 2025-11-25
 */
@IsTest
public class OpportunityLineItemTest {
    
    /**
     * Test data setup - creates test Opportunity
     */
    @TestSetup
    static void setupTestData() {
        System.debug('=== TEST SETUP STARTED ===');
        
        // Create test Opportunity
        Opportunity testOpp = new Opportunity(
            Name = 'Test Allotment Opportunity',
            StageName = 'Prospecting',
            CloseDate = Date.today().addDays(30),
            Allotment__c = 0
        );
        
        insert testOpp;
        System.debug('Test Opportunity created: ' + testOpp.Id);
        System.debug('Initial Allotment__c: ' + testOpp.Allotment__c);
        
        System.debug('=== TEST SETUP COMPLETED ===');
    }
    
    /**
     * Test inserting OpportunityLineItems and verifying Opportunity Allotment aggregation
     * This test simulates:
     * 1. Creating 3 OpportunityLineItems with different Allotment values
     * 2. Trigger publishes platform events
     * 3. Event handler processes events and updates Opportunity total
     * 4. Verifies final total = 100 + 200 + 300 = 600
     */
    @IsTest
    static void testOpportunityLineItemInsertAndAllotmentUpdate() {
        System.debug('\n========== TEST: OLI INSERT AND ALLOTMENT AGGREGATION ==========');
        
        // Get test Opportunity
        Opportunity testOpp = [SELECT Id, Allotment__c FROM Opportunity LIMIT 1];
        System.debug('Retrieved Opportunity: ' + testOpp.Id);
        System.debug('Initial Opportunity Allotment__c: ' + testOpp.Allotment__c);
        
        // Create Pricebook Entry (required for OpportunityLineItem)
        System.debug('\n--- Creating Pricebook Entry ---');
        
        // Get standard pricebook
        List<Pricebook2> pb = [SELECT Id FROM Pricebook2 WHERE IsStandard = true LIMIT 1];
        System.debug('Standard Pricebook: ' + pb.get(0).Id);
        
        // Create a Product
        Product2 testProduct = new Product2(
            Name = 'Test Product',
            IsActive = true
        );
        insert testProduct;
        System.debug('Test Product created: ' + testProduct.Id);
        
        // Create Pricebook Entry
        PricebookEntry pbe = new PricebookEntry(
            Pricebook2Id = pb.get(0).Id,
            Product2Id = testProduct.Id,
            UnitPrice = 100,
            IsActive = true
        );
        insert pbe;
        System.debug('Pricebook Entry created: ' + pbe.Id);
        
        // Create OpportunityLineItems
        System.debug('\n--- Creating OpportunityLineItems ---');
        
        List<OpportunityLineItem> oliList = new List<OpportunityLineItem>();
        
        // OLI 1 with Allotment 100
        OpportunityLineItem oli1 = new OpportunityLineItem(
            OpportunityId = testOpp.Id,
            PricebookEntryId = pbe.Id,
            Quantity = 1,
            UnitPrice = 100,
            Allotment__c = 100
        );
        oliList.add(oli1);
        System.debug('OLI 1 prepared - Allotment__c: 100');
        
        // OLI 2 with Allotment 200
        OpportunityLineItem oli2 = new OpportunityLineItem(
            OpportunityId = testOpp.Id,
            PricebookEntryId = pbe.Id,
            Quantity = 2,
            UnitPrice = 100,
            Allotment__c = 200
        );
        oliList.add(oli2);
        System.debug('OLI 2 prepared - Allotment__c: 200');
        
        // OLI 3 with Allotment 300
        OpportunityLineItem oli3 = new OpportunityLineItem(
            OpportunityId = testOpp.Id,
            PricebookEntryId = pbe.Id,
            Quantity = 3,
            UnitPrice = 100,
            Allotment__c = 300
        );
        oliList.add(oli3);
        System.debug('OLI 3 prepared - Allotment__c: 300');
        
        System.debug('Total OLIs to insert: ' + oliList.size());
        System.debug('Expected Total Allotment: 600 (100 + 200 + 300)');
        
        // Insert OpportunityLineItems - Trigger fires here
        System.debug('\n--- Inserting OpportunityLineItems (Trigger fires) ---');
        insert oliList;
        
        System.debug('OpportunityLineItems inserted successfully');
        System.debug('OLI 1 Id: ' + oli1.Id);
        System.debug('OLI 2 Id: ' + oli2.Id);
        System.debug('OLI 3 Id: ' + oli3.Id);
        
        // Manually process events for testing (simulate async event handler)
        System.debug('\n--- Simulating Platform Event Processing ---');
        List<OpportunityLineItemEvent__e> testEvents = new List<OpportunityLineItemEvent__e>();
        
        for (OpportunityLineItem oli : oliList) {
            testEvents.add(new OpportunityLineItemEvent__e(
                OpportunityLineItemId__c = oli.Id,
                OpportunityId__c = testOpp.Id,
                RecordAction__c = 'INSERT'
            ));
        }
        
        // Process events using subscriber
        OpportunityLineItemEventSubscriber.handleEvents(testEvents);
        System.debug('Platform events processed');
        
        // Query updated Opportunity
        System.debug('\n--- Verifying Results ---');
        Opportunity updatedOpp = [SELECT Id, Allotment__c FROM Opportunity WHERE Id = :testOpp.Id];
        
        System.debug('Updated Opportunity Allotment__c: ' + updatedOpp.Allotment__c);
        System.debug('Expected Allotment__c: 600');
        
        // Assertion
        System.assertEquals(600, updatedOpp.Allotment__c, 
                          'Opportunity Allotment should be 600 (sum of 100 + 200 + 300)');
        
        System.debug('✓ TEST PASSED: Allotment aggregation working correctly');
        System.debug('========== TEST COMPLETED SUCCESSFULLY ==========\n');
    }
    
    /**
     * Test updating OpportunityLineItem Allotment value
     * This test verifies:
     * 1. Creating OLI with Allotment 100
     * 2. Updating OLI Allotment to 500
     * 3. Opportunity total updates to 500
     */
    @IsTest
    static void testOpportunityLineItemUpdateAndAllotmentRecalculation() {
        System.debug('\n========== TEST: OLI UPDATE AND ALLOTMENT RECALCULATION ==========');
        
        // Get test Opportunity
        Opportunity testOpp = [SELECT Id, Allotment__c FROM Opportunity LIMIT 1];
        System.debug('Retrieved Opportunity: ' + testOpp.Id);
        System.debug('Initial Opportunity Allotment__c: ' + testOpp.Allotment__c);
        
        // Create Pricebook Entry
        List<Pricebook2> pb = [SELECT Id FROM Pricebook2 WHERE IsStandard = true LIMIT 1];
        
        Product2 testProduct = new Product2(
            Name = 'Test Product Update',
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
        
        // Create single OpportunityLineItem
        System.debug('\n--- Creating Initial OpportunityLineItem ---');
        OpportunityLineItem oli = new OpportunityLineItem(
            OpportunityId = testOpp.Id,
            PricebookEntryId = pbe.Id,
            Quantity = 1,
            UnitPrice = 100,
            Allotment__c = 100
        );
        insert oli;
        System.debug('OLI created: ' + oli.Id + ', Allotment__c: 100');
        
        // Process INSERT event
        List<OpportunityLineItemEvent__e> insertEvents = new List<OpportunityLineItemEvent__e>{
            new OpportunityLineItemEvent__e(
                OpportunityLineItemId__c = oli.Id,
                OpportunityId__c = testOpp.Id,
                RecordAction__c = 'INSERT'
            )
        };
        OpportunityLineItemEventSubscriber.handleEvents(insertEvents);
        
        Opportunity oppAfterInsert = [SELECT Id, Allotment__c FROM Opportunity WHERE Id = :testOpp.Id];
        System.debug('After INSERT - Opportunity Allotment__c: ' + oppAfterInsert.Allotment__c);
        System.assertEquals(100, oppAfterInsert.Allotment__c, 'Allotment should be 100 after insert');
        
        // Update OpportunityLineItem Allotment
        System.debug('\n--- Updating OpportunityLineItem ---');
        oli.Allotment__c = 500;
        update oli;
        System.debug('OLI updated: ' + oli.Id + ', New Allotment__c: 500');
        
        // Process UPDATE event
        List<OpportunityLineItemEvent__e> updateEvents = new List<OpportunityLineItemEvent__e>{
            new OpportunityLineItemEvent__e(
                OpportunityLineItemId__c = oli.Id,
                OpportunityId__c = testOpp.Id,
                RecordAction__c = 'UPDATE'
            )
        };
        OpportunityLineItemEventSubscriber.handleEvents(updateEvents);
        
        // Verify update
        System.debug('\n--- Verifying Results After Update ---');
        Opportunity oppAfterUpdate = [SELECT Id, Allotment__c FROM Opportunity WHERE Id = :testOpp.Id];
        System.debug('After UPDATE - Opportunity Allotment__c: ' + oppAfterUpdate.Allotment__c);
        System.debug('Expected Allotment__c: 500');
        
        System.assertEquals(500, oppAfterUpdate.Allotment__c, 
                          'Opportunity Allotment should be 500 after OLI update');
        
        System.debug('✓ TEST PASSED: Allotment recalculation working correctly');
        System.debug('========== TEST COMPLETED SUCCESSFULLY ==========\n');
    }
    
    /**
     * Test multiple OpportunityLineItems for same Opportunity
     * Verifies aggregation across multiple records
     */
    @IsTest
    static void testMultipleOpportunityLineItemsAggregation() {
        System.debug('\n========== TEST: MULTIPLE OLI AGGREGATION ==========');
        
        Opportunity testOpp = [SELECT Id, Allotment__c FROM Opportunity LIMIT 1];
        System.debug('Opportunity: ' + testOpp.Id);
        
        List<Pricebook2> pb = [SELECT Id FROM Pricebook2 WHERE IsStandard = true LIMIT 1];
        
        Product2 testProduct = new Product2(
            Name = 'Bulk Test Product',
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
        
        // Create 5 OpportunityLineItems with varying Allotments
        System.debug('\n--- Creating 5 OpportunityLineItems ---');
        List<OpportunityLineItem> oliList = new List<OpportunityLineItem>();
        Decimal expectedTotal = 0;
        
        for (Integer i = 1; i <= 5; i++) {
            Decimal allotmentValue = i * 100;
            OpportunityLineItem oli = new OpportunityLineItem(
                OpportunityId = testOpp.Id,
                PricebookEntryId = pbe.Id,
                Quantity = i,
                UnitPrice = 100,
                Allotment__c = allotmentValue
            );
            oliList.add(oli);
            expectedTotal += allotmentValue;
            System.debug('OLI ' + i + ' prepared - Allotment__c: ' + allotmentValue);
        }
        
        System.debug('Total OLIs: ' + oliList.size());
        System.debug('Expected Total Allotment: ' + expectedTotal + 
                    ' (100+200+300+400+500)');
        
        insert oliList;
        System.debug('All OLIs inserted');
        
        // Process all events
        System.debug('\n--- Processing Platform Events ---');
        List<OpportunityLineItemEvent__e> events = new List<OpportunityLineItemEvent__e>();
        for (OpportunityLineItem oli : oliList) {
            events.add(new OpportunityLineItemEvent__e(
                OpportunityLineItemId__c = oli.Id,
                OpportunityId__c = testOpp.Id,
                RecordAction__c = 'INSERT'
            ));
        }
        
        OpportunityLineItemEventSubscriber.handleEvents(events);
        
        // Verify
        System.debug('\n--- Verifying Results ---');
        Opportunity updatedOpp = [SELECT Id, Allotment__c FROM Opportunity WHERE Id = :testOpp.Id];
        System.debug('Final Opportunity Allotment__c: ' + updatedOpp.Allotment__c);
        System.debug('Expected Allotment__c: ' + expectedTotal);
        
        System.assertEquals(expectedTotal, updatedOpp.Allotment__c,
                          'Opportunity Allotment should equal sum of all OLI allotments');
        
        System.debug('✓ TEST PASSED: Multiple OLI aggregation working correctly');
        System.debug('========== TEST COMPLETED SUCCESSFULLY ==========\n');
    }
    
    /**
     * Test with null Allotment values
     * Verifies graceful handling of null values (should treat as 0)
     */
    @IsTest
    static void testNullAllotmentHandling() {
        System.debug('\n========== TEST: NULL ALLOTMENT HANDLING ==========');
        
        Opportunity testOpp = [SELECT Id, Allotment__c FROM Opportunity LIMIT 1];
        System.debug('Opportunity: ' + testOpp.Id);
        
        List<Pricebook2> pb = [SELECT Id FROM Pricebook2 WHERE IsStandard = true LIMIT 1];
        
        Product2 testProduct = new Product2(
            Name = 'Null Test Product',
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
        
        // Create OLIs: one with Allotment, one without (null)
        System.debug('\n--- Creating OLIs with Mixed Allotment Values ---');
        OpportunityLineItem oli1 = new OpportunityLineItem(
            OpportunityId = testOpp.Id,
            PricebookEntryId = pbe.Id,
            Quantity = 1,
            UnitPrice = 100,
            Allotment__c = 150
        );
        
        OpportunityLineItem oli2 = new OpportunityLineItem(
            OpportunityId = testOpp.Id,
            PricebookEntryId = pbe.Id,
            Quantity = 1,
            UnitPrice = 100
            // Allotment__c is null
        );
        
        insert new List<OpportunityLineItem>{oli1, oli2};
        System.debug('OLI 1 Allotment__c: 150');
        System.debug('OLI 2 Allotment__c: null (should be treated as 0)');
        System.debug('Expected Total: 150');
        
        // Process events
        System.debug('\n--- Processing Platform Events ---');
        List<OpportunityLineItemEvent__e> events = new List<OpportunityLineItemEvent__e>();
        events.add(new OpportunityLineItemEvent__e(
            OpportunityLineItemId__c = oli1.Id,
            OpportunityId__c = testOpp.Id,
            RecordAction__c = 'INSERT'
        ));
        events.add(new OpportunityLineItemEvent__e(
            OpportunityLineItemId__c = oli2.Id,
            OpportunityId__c = testOpp.Id,
            RecordAction__c = 'INSERT'
        ));
        
        OpportunityLineItemEventSubscriber.handleEvents(events);
        
        // Verify
        System.debug('\n--- Verifying Results ---');
        Opportunity updatedOpp = [SELECT Id, Allotment__c FROM Opportunity WHERE Id = :testOpp.Id];
        System.debug('Final Opportunity Allotment__c: ' + updatedOpp.Allotment__c);
        System.debug('Expected: 150');
        
        System.assertEquals(150, updatedOpp.Allotment__c,
                          'Null Allotment should be treated as 0');
        
        System.debug('✓ TEST PASSED: Null allotment handled correctly');
        System.debug('========== TEST COMPLETED SUCCESSFULLY ==========\n');
    }
}
