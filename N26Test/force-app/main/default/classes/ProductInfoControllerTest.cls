/**
 * This class contains unit tests for validating the behavior of Apex classes
 * and triggers.
 *
 * Unit tests are class methods that verify whether a particular piece
 * of code is working properly. Unit test methods take no arguments,
 * commit no data to the database, and are flagged with the testMethod
 * keyword in the method definition.
 *
 * All test methods in an org are executed whenever Apex code is deployed
 * to a production org to confirm correctness, ensure code
 * coverage, and prevent regressions. All Apex classes are
 * required to have at least 75% code coverage in order to be deployed
 * to a production org. In addition, all triggers must have some code coverage.
 * 
 * The @isTest class annotation indicates this class only contains test
 * methods. Classes defined with the @isTest annotation do not count against
 * the org size limit for all Apex scripts.
 *
 * See the Apex Language Reference for more information about Testing and Code Coverage.
 */
@IsTest
private class ProductInfoControllerTest {
    @IsTest static void testController_ReturnsDTO() {
        
        Contact c = new Contact(FirstName='Test', LastName='User',
                                Product__c='Standard', Home_Country__c='DE');
        insert c;
        Case cs = new Case(Subject='Test', Status='New', ContactId=c.Id);
        insert cs;

        Test.startTest();
        ProductPricingDTO dto = ProductInfoController.getProductInfoByCaseId(cs.Id);
        Test.stopTest();

        System.assertNotEquals(null, dto);
        System.assertEquals('Standard', dto.product);
        System.assertEquals('DE', dto.country);
    }

    @IsTest static void testController_NoContact() {

        Case cs = new Case(Subject='No Contact', Status='New');
        insert cs;

        Test.startTest();
        ProductPricingDTO dto = ProductInfoController.getProductInfoByCaseId(cs.Id);
        Test.stopTest();

        System.assert(dto.message.contains('not linked'), 'Should detect missing Contact');
    }

    @IsTest static void test_NoPricingRecord_ReturnsMessage() {

        Contact c = new Contact(FirstName='Test', LastName='User',
                                Product__c='NonExistingProduct', Home_Country__c='DE');
        insert c;
        Case cs = new Case(Subject='Test Case', Status='New', ContactId=c.Id);
        insert cs;

        Test.startTest();
        ProductPricingDTO dto = ProductInfoController.getProductInfoByCaseId(cs.Id);
        Test.stopTest();

        System.assert(dto.message.contains('No pricing configuration found'),
                  'Expected message for missing pricing data');
    }
}
