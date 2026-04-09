/**
 * caseDashboard.js - Controller for the Smart CRM Dashboard LWC
 * 
 * Uses @wire service to reactively fetch:
 * 1. Case summary metrics (counts by status and priority)
 * 2. Recent cases list for the data table
 * 
 * Features:
 * - Reactive data binding with @wire
 * - Manual refresh capability using refreshApex
 * - Computed properties for priority bar widths
 * - Column definitions for lightning-datatable
 */
import { LightningElement, wire } from 'lwc';
import getCaseSummary from '@salesforce/apex/CaseDashboardController.getCaseSummary';
import getRecentCases from '@salesforce/apex/CaseDashboardController.getRecentCases';
import { refreshApex } from '@salesforce/apex';

// ─── Column Definitions for the Data Table ──────────────────────────
const COLUMNS = [
    { 
        label: 'Case #', 
        fieldName: 'Name', 
        type: 'text',
        sortable: true,
        cellAttributes: { class: 'slds-text-title_bold' }
    },
    { 
        label: 'Subject', 
        fieldName: 'Subject__c', 
        type: 'text',
        sortable: true
    },
    { 
        label: 'Priority', 
        fieldName: 'Priority__c', 
        type: 'text',
        sortable: true,
        cellAttributes: {
            class: { fieldName: 'priorityCssClass' }
        }
    },
    { 
        label: 'Status', 
        fieldName: 'Status__c', 
        type: 'text',
        sortable: true
    },
    { 
        label: 'AI Score', 
        fieldName: 'AI_Prediction_Score__c', 
        type: 'number',
        sortable: true
    },
    { 
        label: 'Customer', 
        fieldName: 'customerName', 
        type: 'text'
    },
    { 
        label: 'Agent', 
        fieldName: 'agentName', 
        type: 'text'
    },
    { 
        label: 'Created', 
        fieldName: 'CreatedDate', 
        type: 'date',
        sortable: true,
        typeAttributes: {
            year: 'numeric',
            month: 'short',
            day: '2-digit',
            hour: '2-digit',
            minute: '2-digit'
        }
    }
];

export default class CaseDashboard extends LightningElement {
    // ─── Properties ─────────────────────────────────────────────────
    summary;
    cases;
    error;
    isLoading = true;
    columns = COLUMNS;
    
    // Store wired results for refreshApex
    _wiredSummary;
    _wiredCases;

    // ─── Wire: Case Summary ─────────────────────────────────────────
    @wire(getCaseSummary)
    wiredSummary(result) {
        this._wiredSummary = result;
        const { data, error } = result;
        
        if (data) {
            this.summary = data;
            this.error = undefined;
            this.isLoading = false;
        } else if (error) {
            this.error = error;
            this.summary = undefined;
            this.isLoading = false;
        }
    }

    // ─── Wire: Recent Cases ─────────────────────────────────────────
    @wire(getRecentCases)
    wiredCases(result) {
        this._wiredCases = result;
        const { data, error } = result;
        
        if (data) {
            // Flatten relationship fields for the data table
            this.cases = data.map(record => ({
                ...record,
                customerName: record.Customer__r ? record.Customer__r.Name : '—',
                agentName: record.Assigned_Agent__r ? record.Assigned_Agent__r.Name : 'Unassigned',
                priorityCssClass: this.getPriorityCss(record.Priority__c)
            }));
            this.error = undefined;
        } else if (error) {
            this.error = error;
            this.cases = undefined;
        }
    }

    // ─── Computed Properties for Priority Bars ──────────────────────
    // Calculate the width percentage for each priority bar
    get highBarStyle() {
        if (!this.summary || this.summary.total === 0) return 'width: 0%';
        const pct = Math.round((this.summary.high / this.summary.total) * 100);
        return `width: ${pct}%`;
    }

    get mediumBarStyle() {
        if (!this.summary || this.summary.total === 0) return 'width: 0%';
        const pct = Math.round((this.summary.medium / this.summary.total) * 100);
        return `width: ${pct}%`;
    }

    get lowBarStyle() {
        if (!this.summary || this.summary.total === 0) return 'width: 0%';
        const pct = Math.round((this.summary.low / this.summary.total) * 100);
        return `width: ${pct}%`;
    }

    // ─── Helper: Get CSS class for priority ─────────────────────────
    getPriorityCss(priority) {
        switch (priority) {
            case 'High': return 'slds-text-color_error';
            case 'Medium': return 'slds-text-color_warning';
            case 'Low': return 'slds-text-color_success';
            default: return '';
        }
    }

    // ─── Refresh Handler ────────────────────────────────────────────
    async handleRefresh() {
        this.isLoading = true;
        await Promise.all([
            refreshApex(this._wiredSummary),
            refreshApex(this._wiredCases)
        ]);
        this.isLoading = false;
    }
}
