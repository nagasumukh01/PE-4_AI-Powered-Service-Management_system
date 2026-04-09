/**
 * NotificationService - REST API callout for case resolution notifications
 * 
 * Sends an HTTP POST request to an external notification service (email/SMS)
 * when a case is resolved. Uses @future(callout=true) for asynchronous execution
 * since callouts cannot be made from trigger context synchronously.
 * 
 * SETUP REQUIRED:
 * 1. Create a Named Credential called "Notification_API" in Salesforce Setup
 * 2. Add the endpoint URL to Remote Site Settings
 * 3. See docs/SETUP_GUIDE.md for detailed instructions
 * 
 * @author  Smart CRM Team
 * @version 1.0
 */
public with sharing class NotificationService {
    
    // ─── Configuration ──────────────────────────────────────────────────
    // Using a configurable endpoint. In production, use Named Credentials.
    // For demo purposes, this points to a mock endpoint.
    @TestVisible
    private static String ENDPOINT_URL = 'https://api.example.com/notifications';
    
    // ─── Send Notification (Async) ──────────────────────────────────────
    /**
     * Sends a notification message to the external REST API.
     * This method runs asynchronously using @future to avoid callout
     * restrictions in trigger context.
     * 
     * @param message The notification message to send
     */
    @future(callout=true)
    public static void sendNotification(String message) {
        try {
            HttpRequest req = new HttpRequest();
            req.setEndpoint(ENDPOINT_URL);
            req.setMethod('POST');
            req.setHeader('Content-Type', 'application/json');
            req.setTimeout(30000); // 30 second timeout
            
            // Build JSON payload
            Map<String, Object> payload = new Map<String, Object>{
                'message'   => message,
                'channel'   => 'email',
                'timestamp' => String.valueOf(DateTime.now()),
                'source'    => 'Smart CRM System'
            };
            req.setBody(JSON.serialize(payload));
            
            // Send the request
            Http http = new Http();
            HttpResponse res = http.send(req);
            
            // Log the response
            if (res.getStatusCode() == 200 || res.getStatusCode() == 201) {
                System.debug('NotificationService: Notification sent successfully.');
                System.debug('NotificationService: Response = ' + res.getBody());
            } else {
                System.debug('NotificationService: Failed with status ' + res.getStatusCode());
                System.debug('NotificationService: Response = ' + res.getBody());
            }
            
        } catch (Exception e) {
            // Log the error but don't throw - notifications should not block case updates
            System.debug('NotificationService: Exception occurred - ' + e.getMessage());
            System.debug('NotificationService: Stack trace - ' + e.getStackTraceString());
        }
    }
    
    // ─── Send Case Resolution Notification ──────────────────────────────
    /**
     * Convenience method to build and send a case resolution notification.
     * Formats the message with case details.
     * 
     * @param caseName        The case number (e.g., CASE-0001)
     * @param subject         The case subject
     * @param customerEmail   The customer's email address
     * @param resolutionNotes How the case was resolved
     */
    @future(callout=true)
    public static void sendCaseResolutionNotification(
        String caseName, 
        String subject, 
        String customerEmail, 
        String resolutionNotes
    ) {
        try {
            HttpRequest req = new HttpRequest();
            req.setEndpoint(ENDPOINT_URL);
            req.setMethod('POST');
            req.setHeader('Content-Type', 'application/json');
            req.setTimeout(30000);
            
            Map<String, Object> payload = new Map<String, Object>{
                'type'            => 'CASE_RESOLVED',
                'caseNumber'      => caseName,
                'subject'         => subject,
                'customerEmail'   => customerEmail,
                'resolutionNotes' => resolutionNotes,
                'timestamp'       => String.valueOf(DateTime.now()),
                'source'          => 'Smart CRM System'
            };
            req.setBody(JSON.serialize(payload));
            
            Http http = new Http();
            HttpResponse res = http.send(req);
            
            if (res.getStatusCode() == 200 || res.getStatusCode() == 201) {
                System.debug('NotificationService: Case resolution notification sent for ' + caseName);
            } else {
                System.debug('NotificationService: Failed for ' + caseName + ' - Status: ' + res.getStatusCode());
            }
            
        } catch (Exception e) {
            System.debug('NotificationService: Exception for case resolution - ' + e.getMessage());
        }
    }
}
