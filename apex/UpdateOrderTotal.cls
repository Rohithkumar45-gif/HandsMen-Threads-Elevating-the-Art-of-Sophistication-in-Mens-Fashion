trigger UpdateOrderTotal on HandsMen_Order__c (after insert, after update) {

    Set<Id> orderIds = new Set<Id>();

    for (HandsMen_Order__c ord : Trigger.new) {
        orderIds.add(ord.Id);
    }

    Map<Id, Decimal> totalPriceMap = new Map<Id, Decimal>();

    for (AggregateResult result : [
        SELECT Order__c, SUM(Price__c) totalPrice
        FROM HandsMen_Product__c
        WHERE Order__c IN :orderIds
        GROUP BY Order__c
    ]) {
        totalPriceMap.put(
            (Id)result.get('Order__c'),
            (Decimal)result.get('totalPrice')
        );
    }

    List<HandsMen_Order__c> ordersToUpdate =
        new List<HandsMen_Order__c>();

    for (HandsMen_Order__c ord : Trigger.new) {

        if (totalPriceMap.containsKey(ord.Id)) {

            Decimal price = totalPriceMap.get(ord.Id);
            Decimal quantity = ord.Quantity__c == null
                ? 0 : ord.Quantity__c;

            Decimal calculatedTotal = price * quantity;

            if (ord.Total_Amount__c != calculatedTotal) {
                ordersToUpdate.add(new HandsMen_Order__c(
                    Id = ord.Id,
                    Total_Amount__c = calculatedTotal
                ));
            }
        }
    }

    if (!ordersToUpdate.isEmpty()) {
        update ordersToUpdate;
    }
}
