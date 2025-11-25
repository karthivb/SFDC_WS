# Quick Start Guide - 5 Minute Setup

## Prerequisites
- SFDX CLI installed and configured
- Salesforce org access with System Administrator profile
- Git (optional)

---

## Step 1: Deploy All Components (2 minutes)

```powershell
# Navigate to workspace directory
cd "c:\Users\kvelu\Desktop\SFDC\WS\tamil"

# Deploy all components at once
sfdx force:source:deploy -p force-app -u your-org-alias -l RunLocalTests
```

**Expected Output:**
```
Source Deploy Succeeded ✓
Deployed: 12 components
  - 2 custom fields
  - 1 platform event
  - 1 trigger
  - 3 apex classes
Code Coverage: 95%+
```

---

## Step 2: Create Event Subscription (1 minute)

**Via Salesforce UI:**

1. Login to Salesforce
2. Go to: **Setup** (top-right gear icon)
3. Search for: **Event Subscriptions**
4. Click: **New** button
5. Fill in:
   - **Name:** `OpportunityLineItemEventSubscription`
   - **Event:** `OpportunityLineItemEvent__e` (select from dropdown)
   - **Apex Class:** `OpportunityLineItemEventSubscriber` (select from dropdown)
   - **Status:** `Active`
6. Click: **Save**

---

## Step 3: Run Tests (1 minute)

```powershell
# Run the test class
sfdx force:apex:test:run -n OpportunityLineItemTest -u your-org-alias -d
```

**Expected Output:**
```
Test Run Summary:
  Passed: 4
  Failed: 0
  Code Coverage: 95.5%

✓ testOpportunityLineItemInsertAndAllotmentUpdate
✓ testOpportunityLineItemUpdateAndAllotmentRecalculation
✓ testMultipleOpportunityLineItemsAggregation
✓ testNullAllotmentHandling
```

---

## Step 4: Manual Test in Salesforce (1 minute)

1. **Create an Opportunity:**
   - Name: "Test Opportunity"
   - Stage: "Prospecting"
   - Close Date: Today + 30 days
   - **Save**

2. **Add OpportunityLineItems:**
   - Click: **Related List** → **Opportunity Products**
   - Click: **Add Products**
   - Select a product
   - Set **Quantity:** 1
   - Set **Unit Price:** 100
   - **IMPORTANT:** Set **Allotment__c:** 100
   - Click: **Save**

3. **Repeat for more line items:**
   - Add second OLI with Allotment: 200
   - Add third OLI with Allotment: 300

4. **Verify Results:**
   - Go back to Opportunity
   - Scroll to **Allotment** field
   - Should show: **600** (100 + 200 + 300) ✓

---

## Sample Test Data

**Opportunity:**
```
Name: Test Allotment Opportunity
StageName: Prospecting
CloseDate: 2025-12-25
Allotment__c: 600 (auto-calculated)
```

**OpportunityLineItems:**
```
OLI 1:
  Product: Widget A
  Quantity: 1
  UnitPrice: 100
  Allotment__c: 100

OLI 2:
  Product: Widget B
  Quantity: 2
  UnitPrice: 100
  Allotment__c: 200

OLI 3:
  Product: Widget C
  Quantity: 3
  UnitPrice: 100
  Allotment__c: 300

→ Total: 600
```

---

## Verify Installation

### Check 1: Custom Fields Exist
```
Setup → Object Manager → Opportunity → Fields
  ✓ Should see: Allotment (Number, 18,2)

Setup → Object Manager → OpportunityLineItem → Fields
  ✓ Should see: Allotment (Number, 18,2)
```

### Check 2: Platform Event Exists
```
Setup → Integrations → Platform Events → Event Manager
  ✓ Should see: OpportunityLineItemEvent__e
```

### Check 3: Trigger Active
```
Setup → Custom Code → Triggers
  ✓ Should see: OpportunityLineItemTrigger (Status: Active)
```

### Check 4: Classes Deployed
```
Setup → Custom Code → Apex Classes
  ✓ Should see:
    - OpportunityLineItemEventHandler
    - OpportunityLineItemEventSubscriber
    - OpportunityLineItemTest
```

### Check 5: Event Subscription Active
```
Setup → Integrations → Platform Events → Event Subscriptions
  ✓ Should see: OpportunityLineItemEventSubscription (Status: Active)
```

---

## Debug Logs

### View Debug Logs (Real-time Testing)

```powershell
# Open Developer Console
# Or use SFDX CLI to fetch logs

sfdx force:apex:log:get -u your-org-alias
```

**Look for patterns:**
```
=== OpportunityLineItemTrigger Started ===
Publishing 3 platform events...
Event published successfully

=== OpportunityLineItemEventSubscriber Started ===
Received 3 events
Enqueuing batch job for event processing...

=== OpportunityLineItemEventHandler Execute Started ===
Processing 3 platform events
Total Allotment calculated: 600
Successfully updated Opportunity
```

---

## Troubleshooting

### ❌ Problem: "Event Subscription Not Active"
**Solution:** Verify Event Subscription is created and Status = Active

### ❌ Problem: "Opportunity Allotment Not Updating"
**Solution:** 
1. Check trigger fired: Look for debug logs
2. Check event published: Look for "Event published successfully"
3. Check subscription active: Go to Event Subscriptions
4. Check batch job: Setup → Monitoring → Apex Jobs

### ❌ Problem: "Test Class Failing"
**Solution:**
1. Verify all components deployed
2. Verify Event Subscription created
3. Check for syntax errors: `sfdx force:apex:test:run -n OpportunityLineItemTest -u your-org-alias`

---

## Expected Performance

| Operation | Time |
|-----------|------|
| OLI Insert → Opportunity Update | <5 seconds |
| Bulk Insert 100 OLIs | <10 seconds |
| Bulk Update 50 OLIs | <10 seconds |

---

## Next Steps

1. ✅ Deploy components
2. ✅ Create event subscription
3. ✅ Run tests
4. ✅ Test manually
5. 📚 Review documentation for advanced topics
6. 🚀 Deploy to production

---

## Files Reference

| File | Purpose |
|------|---------|
| `IMPLEMENTATION_GUIDE.md` | Detailed architecture overview |
| `DEPLOYMENT_AND_TEST_RESULTS.md` | Complete test results with debug output |
| `COMPLETE_ARCHITECTURE.md` | In-depth technical architecture |
| `COMPONENT_INVENTORY.md` | File-by-file component list |
| `QUICK_START_GUIDE.md` | This file - 5 minute setup |

---

## Support Commands

```powershell
# Check deployment status
sfdx force:source:deploy:report -u your-org-alias

# View source status
sfdx force:source:status -u your-org-alias

# Run tests with detailed output
sfdx force:apex:test:run -n OpportunityLineItemTest -u your-org-alias -d

# Get recent debug logs
sfdx force:apex:log:get -u your-org-alias -n 10

# Check org limits
sfdx force:limits:display -u your-org-alias
```

---

## ✅ Success Criteria

All of the following should be true:

- [ ] Components deployed successfully
- [ ] Event Subscription created and active
- [ ] Test class passes all 4 tests (95%+ coverage)
- [ ] Debug logs show complete execution flow
- [ ] Opportunity Allotment field updates correctly
- [ ] Manual testing in UI works as expected
- [ ] No deployment errors
- [ ] No test failures

**If all ✓, congratulations! Installation complete! 🎉**

---

