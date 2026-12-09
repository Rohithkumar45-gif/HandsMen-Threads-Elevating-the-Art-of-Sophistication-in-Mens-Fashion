trigger StockDeduction on HandsMen_Product__c (before insert, before update) {

    for (HandsMen_Product__c product : Trigger.new) {

        if (product.Order__c != null && Trigger.isUpdate) {

            HandsMen_Product__c oldProduct = Trigger.oldMap.get(product.Id);

            if (oldProduct.Order__c == null && product.Order__c != null) {

                if (product.Stock_Quantity__c != null && product.Stock_Quantity__c > 0) {
                    product.Stock_Quantity__c =
                        product.Stock_Quantity__c - 1;
                }

            }
        }
    }
}
