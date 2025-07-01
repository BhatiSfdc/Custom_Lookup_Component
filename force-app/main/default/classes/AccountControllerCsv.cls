public with sharing class AccountControllerCsv {
    @AuraEnabled(cacheable=true)
    public static List<Account> getAccounts() {
        return [SELECT Id, Name, Phone, Website, Industry, BillingAddress, ShippingAddress, Type FROM Account];
    }
}