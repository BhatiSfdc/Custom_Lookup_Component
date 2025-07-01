public with sharing class searchContactsController {
    public string accountName {get; set;}
    public List<Contact> contacts {get; set;}
    public void searchContacts() {
        // Query for related contacts record based on the entered account name
        contacts = [select FirstName, LastName From Contact Where Account.Name Like : '%' +accountName + '%'];
    }
}