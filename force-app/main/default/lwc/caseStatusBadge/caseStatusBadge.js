/**
 * caseStatusBadge.js - Reusable status badge component
 * 
 * Usage: <c-case-status-badge status="New"></c-case-status-badge>
 * 
 * Displays a color-coded badge based on the case status:
 * - New        → Blue
 * - In Progress → Orange
 * - Escalated  → Red
 * - Resolved   → Green
 * - Closed     → Grey
 */
import { LightningElement, api } from 'lwc';

export default class CaseStatusBadge extends LightningElement {
    @api status = '';
    
    get badgeClass() {
        const base = 'status-badge';
        switch (this.status) {
            case 'New':         return `${base} badge-new`;
            case 'In Progress': return `${base} badge-in-progress`;
            case 'Escalated':   return `${base} badge-escalated`;
            case 'Resolved':    return `${base} badge-resolved`;
            case 'Closed':      return `${base} badge-closed`;
            default:            return `${base} badge-default`;
        }
    }
}
