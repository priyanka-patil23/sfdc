
// Purpose: Fetch a Contact record by UUID stored in External_UUID__c.
// Why: Keep SOQL isolated and selective; makes code easier to test and maintain.
// How: Query using indexed External ID field; returns Contact or null.
public with sharing class SearchContact {
    public static Contact getContactByUUID(String uuid) {
        if (String.isBlank(uuid)) {
            return null;
        }
        List<Contact> contacts = [
            SELECT Id, FirstName, LastName, Email, Product__c, Home_Country__c, External_UUID__c
            FROM Contact
            WHERE External_UUID__c = :uuid
            LIMIT 1
        ];
        return contacts.isEmpty() ? null : contacts[0];
    }
}
