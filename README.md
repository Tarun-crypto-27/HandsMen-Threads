# HandsMen Threads — Salesforce Developer Edition

A native Salesforce DX project based on the 16 college-workspace phases supplied in screenshots. No Anti Gravity, Cursor, VS Code, external backend or paid cloud service is required. Use Salesforce CLI and the Salesforce web UI.

## 1. Before deployment (Windows)

1. Extract this ZIP completely. Open the extracted HandsMen-Threads folder, where sfdx-project.json is located.
2. In the File Explorer address bar type **cmd**, then press Enter.
3. Check Salesforce CLI: `sf --version`. If missing, install Salesforce CLI from https://developer.salesforce.com/tools/salesforcecli and reopen CMD.
4. Log in and authorize your intended Developer Edition:

```bat
sf org login web --alias HandsMenThreads
sf org list
sf org display --target-org HandsMenThreads
```

Check the username and organization ID. Prefer a fresh Developer Edition; do not accidentally deploy over an unrelated application. The package uses five generic custom objects and roles; existing same-name components may be modified. The CEO role and Admin profile are included (limited changes) so check for collisions first. Never commit credentials.

## 2. Validate, then deploy

The main manifest excludes the optional custom Platform 1 profile because Developer Edition license availability varies. The full manifest includes it.

```bat
sf project deploy start --manifest manifest/package.xml --target-org HandsMenThreads --dry-run --test-level RunSpecifiedTests --tests OrderTriggerHandlerTest --tests InventoryBatchJobTest --tests LoyaltyPointsBatchJobTest --tests BulkOrderBatchJobTest --wait 60
```

If the validation reports success, deploy:

```bat
sf project deploy start --manifest manifest/package.xml --target-org HandsMenThreads --test-level RunSpecifiedTests --tests OrderTriggerHandlerTest --tests InventoryBatchJobTest --tests LoyaltyPointsBatchJobTest --tests BulkOrderBatchJobTest --wait 60
```

Alternatively Windows PowerShell: `powershell -ExecutionPolicy Bypass -File scripts/deploy.ps1` (validation), then add `-Deploy` to deploy. For Mac/Linux: `bash scripts/deploy.sh HandsMenThreads validate` then `bash scripts/deploy.sh HandsMenThreads deploy`.

Do not skip validation. If deployment fails, capture the full component, problem, and line number, or run `sf project deploy report --job-id YOUR_DEPLOY_ID --target-org HandsMenThreads`. Salesforce compilation and metadata validation require a real authorized org and were not performed while generating this ZIP.

## 3. Open the application

```bat
sf org assign permset --name HandsMen_Admin --target-org HandsMenThreads
sf org open --target-org HandsMenThreads
```

App Launcher (nine dots) → View All → HandsMen Threads. Navigation: HandsMen Customers, HandsMen Orders, Inventory, HandsMen Products, Reports, Dashboards, Accounts, Contacts, Marketing Campaigns. If the app or field is missing, use Setup → Permission Sets → HandsMen Admin → Manage Assignments, and Setup → App Manager → HandsMen Threads → Edit → User Profiles. Check Object Manager → each object → Page Layout Assignment; assign the provided layout to System Administrator and relevant profiles if needed.

## 4. Sample records and demo (keep all email flows Draft first)

```bat
sf apex run --file scripts/apex/seedData.apex --target-org HandsMenThreads
```

Seed creates a customer, products, stock rows, one pending order and one marketing campaign. The demo email is fictional; replace it with an address you control before activating any email flow. Do NOT enable email notifications or schedule jobs before reviewing their effects.

- Open HandsMen Orders and change the demo pending order (quantity 601) to Confirmed. Expected total: 1202, product/inventory stock: 4, customer Total Purchases: 1202, tier Gold.
- Edit the same confirmed order without changing financial inputs. Stock and purchases must remain the same.
- Try Pending quantity 200 or Confirmed quantity 500. Both should be rejected. Rejection with quantity 0 succeeds and amount is 0.
- Open Inventory; stock 4 means Low Stock, stock 11 means Available. Zero is allowed, negative stock is rejected.
- Try a customer with an invalid or non-Gmail email. The validation rule rejects it.

## 5. Data security (phases 9–12)

A Salesforce Platform license is different from a full Salesforce license. Screenshot instructions conflict between cloning Standard User and choosing Salesforce Platform. The included custom profile uses Salesforce Platform; deploy it with the full manifest if that license is available:

```bat
sf project deploy start --manifest manifest/full-package.xml --target-org HandsMenThreads --dry-run --test-level RunSpecifiedTests --tests OrderTriggerHandlerTest --tests InventoryBatchJobTest --tests LoyaltyPointsBatchJobTest --tests BulkOrderBatchJobTest --wait 60
sf project deploy start --manifest manifest/full-package.xml --target-org HandsMenThreads --test-level RunSpecifiedTests --tests OrderTriggerHandlerTest --tests InventoryBatchJobTest --tests LoyaltyPointsBatchJobTest --tests BulkOrderBatchJobTest --wait 60
```

If profile deployment fails due to org-specific restrictions: Setup → Profiles → clone a compatible Salesforce Platform user profile (often Standard Platform User) as **Platform 1**. Enable Product Read/Create, Inventory Read/Create/Edit; disable Delete and unnecessary View All/Modify All. Assign the provided layouts and app visibility; use permission sets for additional access.

