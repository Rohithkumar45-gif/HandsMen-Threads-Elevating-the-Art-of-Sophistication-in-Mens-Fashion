global class LoyaltyPointsBatchJob implements Database.Batchable<SObject>, Schedulable {

    global Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator(
            'SELECT Id, Total_Purchases__c, Loyalty_Points__c FROM HandsMen_Customer__c'
        );
    }

    global void execute(Database.BatchableContext BC, List<SObject> records) {

        List<HandsMen_Customer__c> customersToUpdate =
            new List<HandsMen_Customer__c>();

        for (SObject record : records) {
            HandsMen_Customer__c customer =
                (HandsMen_Customer__c) record;

            Decimal purchases = customer.Total_Purchases__c == null
                ? 0 : customer.Total_Purchases__c;

            customer.Loyalty_Points__c =
                (Integer)(purchases / 100);

            customersToUpdate.add(customer);
        }

        if (!customersToUpdate.isEmpty()) {
            update customersToUpdate;
        }
    }

    global void finish(Database.BatchableContext BC) {
        System.debug('Weekly Loyalty Points Calculation Completed');
    }

    global void execute(SchedulableContext SC) {
        Database.executeBatch(new LoyaltyPointsBatchJob(), 200);
    }
}
