# Test plan and execution status

The metadata XML/JSON, file references and ZIP integrity are checked locally by the packaging process. No authenticated Salesforce org was available. Apex source compilation, tests, code coverage, Flow activation, actual email sending, licensing, role visibility and batch execution must be checked after deployment.

| ID | Test | Expected |
|---|---|---|
| T01 | Deploy package in dry run | Success, no compile/component errors |
| T02 | App launch | 9 requested navigation items |
| T03 | Seed pending order 601 @ 2 | Total 1202, stock remains 605 |
| T04 | Update to Confirmed | Stock 4, purchases 1202, Gold, Processed true |
| T05 | Update processed order again | No repeated deduction or purchase |
| T06 | Change quantity of processed order / delete | Error |
| T07 | Pending 200 / Confirmed 500 / Rejection 1 | Error |
| T08 | Rejection 0 | Success; total 0 |
| T09 | Confirm beyond available stock | Error; no inventory change |
| T10 | Multiple orders same product | Correct aggregate deduction |
| T11 | Inventory -1; zero; 11 | Error; Low Stock; Available |
| T12 | Customer wrong domain | Error |
| T13 | Purchases 499 / 500 / 1000 / 1001 | Bronze / Silver / Silver / Gold |
| T14 | Low stock 4, activate flow and update | Alert to active Inventory role members |
| T15 | Update Pending to Confirmed | One confirmation to controlled test email |
| T16 | Weekly loyalty batch | 120 points for 1202 purchases |
| T17 | Inventory batch with 4 | 54; unaffected product >=10 |
| T18 | Scheduled jobs list | Midnight, Sunday midnight, daily 2 AM |
| T19 | Log in as each test role | Object access as profile + permission sets + sharing |
| T20 | Run all four Apex test classes | All tests pass; record real coverage |
| T21 | Seed/assignment/schedule scripts twice | No duplicate demo items/assignments/schedule names |
| T22 | Loyalty status change | Alert only when status changes |
| T23 | Run midnight reconciliation after confirmation | No duplicate deduction |
| T24 | Invalid campaign date order | Error |
| T25 | Multi-warehouse stock and high-volume insert | Consistent stock; check locks and governor limits |

Capture screenshots of App Launcher, objects, fields and ERD, validation failures, role hierarchy, user/profile/permission assignment, three templates and alerts, active flows, Apex test results, order and stock records, and Apex/Scheduled Jobs. Do not include credentials.
