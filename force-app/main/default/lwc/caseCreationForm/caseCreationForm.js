/**
 * caseCreationForm.js - Controller for the Case Creation Form LWC
 * 
 * Handles:
 * - Loading active customers for the dropdown
 * - Form validation
 * - Submitting the case to the server
 * - Displaying the AI prediction result after creation
 * - Showing success/error toast messages
 */
import { LightningElement, wire } from 'lwc';
import createCase from '@salesforce/apex/CaseCreationController.createCase';
import getActiveCustomers from '@salesforce/apex/CaseCreationController.getActiveCustomers';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class CaseCreationForm extends LightningElement {
    // ─── Form Fields ────────────────────────────────────────────────
    subject = '';
    description = '';
    selectedCustomerId = '';
    
    // ─── State ──────────────────────────────────────────────────────
    isSubmitting = false;
    createdCase = null;
    customerOptions = [];
    
    // ─── Computed Properties ────────────────────────────────────────
    get showForm() {
        return !this.createdCase;
    }
    
    get submitLabel() {
        return this.isSubmitting ? 'Creating...' : 'Create Case';
    }
    
    get assignedAgentName() {
        if (this.createdCase && this.createdCase.Assigned_Agent__r) {
            return this.createdCase.Assigned_Agent__r.Name;
        }
        return 'Unassigned (No agents available)';
    }
    
    get priorityBadgeClass() {
        if (!this.createdCase) return 'priority-badge-low';
        switch (this.createdCase.Priority__c) {
            case 'High': return 'priority-badge priority-badge-high';
            case 'Medium': return 'priority-badge priority-badge-medium';
            case 'Low': return 'priority-badge priority-badge-low';
            default: return 'priority-badge priority-badge-low';
        }
    }
    
    // ─── Wire: Load Active Customers ────────────────────────────────
    @wire(getActiveCustomers)
    wiredCustomers({ error, data }) {
        if (data) {
            this.customerOptions = data.map(customer => ({
                label: `${customer.Name} — ${customer.Company__c || 'No Company'} (${customer.Email__c})`,
                value: customer.Id
            }));
        } else if (error) {
            console.error('Error loading customers:', error);
        }
    }
    
    // ─── Event Handlers ─────────────────────────────────────────────
    handleCustomerChange(event) {
        this.selectedCustomerId = event.detail.value;
    }
    
    handleSubjectChange(event) {
        this.subject = event.target.value;
    }
    
    handleDescriptionChange(event) {
        this.description = event.target.value;
    }
    
    // ─── Form Submission ────────────────────────────────────────────
    async handleSubmit() {
        // Validate
        if (!this.selectedCustomerId) {
            this.showToast('Error', 'Please select a customer.', 'error');
            return;
        }
        if (!this.subject || this.subject.trim() === '') {
            this.showToast('Error', 'Please enter a subject.', 'error');
            return;
        }
        if (!this.description || this.description.trim() === '') {
            this.showToast('Error', 'Please enter a description.', 'error');
            return;
        }
        
        this.isSubmitting = true;
        
        try {
            const result = await createCase({
                subject: this.subject.trim(),
                description: this.description.trim(),
                customerId: this.selectedCustomerId
            });
            
            this.createdCase = result;
            
            this.showToast(
                'Case Created! 🎉',
                `${result.Name} — AI set priority to ${result.Priority__c} (Score: ${result.AI_Prediction_Score__c}/100)`,
                'success'
            );
            
        } catch (error) {
            const errorMessage = error.body ? error.body.message : error.message || 'Unknown error';
            this.showToast('Error Creating Case', errorMessage, 'error');
            console.error('Error creating case:', error);
        } finally {
            this.isSubmitting = false;
        }
    }
    
    // ─── Reset Form ─────────────────────────────────────────────────
    handleReset() {
        this.subject = '';
        this.description = '';
        this.selectedCustomerId = '';
        this.createdCase = null;
    }
    
    // ─── Toast Helper ───────────────────────────────────────────────
    showToast(title, message, variant) {
        this.dispatchEvent(
            new ShowToastEvent({
                title: title,
                message: message,
                variant: variant,
                mode: 'dismissible'
            })
        );
    }
}
