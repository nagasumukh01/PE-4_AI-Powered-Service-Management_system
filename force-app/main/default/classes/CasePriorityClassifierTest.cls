/**
 * CasePriorityClassifierTest - Test class for the AI Priority Classifier
 * 
 * Tests all classification scenarios:
 * - High priority keywords
 * - Medium priority keywords
 * - Low priority (no keywords)
 * - Mixed keywords
 * - Null/empty input
 * - Bulk classification
 * 
 * @author  Smart CRM Team
 * @version 1.0
 */
@isTest
private class CasePriorityClassifierTest {
    
    /**
     * Test: High priority keywords should return 'High' priority
     */
    @isTest
    static void testHighPriorityKeywords() {
        // Test with 'urgent' keyword
        CasePriorityClassifier.PredictionResult result = 
            CasePriorityClassifier.classifyPriority('Urgent server issue', 'The server is down and we need emergency help');
        
        System.assertEquals('High', result.priority, 'Should classify as High priority');
        System.assert(result.score >= 30, 'Score should be >= 30 for High priority');
    }
    
    /**
     * Test: 'error' and 'crash' keywords
     */
    @isTest
    static void testErrorAndCrashKeywords() {
        CasePriorityClassifier.PredictionResult result = 
            CasePriorityClassifier.classifyPriority('Application crash', 'Getting error when trying to login. Application crash on startup.');
        
        System.assertEquals('High', result.priority, 'Error + crash should be High priority');
        System.assert(result.score > 0, 'Score should be positive');
    }
    
    /**
     * Test: Medium priority keywords should return 'Medium' priority
     */
    @isTest
    static void testMediumPriorityKeywords() {
        CasePriorityClassifier.PredictionResult result = 
            CasePriorityClassifier.classifyPriority('Slow performance', 'The application has a delay when loading pages');
        
        System.assertEquals('Medium', result.priority, 'Should classify as Medium priority');
        System.assert(result.score >= 10, 'Score should be >= 10 for Medium priority');
        System.assert(result.score < 30, 'Score should be < 30 for Medium (not High)');
    }
    
    /**
     * Test: No keywords should return 'Low' priority
     */
    @isTest
    static void testLowPriorityNoKeywords() {
        CasePriorityClassifier.PredictionResult result = 
            CasePriorityClassifier.classifyPriority('General inquiry', 'I would like to know more about your product features.');
        
        System.assertEquals('Low', result.priority, 'Should classify as Low priority when no keywords match');
        System.assertEquals(0, result.score, 'Score should be 0 when no keywords match');
    }
    
    /**
     * Test: Null and empty input should return Low priority
     */
    @isTest
    static void testNullAndEmptyInput() {
        // Null inputs
        CasePriorityClassifier.PredictionResult result1 = 
            CasePriorityClassifier.classifyPriority(null, null);
        System.assertEquals('Low', result1.priority, 'Null input should return Low');
        System.assertEquals(0, result1.score, 'Null input score should be 0');
        
        // Empty strings
        CasePriorityClassifier.PredictionResult result2 = 
            CasePriorityClassifier.classifyPriority('', '');
        System.assertEquals('Low', result2.priority, 'Empty input should return Low');
        System.assertEquals(0, result2.score, 'Empty input score should be 0');
    }
    
    /**
     * Test: Mixed keywords from both High and Medium categories
     */
    @isTest
    static void testMixedKeywords() {
        CasePriorityClassifier.PredictionResult result = 
            CasePriorityClassifier.classifyPriority('Critical bug', 'There is a critical bug causing slow performance');
        
        System.assertEquals('High', result.priority, 'Mixed keywords with critical should be High');
        System.assert(result.score >= 30, 'Mixed keyword score should exceed High threshold');
    }
    
    /**
     * Test: Score should be capped at 100
     */
    @isTest
    static void testScoreCapping() {
        // Use many keywords to try to exceed 100
        CasePriorityClassifier.PredictionResult result = 
            CasePriorityClassifier.classifyPriority(
                'urgent critical emergency', 
                'error failure crash down outage broken severe delay issue problem slow bug incorrect wrong glitch missing'
            );
        
        System.assert(result.score <= 100, 'Score should be capped at 100');
        System.assertEquals('High', result.priority, 'Many keywords should be High');
    }
    
    /**
     * Test: Bulk classification using classifyCases method
     */
    @isTest
    static void testBulkClassification() {
        List<Service_Case__c> cases = new List<Service_Case__c>();
        
        // Create test cases with different descriptions
        cases.add(new Service_Case__c(
            Subject__c = 'Urgent issue',
            Description__c = 'Critical error on production',
            Status__c = 'New'
        ));
        cases.add(new Service_Case__c(
            Subject__c = 'Slow loading',
            Description__c = 'Pages have a delay',
            Status__c = 'New'
        ));
        cases.add(new Service_Case__c(
            Subject__c = 'Question',
            Description__c = 'How do I use the product?',
            Status__c = 'New'
        ));
        
        // Classify all cases
        CasePriorityClassifier.classifyCases(cases);
        
        // Verify priorities
        System.assertEquals('High', cases[0].Priority__c, 'First case should be High');
        System.assertEquals('Medium', cases[1].Priority__c, 'Second case should be Medium');
        System.assertEquals('Low', cases[2].Priority__c, 'Third case should be Low');
        
        // Verify scores are set
        System.assertNotEquals(null, cases[0].AI_Prediction_Score__c, 'Score should be set');
        System.assertNotEquals(null, cases[1].AI_Prediction_Score__c, 'Score should be set');
    }
    
    /**
     * Test: Case-insensitive keyword matching
     */
    @isTest
    static void testCaseInsensitiveMatching() {
        CasePriorityClassifier.PredictionResult result = 
            CasePriorityClassifier.classifyPriority('URGENT HELP NEEDED', 'CRITICAL ERROR OCCURRED');
        
        System.assertEquals('High', result.priority, 'Should match keywords regardless of case');
    }
}
