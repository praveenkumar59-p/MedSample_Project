import { LightningElement, wire } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import getMyLots from '@salesforce/apex/MyInventoryController.getMyLots';

export default class MyInventory extends LightningElement {
    lots = [];
    errorMessage;
    isLoading = true;
    wiredResult;

    //Apex se lots lao
    @wire(getMyLots)
    wiredLots(result) {
        this.wiredResult = result;
        const { data, error } = result;
        if (data) {
            this.lots = data.map(lot => ({
                ...lot,
                isExpired: lot.expiryDate && new Date(lot.expiryDate) < new Date(new Date().toDateString()),
                rowClass: ''
            }));
            this.errorMessage = undefined;
            this.isLoading = false;
        } else if (error) {
            this.errorMessage = error.body ? error.body.message : 'Kuch galat ho gaya';
            this.lots = [];
            this.isLoading = false;
        }
    }

    //Refresh button
    async handleRefresh() {
        this.isLoading = true;

        try {
            await refreshApex(this.wiredResult);
        } catch (error) {
            this.errorMessage = error.body
                ? error.body.message
                : 'Refresh failed';
        } finally {
            this.isLoading = false;
        }
    }

    get hasLots() {
        return this.lots.length > 0;
    }

    get isEmpty() {
        return !this.isLoading && !this.errorMessage && this.lots.length === 0;
    }
}