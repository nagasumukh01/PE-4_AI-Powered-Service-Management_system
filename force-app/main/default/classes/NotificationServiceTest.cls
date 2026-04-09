/**
 * NotificationServiceTest - Test class for the REST Callout Notification Service
 * 
 * Uses NotificationCalloutMock to simulate external API responses.
 * Tests both success and error scenarios.
 * 
 * @author  Smart CRM Team
 * @version 1.0
 */
@isTest
private class NotificationServiceTest {
    
    /**
     * Test: Successful notification send
     */
    @isTest
    static void testSendNotificationSuccess() {
        // Set mock
        Test.setMock(HttpCalloutMock.class, new NotificationCalloutMock());
        
        Test.startTest();
        NotificationService.sendNotification('Case CASE-0001 has been resolved.');
        Test.stopTest();
        
        // @future methods don't return values, so we verify no exceptions were thrown
        // The System.debug statements in the service class confirm execution
    }
    
    /**
     * Test: Notification with server error response
     */
    @isTest
    static void testSendNotificationServerError() {
        // Set mock to return 500 error
        Test.setMock(HttpCalloutMock.class, new NotificationCalloutMock(500, '{"error":"Internal Server Error"}'));
        
        Test.startTest();
        NotificationService.sendNotification('Test error handling');
        Test.stopTest();
        
        // Should not throw exception - errors are logged, not thrown
    }
    
    /**
     * Test: Case resolution notification
     */
    @isTest
    static void testSendCaseResolutionNotification() {
        Test.setMock(HttpCalloutMock.class, new NotificationCalloutMock());
        
        Test.startTest();
        NotificationService.sendCaseResolutionNotification(
            'CASE-0001',
            'Login issue',
            'customer@example.com',
            'Password was reset successfully.'
        );
        Test.stopTest();
    }
    
    /**
     * Test: Case resolution notification with 404 response
     */
    @isTest
    static void testCaseResolutionNotification404() {
        Test.setMock(HttpCalloutMock.class, new NotificationCalloutMock(404, '{"error":"Not Found"}'));
        
        Test.startTest();
        NotificationService.sendCaseResolutionNotification(
            'CASE-0002',
            'Billing issue',
            'customer2@example.com',
            'Charge was reversed.'
        );
        Test.stopTest();
    }
}
