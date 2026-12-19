trigger InventoryTrigger on Inventory__c (after insert, after update, after delete, after undelete) {
    InventoryService.synchronize(Trigger.isDelete ? null : Trigger.new,
        (Trigger.isUpdate || Trigger.isDelete) ? Trigger.old : null);
}
