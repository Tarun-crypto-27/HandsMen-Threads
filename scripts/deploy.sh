#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
org="${1:-HandsMenThreads}"
mode="${2:-validate}"
sf org display --target-org "$org"
args=(--manifest manifest/package.xml --target-org "$org" --test-level RunSpecifiedTests --tests OrderTriggerHandlerTest --tests InventoryBatchJobTest --tests LoyaltyPointsBatchJobTest --tests BulkOrderBatchJobTest --wait 60)
if [[ "$mode" == validate ]]; then args+=(--dry-run); elif [[ "$mode" != deploy ]]; then exit 2; fi
sf project deploy start "${args[@]}"
