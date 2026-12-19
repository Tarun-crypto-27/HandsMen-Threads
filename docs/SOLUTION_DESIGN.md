# HandsMen Threads — Solution Design Document
## Objective
Customer, catalog, order, stock and marketing management using native Salesforce CRM, validated records, reminders and scheduled jobs.

## ERD
```mermaid
erDiagram
    HandsMen_Customer ||--o{ HandsMen_Order : places
    HandsMen_Product ||--o{ HandsMen_Order : ordered_product
    HandsMen_Order o|--o{ HandsMen_Product : college_reference_lookup
    HandsMen_Product ||--o{ Inventory : master_detail
    HandsMen_Customer o|--o{ Marketing_Campaign : targeted_customer
```
Order → Customer and Product lookups are enforced by Apex for non-rejected orders. The requested Product → Order lookup is retained as an optional college-reference field; it is not used for stock deductions. Inventory belongs to Product by master-detail. Every order is a single product; multi-line orders would need Order Items, not specified.

## Object model
| Object | Fields and data types |
|---|---|
| HandsMen Customer | Name text, Email email, Phone phone, FirstName & LastName text, Full Name text formula, Loyalty Status picklist, Total Purchases number(16,2), Loyalty Points number |
| HandsMen Product | Name text, SKU unique text, Price currency, Stock Quantity number (derived), HandsMen Order lookup |
| HandsMen Order | O-{0000} autonumber, Customer & Product lookups, Status picklist, Quantity number, Total Amount number(16,2), Customer Email email (derived), Processed checkbox |
| Inventory | I-{0000} autonumber, Warehouse text, Stock Quantity number, Stock Status text formula, HandsMen Product master-detail |
| Marketing Campaign | MC-{0000} autonumber, Start Date/End Date dates, HandsMen Customer lookup |

All objects reportable/searchable. Monetary quantities use the org's currency conventions (no currency conversion integration). Exact field definitions in force-app/main/default/objects.

## Automation ownership
| Operation | Component | When |
|---|---|---|
| Order quantity validation | OrderTriggerHandler | before insert/update |
| Order price, stock deduction, purchase accumulation | OrderTriggerHandler | confirmation once; processed guard |
| Stock sync | InventoryTrigger / InventoryService | after inventory DML |
| Loyalty tier | CustomerLoyaltyTrigger / LoyaltyService | purchase amount changes |
| Order confirmation email | Order Confirmation Flow + alert | update to Confirmed |
| Warehouse stock alert | Stock Alert Flow + alert | Inventory <5 |
| Daily loyalty repair | Loyalty Status Update Flow | daily per customer |
| Loyalty notification | Loyalty Email Flow | tier changes |
| Bulk orders | BulkOrderBatchJob | midnight, unprocessed only |
| Restock | InventoryBatchJob | daily 2 AM, total stock <10 |
| Loyalty points | LoyaltyPointsBatchJob | Sunday midnight |

Inventory is the stock source of truth. The product Stock Quantity field is a derived catalog snapshot; enter stock in Inventory records. Multiple warehouse rows supported; allocation order is unspecified. Database record locks and atomic transactions help avoid competing confirmations, but concurrent bulk/warehouse operations can produce lock errors; retry after reviewing the failed transaction. Processed order inputs are immutable to avoid silent financial corrections; a production reversal/returns workflow is out of scope. No separate financial system is integrated.

## Decisions and contradictions
- API naming standardized to HandsMen_*__c. FirstName/LastName concatenate with a space using Salesforce formula '&', not '+'.
- Screenshot inventory rule <=0 conflicted with valid exhausted inventory and error text. Corrected to <0; blank stock rejected.
- TotalAmount >0 rule exempts Rejection, which must have quantity and total 0. Positive Price added; campaign dates checked.
- Gmail validation uses exact domain instead of unsafe substring matching; required email for customers.
- Order quantity thresholds are strictly >500 confirmed, >200 pending, =0 rejection. No fractional quantities.
- Bronze below 500, Silver 500 through 1000, Gold above 1000. Points formula was not supplied; chosen one point per 10 purchase units.
- Stock status formula follows >10 Available else Low Stock. Alert threshold <5 is intentionally different.
- Nightly inventory +50 is a simulation, not a real supplier order. It creates a Main Warehouse row if needed.
- Marketing record name Auto Number follows Phase 4; Phase 7 calls it Campaign Name. Two unspecified users have demo names. User profile license inconsistency resolved with optional Salesforce Platform profile.
- Flow scheduling uses per-record scheduled interviews instead of a Get All plus loop to avoid DML-in-loop. Daily 3 AM is an assumption. All notification flows and the scheduled flow deploy Draft to avoid unreviewed sending/scheduling.
- Access is additive; the required common profile may grant more inventory read access than a strict least-privilege Sales/Marketing deployment. Use team-specific profiles for production.
- No external warehouse, payments, financial API, production org, or actual email service credentials were provided.

## Phase coverage
1 Use Case — this design; 2 User Story — this design and test plan; 3 Credentials — README; 4 Objects — custom metadata; 5 Tabs — tab metadata; 6 App — HandsMen Threads; 7 Fields — all object field/relationship files; 8 Data Configuration — validation rules and formulas; 9 Profiles — optional Platform 1 and Admin app/layout assignment; 10 Roles — CEO and teams; 11 Users — Apex provisioning script/manual license checks; 12 Permissions — permission sets and sharing metadata; 13 Templates/Alerts — Classic templates and workflow alerts; 14 Flows — four Draft flows; 15 Apex — handlers/triggers; 16 Batch — three Schedulable batch classes and script.