Setup → Roles: verify Sales, Inventory, Marketing beneath CEO. Setup → Company Information: check available Salesforce Platform licenses before creating users. You may create Niklaus Mikaelson (Sales), Kol Mikaelson (Inventory), Demo Marketing and Demo Sales as placeholders for the two unspecified users. Use your own email, globally unique usernames and the Platform 1 profile.

Optional scripts: edit scripts/apex/createUsers.apex (ownedEmail and createActiveUsers), then run:

```bat
sf apex run --file scripts/apex/createUsers.apex --target-org HandsMenThreads
sf apex run --file scripts/apex/assignPermissionSets.apex --target-org HandsMenThreads
```

Licenses may prevent four active users; do not purchase licenses just for this demo. Capture successful users and manually create others if licenses allow. If manually creating users, assign permission sets manually: Sales → Permission_Platform_1; Inventory → HandsMen_Inventory; Marketing → HandsMen_Marketing. The script only assigns users whose generated usernames match.

Private sharing and CEO-subordinate owner-sharing rules supplement object permissions. Inventory inherits Product record access. Assign sample record owners to the appropriate Sales/Inventory/Marketing or CEO role to demonstrate sharing; a System Administrator without a role may need manual shares. The common Platform 1 profile has additive Product/Inventory permissions for all users on that profile; for strict production separation, use a minimal baseline profile and team-specific permission sets instead. Apex triggers execute system business operations; permissions limit interactive record access.

## 6. Email and Flows (phases 13–14)

1. Setup → Classic Email Templates → Unfiled Public Email Templates: preview the three templates. Verify merge fields by sending a test to an address you control.
2. Setup → Email Alerts: verify Order Confirmation Email Alert (Order Customer_Email__c), Low Stock Alert (Inventory role), Loyalty Program Alert (Customer Email__c).
3. In Setup → Deliverability, enable All Email only when you are ready to send test mail. Verify the sender/user email, domain restrictions and role membership. Developer Edition limits and email verification can prevent delivery.
4. Setup → Flows → open each Draft flow, review and activate only after confirming recipients.
   - Order Confirmation Flow: Update only; Status becomes Confirmed. Insert as Confirmed deliberately does not email to match college written instructions.
   - Stock Alert Flow: create/update inventory below 5; repeated updates may send repeated alerts as required.
   - Loyalty Status Update Flow: daily scheduled record-based calculation; adjust the start date to the future and time to your org's preferred time (suggest 3 AM). Each interview checks the tier and updates only changed records.
   - Loyalty Email Flow: extra flow required to send loyalty notification when a customer's tier changes; avoid enabling until recipient verified.
5. For a safe end-to-end demo use your own Gmail on the customer; create a pending order then confirm it. Confirm email receipt, low-stock recipient and loyalty update. Never send mail to a guessed address.

The daily flow reconciles tier only when stale; the trigger calculates immediately on purchase changes. The email flow reacts only to actual tier change, avoiding duplicate updates and duplicate emails for the same change. Flows are delivered Draft intentionally; activation is not proven. If the platform rejects a flow or template metadata field, inspect Flow Builder or the specific component deployment error; do not assume the flow is active.

## 7. Run and schedule batch jobs (phase 16)

Run manually first, and inspect Setup → Apex Jobs:

```bat
sf apex run --file scripts/apex/runInventoryBatch.apex --target-org HandsMenThreads
sf apex run --file scripts/apex/runLoyaltyBatch.apex --target-org HandsMenThreads
sf apex run --file scripts/apex/runBulkOrders.apex --target-org HandsMenThreads
```

Then schedule all three once:

```bat
sf apex run --file scripts/apex/scheduleJobs.apex --target-org HandsMenThreads
```

Setup → Scheduled Jobs: daily inventory 2 AM, weekly loyalty Sunday midnight, midnight order reconciliation. Apex scheduling uses the scheduling user's timezone. Stock <10 adds 50 units to a warehouse bin (simulated restocking), then syncs product stock. Points = floor(total purchases / 10), recomputed rather than added repeatedly. Midnight reconciliation processes only unprocessed Confirmed orders using the same trigger; ordinary confirmed orders are already processed, so no duplicate purchase or deduction. Financial record here means the order total and customer purchase total; no external ledger or warehouse API was supplied.

## 8. Apex tests and verification

```bat
sf apex run test --tests OrderTriggerHandlerTest --tests InventoryBatchJobTest --tests LoyaltyPointsBatchJobTest --tests BulkOrderBatchJobTest --target-org HandsMenThreads --code-coverage --result-format human --wait 30
```

Target ≥75% coverage; check actual results rather than claiming coverage. See docs/TEST_PLAN.md and docs/SOLUTION_DESIGN.md. The local XML/file checks are not Salesforce compilation, email delivery, data-access, job execution or Apex runtime tests.

## 9. GitHub submission (optional)

From the project directory, after tests pass:

```bat
git init
git add .
git commit -m "Implement HandsMen Threads Salesforce project"
git branch -M main
git remote add origin YOUR_NEW_GITHUB_REPOSITORY_URL
git push -u origin main
```

Do not reuse the previous college project repository. Do not commit Salesforce authentication data, real customer emails, or passwords.

Official references:
- https://developer.salesforce.com/docs/platform/salesforce-cli-reference/guide/cli_reference_project_deploy_start.html
- https://developer.salesforce.com/docs/platform/api-metadata/references/meta-types/metadata-workflow.html
- https://help.salesforce.com/s/articleView?id=flow_concepts_trigger_schedule.htm&type=5
