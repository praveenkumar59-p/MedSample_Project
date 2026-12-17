import { LightningElement, api, wire } from 'lwc';
import { getRecord, getFieldValue } from 'lightning/uiRecordApi';
import { refreshApex } from '@salesforce/apex';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import LICENSE_EXPIRY from '@salesforce/schema/Contact.License_Expiry__c';
import LICENSE_NUMBER from '@salesforce/schema/Contact.License_Number__c';
import getAllowances from '@salesforce/apex/SampleRequestController.getAllowances';
import getAvailableLots from '@salesforce/apex/SampleRequestBuilderController.getAvailableLots';
import submitRequest from '@salesforce/apex/SampleRequestBuilderController.submitRequestJson';
export default class SampleRequestBuilder extends LightningElement {
    @api recordId;

    allowances = [];
    lots = [];
    inputs = {};
    errorMessage;
    isSaving = false;
    licenceLoaded = false;
    licenceExpiry;
    licenceNumber;
    allowanceLoaded = false;
    wiredAllowances;

    // Doctor ka licence expiry
    @wire(getRecord, { recordId: '$recordId', fields: [LICENSE_EXPIRY, LICENSE_NUMBER] })
    wiredContact({ data, error }) {
        if (data) {
            this.licenceExpiry = getFieldValue(data, LICENSE_EXPIRY);
            this.licenceNumber = getFieldValue(data, LICENSE_NUMBER);
            this.licenceLoaded = true;
        } else if (error) {
            this.errorMessage = this.reduceError(error);
            this.licenceLoaded = true;
        }
    }

    // Products aur allowance
    @wire(getAllowances, { hcpId: '$recordId' })
    wiredAllowance(result) {
        this.wiredAllowances = result;
        const { data, error } = result;
        if (data) {
            this.allowances = data;
            this.allowanceLoaded = true;
        } else if (error) {
            this.errorMessage = this.reduceError(error);
            this.allowanceLoaded = true;
        }
    }

    // Rep ke lots
    @wire(getAvailableLots)
    wiredLots({ data, error }) {
        if (data) {
            this.lots = data;
        } else if (error) {
            this.errorMessage = this.reduceError(error);
        }
    }

    get isLoading() {
        return !(this.licenceLoaded && this.allowanceLoaded) || this.isSaving;
    }

    get licenceInvalid() {
        if (!this.licenceLoaded) return false;

        return !this.licenceNumber ||
            !this.licenceNumber.trim() ||
            !this.licenceExpiry ||
            this.licenceExpiry < this.todayString();
    }

    get showForm() {
        return this.licenceLoaded && !this.licenceInvalid;
    }

    // Har product ki row
    get rows() {
        return this.allowances.map(a => {
            const input = this.inputs[a.productId] || {};
            const lotOptions = this.lots
                .filter(l => l.productId === a.productId)
                .map(l => ({ label: l.label, value: l.value }));
            return {
                ...a,
                quantity: input.quantity,
                lotId: input.lotId,
                lotOptions,
                disabled: a.remaining <= 0,
                lotDisabled: a.remaining <= 0 || lotOptions.length === 0
            };
        });
    }

    handleQuantity(event) {
        const id = event.target.dataset.product;
        this.inputs = { ...this.inputs, [id]: { ...this.inputs[id], quantity: event.target.value } };
    }

    handleLot(event) {
        const id = event.target.dataset.product;
        this.inputs = { ...this.inputs, [id]: { ...this.inputs[id], lotId: event.detail.value } };
    }

    async handleSubmit() {
        this.errorMessage = undefined;

        // Quantity limit ke andar hai ya nahi
        const quantityBoxes = [...this.template.querySelectorAll('lightning-input')];
        const allValid = quantityBoxes.reduce((ok, el) => {
            el.reportValidity();
            return ok && el.checkValidity();
        }, true);
        if (!allValid) return;

        // Submit ke waqt screen se seedha values padho (product ke hisaab se)
        const byProduct = {};
        quantityBoxes.forEach(el => {
            const id = el.dataset.product;
            byProduct[id] = { ...byProduct[id], productId: id, quantity: el.value ? Number(el.value) : null };
        });
        this.template.querySelectorAll('lightning-combobox').forEach(el => {
            const id = el.dataset.product;
            byProduct[id] = { ...byProduct[id], productId: id, lotId: el.value };
        });

        // Sirf wo products jinki quantity daali gayi hai
        console.log('DEBUG REQUEST DATA:', JSON.stringify(byProduct));
        const lines = Object.values(byProduct).filter(line => line.quantity > 0);

        this.isSaving = true;
        try {
            const result = await submitRequest({ hcpId: this.recordId, linesJson: JSON.stringify(lines) })
            if (result.success) {
                this.dispatchEvent(new ShowToastEvent({ title: 'Success', message: result.message, variant: 'success' }));
                this.inputs = {};
                await refreshApex(this.wiredAllowances);
            } else {
                this.errorMessage = result.message;
                this.dispatchEvent(new ShowToastEvent({ title: 'Error', message: result.message, variant: 'error' }));
            }
        } catch (error) {
            this.errorMessage = this.reduceError(error);
        } finally {
            this.isSaving = false;
        }
    }

    todayString() {
        const d = new Date();
        const month = String(d.getMonth() + 1).padStart(2, '0');
        const day = String(d.getDate()).padStart(2, '0');
        return d.getFullYear() + '-' + month + '-' + day;
    }

    reduceError(error) {
        return error && error.body && error.body.message ? error.body.message : 'Kuch galat ho gaya';
    }
}