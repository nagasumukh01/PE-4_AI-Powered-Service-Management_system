/**
 * CasePriorityClassifier - AI-like keyword-based priority prediction engine
 * 
 * This class analyzes the Subject and Description of a Service Case to automatically
 * determine its priority level. It uses keyword matching with weighted scoring
 * to simulate AI-powered classification.
 * 
 * KEYWORD CATEGORIES:
 * - HIGH priority: "urgent", "critical", "error", "failure", "crash", "down", "emergency", "outage"
 * - MEDIUM priority: "delay", "issue", "problem", "slow", "bug", "incorrect", "wrong"
 * - LOW priority: Everything else (default)
 * 
 * SCORING:
 * - Each HIGH keyword match = 15 points
 * - Each MEDIUM keyword match = 8 points
 * - Score > 30 = High priority
 * - Score 10-30 = Medium priority
 * - Score < 10 = Low priority
 * - Final confidence = min(score, 100)
 * 
 * @author  Smart CRM Team
 * @version 1.0
 */
public with sharing class CasePriorityClassifier {
    
    // ─── Keyword Maps ──────────────────────────────────────────────────
    // HIGH priority keywords with their individual weights
    private static final Map<String, Integer> HIGH_KEYWORDS = new Map<String, Integer>{
        'urgent'    => 20,
        'critical'  => 20,
        'error'     => 15,
        'failure'   => 18,
        'crash'     => 18,
        'down'      => 15,
        'emergency' => 20,
        'outage'    => 18,
        'broken'    => 15,
        'severe'    => 16
    };
    
    // MEDIUM priority keywords with their individual weights
    private static final Map<String, Integer> MEDIUM_KEYWORDS = new Map<String, Integer>{
        'delay'     => 8,
        'issue'     => 8,
        'problem'   => 10,
        'slow'      => 8,
        'bug'       => 10,
        'incorrect' => 9,
        'wrong'     => 8,
        'glitch'    => 9,
        'missing'   => 8,
        'confused'  => 6
    };
    
    // Priority thresholds
    private static final Integer HIGH_THRESHOLD = 30;
    private static final Integer MEDIUM_THRESHOLD = 10;
    private static final Integer MAX_SCORE = 100;
    
    // ─── Inner Class: Prediction Result ────────────────────────────────
    /**
     * Holds the result of a priority prediction, including the priority
     * level and the confidence score.
     */
    public class PredictionResult {
        public String priority { get; set; }
        public Integer score { get; set; }
        
        public PredictionResult(String priority, Integer score) {
            this.priority = priority;
            this.score = score;
        }
    }
    
    // ─── Main Classification Method ────────────────────────────────────
    /**
     * Classifies a single case's priority based on its Subject and Description.
     * 
     * @param subject     The case subject line
     * @param description The case description text
     * @return PredictionResult containing the predicted priority and confidence score
     */
    public static PredictionResult classifyPriority(String subject, String description) {
        // Combine subject and description, convert to lowercase for matching
        String combinedText = '';
        if (subject != null) {
            combinedText += subject.toLowerCase();
        }
        if (description != null) {
            combinedText += ' ' + description.toLowerCase();
        }
        combinedText = combinedText.trim();
        
        // If no text to analyze, return Low priority with 0 confidence
        if (String.isBlank(combinedText)) {
            return new PredictionResult('Low', 0);
        }
        
        // Calculate score by scanning for keywords
        Integer totalScore = 0;
        
        // Check HIGH priority keywords
        for (String keyword : HIGH_KEYWORDS.keySet()) {
            if (combinedText.contains(keyword)) {
                totalScore += HIGH_KEYWORDS.get(keyword);
            }
        }
        
        // Check MEDIUM priority keywords
        for (String keyword : MEDIUM_KEYWORDS.keySet()) {
            if (combinedText.contains(keyword)) {
                totalScore += MEDIUM_KEYWORDS.get(keyword);
            }
        }
        
        // Cap the score at MAX_SCORE
        Integer finalScore = Math.min(totalScore, MAX_SCORE);
        
        // Determine priority based on thresholds
        String priority;
        if (totalScore >= HIGH_THRESHOLD) {
            priority = 'High';
        } else if (totalScore >= MEDIUM_THRESHOLD) {
            priority = 'Medium';
        } else {
            priority = 'Low';
        }
        
        return new PredictionResult(priority, finalScore);
    }
    
    // ─── Bulk Classification Method ────────────────────────────────────
    /**
     * Classifies priority for a list of Service Cases (bulk-safe).
     * Sets the Priority__c and AI_Prediction_Score__c fields on each case.
     * 
     * @param cases List of Service_Case__c records to classify
     */
    public static void classifyCases(List<Service_Case__c> cases) {
        for (Service_Case__c sc : cases) {
            PredictionResult result = classifyPriority(sc.Subject__c, sc.Description__c);
            sc.Priority__c = result.priority;
            sc.AI_Prediction_Score__c = result.score;
        }
    }
}
