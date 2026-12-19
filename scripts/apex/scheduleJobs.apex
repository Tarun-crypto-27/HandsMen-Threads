// Runs in the scheduling user's time zone. Existing names are left unchanged.
Set<String> names=new Set<String>();
for (CronTrigger job : [SELECT CronJobDetail.Name FROM CronTrigger WHERE State IN ('WAITING','ACQUIRED','EXECUTING','PAUSED')]) names.add(job.CronJobDetail.Name);
if (!names.contains('HandsMen Daily Inventory Sync')) System.schedule('HandsMen Daily Inventory Sync','0 0 2 * * ?',new InventoryBatchJob());
if (!names.contains('HandsMen Weekly Loyalty Points')) System.schedule('HandsMen Weekly Loyalty Points','0 0 0 ? * SUN',new LoyaltyPointsBatchJob());
if (!names.contains('HandsMen Midnight Bulk Orders')) System.schedule('HandsMen Midnight Bulk Orders','0 0 0 * * ?',new BulkOrderBatchJob());
