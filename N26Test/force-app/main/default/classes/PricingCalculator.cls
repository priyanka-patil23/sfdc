// Purpose: Retrieve pricing data for a given Contact from Custom Metadata.
// Why: Keeps pricing editable by admins, avoids hardcoding.
// How: Query Product_Pricing__mdt for Product + Country match and build a map.
// Note: Fallback logic can be added here to handle corner cases (e.g., default pricing).

public with sharing class PricingCalculator {
    
    public static Map<String, Object> getPricingFor(Contact con) {
        Map<String, Object> productPricing = new Map<String, Object>{
            'monthlyCost' => null,
            'atmFeeOtherCurrencies' => null,
            'cardReplacementCost' => null
        };
        if (con == null || String.isBlank(con.Product__c) || String.isBlank(con.Home_Country__c)) {
            return productPricing;
        }

        List<Product_Pricing__mdt> productPricingRec = [
            SELECT Product__c, Country__c, Monthly_Cost__c, ATM_Fee_Other__c, Card_Replacement_Cost__c
            FROM Product_Pricing__mdt
            WHERE Product__c = :con.Product__c
            AND Country__c = :con.Home_Country__c
            LIMIT 1
        ];

        if (!productPricingRec.isEmpty()) {
            Product_Pricing__mdt rec = productPricingRec[0];
            productPricing.put('monthlyCost', rec.Monthly_Cost__c);
            productPricing.put('atmFeeOtherCurrencies', rec.ATM_Fee_Other__c);
            productPricing.put('cardReplacementCost', rec.Card_Replacement_Cost__c);
        }

        // Note: Fallback logic can be added here for global defaults.
        return productPricing;
    }
}
