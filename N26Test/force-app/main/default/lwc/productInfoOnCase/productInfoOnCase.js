import { LightningElement, api, wire } from 'lwc';
import getProductInfoByCaseId from '@salesforce/apex/ProductInfoController.getProductInfoByCaseId';

export default class ProductInfoOnCase extends LightningElement {
    @api recordId;
    productInfo;
    error;
    isLoading = true;

    // Wire Apex method to fetch product info
    @wire(getProductInfoByCaseId, { caseId: '$recordId' })
    productInfoHandler({ data, error }) {
        this.isLoading = false;
        if (data) {
            this.productInfo = data;
            this.error = undefined;
        } else if (error) {
            this.error = error.body ? error.body.message : error;
            this.productInfo = undefined;
        }
    }

    // Computed helpers for conditional rendering
    get hasData() {
        return this.productInfo && !this.productInfo.message;
    }

    get hasMessage() {
        return this.productInfo && this.productInfo.message;
    }
}
