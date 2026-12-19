param([string]$Org = "HandsMenThreads", [switch]$Deploy)
$ErrorActionPreference = "Stop"
Set-Location (Split-Path $PSScriptRoot -Parent)
sf org display --target-org $Org
if ($LASTEXITCODE -ne 0) { throw "Authenticate first: sf org login web --alias $Org" }
$testNames = "OrderTriggerHandlerTest,InventoryBatchJobTest,LoyaltyPointsBatchJobTest,BulkOrderBatchJobTest"
if ($Deploy) {
    sf project deploy start --manifest manifest/package.xml --target-org $Org --test-level RunSpecifiedTests --tests OrderTriggerHandlerTest --tests InventoryBatchJobTest --tests LoyaltyPointsBatchJobTest --tests BulkOrderBatchJobTest --wait 60
} else {
    sf project deploy start --manifest manifest/package.xml --target-org $Org --dry-run --test-level RunSpecifiedTests --tests OrderTriggerHandlerTest --tests InventoryBatchJobTest --tests LoyaltyPointsBatchJobTest --tests BulkOrderBatchJobTest --wait 60
}
if ($LASTEXITCODE -ne 0) { throw "Review deployment errors before continuing." }
