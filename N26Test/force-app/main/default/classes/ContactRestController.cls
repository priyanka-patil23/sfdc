// Purpose: Apex REST endpoint that returns contact + pricing data for a given UUID.
// Why: OAuth 2.0 handles authentication, so code only needs to handle logic and errors.
// How: Validate path parameter, call helper classes, and return structured JSON.
@RestResource(urlMapping='/v1/contacts/*')
global with sharing class ContactRestController {
    @HttpGet
    global static void handleGet() {
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;

        // Salesforce automatically validates OAuth token.
        // If token is invalid, Salesforce won't invoke this method.

        // Extract UUID from path: /services/apexrest/v1/contacts/{uuid}
        String[] parts = req.requestURI.split('/');
        String uuid = (parts != null && parts.size() > 0) ? parts[parts.size()-1] : null;

        if (String.isBlank(uuid)) {
            res.statusCode = 400;
            res.responseBody = Blob.valueOf('{"error":"missing_uuid"}');
            return;
        }

        try {
            Contact con = SearchContact.getContactByUUID(uuid);
            if (con == null) {
                res.statusCode = 404;
                res.responseBody = Blob.valueOf('{"error":"not_found"}');
                return;
            }

            Map<String, Object> conDetails = new Map<String, Object>{
                'uuid' => uuid,
                'firstName' => con.FirstName,
                'lastName' => con.LastName,
                'email' => con.Email,
                'product' => con.Product__c,
                'homeCountry' => con.Home_Country__c,
                'pricing' => PricingCalculator.getPricingFor(con)
            };

            res.statusCode = 200;
            res.responseBody = Blob.valueOf(JSON.serializePretty(conDetails));

        } catch (Exception e) {
            res.statusCode = 500;
            res.responseBody = Blob.valueOf('{"error":"internal_error"}');
        }
    }
}
