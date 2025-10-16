/**
 * ProductPricingDTO.cls
 * ---------------------
 * Purpose:
 *  This class acts as a simple Data Transfer Object (DTO) that carries
 *  structured pricing data between Apex layers and the LWC.
 *
 * Why:
 *  - Keeps UI communication secure and predictable.
 *  - Prevents exposure of entire SObjects or unnecessary fields.
 *  - Decouples frontend from database schema changes.
 *
 * Note:
 *  No business logic lives here — only data fields.
 */
public with sharing class ProductPricingDTO {
    @AuraEnabled public String product;                   // Product name (e.g., "Standard", "Black")
    @AuraEnabled public String country;                   // Country code (e.g., "DE", "FR")
    @AuraEnabled public Decimal monthlyFee;               // Monthly subscription fee
    @AuraEnabled public String atmFeeOtherCurrencies;     // ATM fee description for other currencies
    @AuraEnabled public Decimal planFeePercent;           // Plan fee percentage (e.g., 1.7%)
    @AuraEnabled public Decimal cardReplacementCost;      // Card replacement cost
    @AuraEnabled public String message;                   // User-friendly message (e.g., missing config info)
}
