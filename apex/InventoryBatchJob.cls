global class InventoryBatchJob implements Database.Batchable<SObject>, Schedulable {

    global Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator(
            'SELECT Id, Stock_Quantity__c FROM HandsMen_Product__c WHERE Stock_Quantity__c < 10'
        );
    }

    global void execute(Database.BatchableContext BC, List<SObject> records) {

        List<HandsMen_Product__c> productsToUpdate =
            new List<HandsMen_Product__c>();

        for (SObject record : records) {
            HandsMen_Product__c product =
                (HandsMen_Product__c) record;

            if (product.Stock_Quantity__c != null) {
                product.Stock_Quantity__c =
                    product.Stock_Quantity__c + 50;

                productsToUpdate.add(product);
            }
        }

        if (!productsToUpdate.isEmpty()) {
            Database.SaveResult[] results =
                Database.update(productsToUpdate, false);

            for (Integer i = 0; i < results.size(); i++) {
                if (!results[i].isSuccess()) {
                    for (Database.Error err : results[i].getErrors()) {
                        System.debug(
                            'Inventory Update Error: ' + err.getMessage()
                        );
                    }
                }
            }
        }
    }

    global void finish(Database.BatchableContext BC) {
        System.debug('Inventory Sync Completed');
    }

    global void execute(SchedulableContext SC) {
        Database.executeBatch(new InventoryBatchJob(), 200);
    }
}
