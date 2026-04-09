/**
 * NotificationCalloutMock - Mock class for HTTP callout testing
 * 
 * Salesforce requires all HTTP callouts to be mocked in test context.
 * This class implements HttpCalloutMock to simulate responses from
 * the external notification API.
 * 
 * @author  Smart CRM Team
 * @version 1.0
 */
@isTest
global class NotificationCalloutMock implements HttpCalloutMock {
    
    private Integer statusCode;
    private String responseBody;
    
    /**
     * Default constructor - returns 200 OK with success response
     */
    global NotificationCalloutMock() {
        this.statusCode = 200;
        this.responseBody = '{"status":"success","message":"Notification delivered"}';
    }
    
    /**
     * Custom constructor - allows specifying response details
     * @param statusCode HTTP status code to return
     * @param responseBody Response body string
     */
    global NotificationCalloutMock(Integer statusCode, String responseBody) {
        this.statusCode = statusCode;
        this.responseBody = responseBody;
    }
    
    /**
     * Implements the HttpCalloutMock interface.
     * Returns a mock HTTP response.
     */
    global HttpResponse respond(HttpRequest req) {
        HttpResponse response = new HttpResponse();
        response.setHeader('Content-Type', 'application/json');
        response.setStatusCode(this.statusCode);
        response.setBody(this.responseBody);
        return response;
    }
}
