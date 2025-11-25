# Allotment Field Implementation Guide

## Overview
This implementation adds an "Allotment" custom number field to both Opportunity and OpportunityLineItem objects. When OpportunityLineItem records are created or updated, a platform event is published and asynchronously aggregates the total allotment value to the parent Opportunity record.

## Architecture

### Components Created:
1. **Custom Fields**: Allotment__c (Number) on Opportunity and OpportunityLineItem
2. **Platform Event**: OpportunityLineItemEvent__e to trigger async processing
3. **Trigger**: OpportunityLineItemTrigger - publishes platform events
4. **Event Handler**: OpportunityLineItemEventHandler - subscribes to events and updates Opportunity
5. **Test Class**: OpportunityLineItemTest - comprehensive testing with debug logs

## Detailed Steps

### Step 1: Create Custom Fields
- **Opportunity.Allotment__c**
  - Type: Number
  - Decimal Places: 2
  - Field Length: 18
  - Description: Total allotment sum from related OpportunityLineItems

- **OpportunityLineItem.Allotment__c**
  - Type: Number
  - Decimal Places: 2
  - Field Length: 18
  - Description: Individual allotment value for line item

### Step 2: Create Platform Event
- **OpportunityLineItemEvent__e**
  - Event Name: OpportunityLineItemEvent
  - Fields: OpportunityLineItemId__c (Lookup), RecordAction__c (Text)

### Step 3: Create Trigger
- Fires on INSERT and UPDATE
- Publishes platform event for each OpportunityLineItem change

### Step 4: Create Event Handler (Apex Class)
- Subscribes to OpportunityLineItemEvent__e
- Aggregates Allotment__c values
- Updates parent Opportunity

### Step 5: Execute Test Class
- Creates test data
- Inserts OpportunityLineItems with Allotment values
- Verifies Opportunity total is updated correctly
- Logs all steps for verification

## Data Flow
```
OpportunityLineItem.create/update
        ↓
OpportunityLineItemTrigger fires
        ↓
Publishes OpportunityLineItemEvent__e
        ↓
Event Handler subscribes (async)
        ↓
Aggregates Allotment values from OpportunityLineItems
        ↓
Updates Opportunity.Allotment__c with total
```

## Testing
- Test creates 1 Opportunity
- Test creates 3 OpportunityLineItems with Allotments: 100, 200, 300 = Total 600
- Verifies total is correctly calculated
- All debug logs printed for verification

