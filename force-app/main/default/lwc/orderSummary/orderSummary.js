import { LightningElement, api, wire } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';
import { refreshApex } from '@salesforce/apex';
import getSummary from '@salesforce/apex/OrderSummaryController.getSummary';

// Re-query the summary whenever these fields change on the record page.
const WATCHED_FIELDS = ['Order__c.Status__c', 'Order__c.Discount_Percent__c', 'Order__c.Total_Amount__c'];

// Fixed en-US grouping so amounts always read like 134,000.00.
const AMOUNT = new Intl.NumberFormat('en-US', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
const formatAmount = (value) => AMOUNT.format(Number(value || 0));

export default class OrderSummary extends LightningElement {
    @api recordId;

    summary;
    errorMessage;
    wiredResult;

    columns = [
        { label: 'Product', fieldName: 'productName', type: 'text' },
        { label: 'Quantity', fieldName: 'quantity', type: 'number', cellAttributes: { alignment: 'right' } },
        { label: 'Unit Price', fieldName: 'unitPriceText', type: 'text', cellAttributes: { alignment: 'right' } },
        { label: 'Line Total', fieldName: 'lineTotalText', type: 'text', cellAttributes: { alignment: 'right' } }
    ];

    @wire(getSummary, { orderId: '$recordId' })
    wiredSummary(result) {
        this.wiredResult = result;
        if (result.data) {
            this.summary = result.data;
            this.errorMessage = undefined;
        } else if (result.error) {
            this.summary = undefined;
            this.errorMessage = result.error?.body?.message || 'Unable to load the order summary.';
        }
    }

    @wire(getRecord, { recordId: '$recordId', fields: WATCHED_FIELDS })
    wiredRecord({ data }) {
        if (data && this.wiredResult) {
            refreshApex(this.wiredResult);
        }
    }

    get rows() {
        return (this.summary?.items || []).map((item) => ({
            ...item,
            unitPriceText: formatAmount(item.unitPrice),
            lineTotalText: formatAmount(item.lineTotal)
        }));
    }

    get grossText() {
        return formatAmount(this.summary.gross);
    }

    get netText() {
        return formatAmount(this.summary.net);
    }

    get discountText() {
        return `${Number(this.summary.discount || 0)}%`;
    }

    get summaryLine() {
        const s = this.summary;
        return `${s.orderName} | ${s.priority} | Items: ${s.itemCount} | Gross ${this.grossText} | ` +
            `Discount ${this.discountText} | Net ${this.netText}`;
    }

    get priorityClass() {
        return this.summary?.priority === 'High Value' ? 'slds-theme_warning slds-m-left_x-small' : 'slds-m-left_x-small';
    }
}
