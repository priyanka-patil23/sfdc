/**
 * ProductInfoController.cls
 * -------------------------
 * Purpose:
 *  Exposes product pricing data to Lightning Web Components.
 *  Acts as the middle layer between UI (LWC) and business logic (Service).
 *
 * Responsibilities:
 *  - Accept Case Id from the UI.
 *  - Retrieve related Contact’s Product__c and Home_Country__c.
 *  - Delegate pricing lookup to ProductPricingService.
 *  - Return a ProductPricingDTO to the LWC.
 *
 * Notes:
 *  - @AuraEnabled(cacheable=true) allows client-side caching in LWC.
 *  - No DML or heavy processing — governor-safe.
 */
public with sharing class ProductInfoController {

    /**
     * getProductInfoByCaseId()
     * -------------------------
     * Description:
     *  Fetches the Case record using the provided Id,
     *  then reads the associated Contact’s Product and Country.
     *  Calls ProductPricingService to get the pricing details.
     *
     * @param caseId The Id of the Case record.
     * @return       ProductPricingDTO object containing pricing data.
     */
    @AuraEnabled(cacheable=true)
    public static ProductPricingDTO getProductInfoByCaseId(Id caseId) {
        ProductPricingDTO dto = new ProductPricingDTO();

        // --- Step 1: Validate Case Id ---
        if (caseId == null) {
            dto.message = 'No Case Id provided.';
            return dto;
        }

        try {
            // --- Step 2: Query Case and related Contact fields in one SOQL ---
            Case caseRecord = [
                SELECT Id, Contact__r.Id, Contact__r.Product__c, Contact__r.Home_Country__c
                FROM Case
                WHERE Id = :caseId
                LIMIT 1
            ];

            // --- Step 3: Validate that Case has a linked Contact ---
            if (caseRecord.Contact__c == null) {
                dto.message = 'Case is not linked to a Contact.';
                return dto;
            }

            String product = caseRecord.Contact__r.Product__c;
            String country = caseRecord.Contact__r.Home_Country__c;

            // --- Step 4: Delegate pricing lookup to Service class ---
            dto = ProductPricingService.getPricingFor(product, country);

            // --- Step 5: Return final DTO ---
            dto.product = product;
            dto.country = country;
            return dto;

        } catch (Exception ex) {
            // --- Handle unexpected runtime errors gracefully ---
            dto.message = 'Error fetching product info: ' + ex.getMessage();
            return dto;
        }
    }
}
