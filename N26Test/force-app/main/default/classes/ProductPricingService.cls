/**
 * ProductPricingService.cls
 * -------------------------
 * Purpose:
 *  Retrieves pricing details for a given Product and Country
 *  by querying Custom Metadata (Product_Pricing__mdt).
 *
 *  This version removes the 'DEFAULT' country fallback logic,
 *  meaning pricing must exist for an exact Product–Country pair.
 *
 * Design Notes:
 *  - No in-memory cache (each call performs one SOQL query).
 *  - No fallback. If a matching record isn’t found, a clear message is returned.
 *  - Designed for direct use by the ProductInfoController, which
 *    serves the LWC component on Case record pages.
 *
 * Governor Safety:
 *  - 1 SOQL query per call.
 *  - Read-only operations, no DML.
 */

public with sharing class ProductPricingService {

    /**
     * getPricingFor()
     * ----------------
     * Description:
     *  Fetches pricing configuration for a given Product and Country.
     *  If no record is found, a message explaining the missing configuration
     *  is returned to the UI through ProductPricingDTO.
     *
     * @param product  The product name (e.g., 'Standard')
     * @param country  The home country code (e.g., 'DE')
     * @return         ProductPricingDTO containing pricing details or a message
     */
    public static ProductPricingDTO getPricingFor(String product, String country) {
        ProductPricingDTO dto = new ProductPricingDTO();

        // --- Step 1: Input validation ---
        // If either field is blank, return a friendly message for the user.
        if (String.isBlank(product) || String.isBlank(country)) {
            dto.message = 'Product or Home Country is missing.';
            return dto;
        }

        try {
            // --- Step 2: Query Custom Metadata for exact product-country combination ---
            // We query Product_Pricing__mdt for a record that exactly matches both values.
            List<Product_Pricing__mdt> records = [
                SELECT Product__c, Country__c, Monthly_Fee__c, ATM_Fee_Other__c,
                       Plan_Fee_Percent__c, Card_Replacement_Cost__c
                FROM Product_Pricing__mdt
                WHERE Product__c = :product
                  AND Country__c = :country
                  AND (Active__c = TRUE OR Active__c = NULL)
                LIMIT 1
            ];

            // --- Step 3: If record found, populate DTO and return it ---
            if (!records.isEmpty()) {
                Product_Pricing__mdt record = records[0];
                dto.product = record.Product__c;
                dto.country = record.Country__c;
                dto.monthlyFee = record.Monthly_Fee__c;
                dto.atmFeeOtherCurrencies = record.ATM_Fee_Other__c;
                dto.planFeePercent = record.Plan_Fee_Percent__c;
                dto.cardReplacementCost = record.Card_Replacement_Cost__c;
                return dto;
            }

            // --- Step 4: If no record found, return message for UI ---
            dto.message = 'No pricing configuration found for Product ' + product +
                          ' in Country ' + country + '. Please verify metadata.';
            return dto;

        } catch (Exception ex) {
            // --- Step 5: Handle unexpected errors gracefully ---
            dto.message = 'Error retrieving pricing data: ' + ex.getMessage();
            return dto;
        }
    }
}
