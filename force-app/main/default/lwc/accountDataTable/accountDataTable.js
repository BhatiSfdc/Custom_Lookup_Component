import { LightningElement, wire, track } from 'lwc';
import getAccounts from '@salesforce/apex/AccountControllerCsv.getAccounts';

export default class AccountDataTable extends LightningElement {
    @track accounts; 
    @track filteredAccounts;
    @track billingCity; 
    @track billingState; 
    @track billingCountry; 
    @track shippingCity; 
    @track shippingState; 
    @track shippingCountry; 
    @track type; 
    @track industry; 
    @track recordType;

    @track billingCityOptions = [ 
        { label: 'All', value: '' }, 
        { label: 'City 1', value: 'City 1' }, 
        { label: 'City 2', value: 'City 2' }, // Add more options as needed 
        ]; 
        @track billingStateOptions = [ 
            { label: 'All', value: '' }, 
            { label: 'State 1', value: 'State 1' }, 
            { label: 'State 2', value: 'State 2' }, // Add more options as needed 
            ]; 
            @track billingCountryOptions = [ 
                { label: 'All', value: '' }, 
                { label: 'Country 1', value: 'Country 1' }, 
                { label: 'Country 2', value: 'Country 2' }, // Add more options as needed 
                ]; 
                @track shippingCityOptions = [ 
                    { label: 'All', value: '' }, 
                    { label: 'City 1', value: 'City 1' }, 
                    { label: 'City 2', value: 'City 2' }, // Add more options as needed 
                    ]; 
                    @track shippingStateOptions = [ 
                        { label: 'All', value: '' }, 
                        { label: 'State 1', value: 'State 1' }, 
                        { label: 'State 2', value: 'State 2' }, // Add more options as needed 
                        ]; 
                        @track shippingCountryOptions = [ 
                            { label: 'All', value: '' }, 
                            { label: 'Country 1', value: 'Country 1' }, 
                            { label: 'Country 2', value: 'Country 2' }, // Add more options as needed
                             ];

    @track typeOptions = [
        { label: 'All', value: '' },
        { label: 'Prospect', value: 'Prospect' },
        { label: 'Customer - Direct', value: 'Customer - Direct' },
        { label: 'Installation Partner', value: 'Installation Partner' },
        { label: 'Technology Partner', value: 'Technology Partner' },
        // Add more options as needed
    ];

    @track industryOptions = [
        { label: 'All', value: '' },
        { label: 'Agriculture', value: 'Agriculture' },
        { label: 'Apparel', value: 'Apparel' },
        { label: 'Biotechnology', value: 'Biotechnology' },
        { label: 'Education', value: 'Education' },
        // Add more options as needed
    ];

    @track recordTypeOptions = [
        { label: 'All', value: '' },
        { label: 'Business', value: 'Business' },
        { label: 'Record Type 1', value: 'Record Type 1' },
        { label: 'Record Type 2', value: 'Record Type 2' },
        // Add more options as needed
    ];

    @track columns = [
        { label: 'Account ID', fieldName: 'Id', type: 'id' },
        { label: 'Account Name', fieldName: 'Name', type: 'text' },
        { label: 'Phone', fieldName: 'Phone', type: 'phone' },
        { label: 'Website', fieldName: 'Website', type: 'url' },
        { label: 'Industry', fieldName: 'Industry', type: 'text' },
        // Add more fields as needed
    ];

    @wire(getAccounts)
    wiredAccounts({ error, data }) {
        if (data) {
            this.accounts = data;
            this.filteredAccounts = data;
        } else if (error) {
            console.error(error);
        }
    }

    handleFilterChange(event) {
        const { name, value } = event.target;
        this[name] = value;
        this.filterAccounts();
    }

    filterAccounts() {
        this.filteredAccounts = this.accounts.filter(account => {
            return (
                (this.billingCity ? account.BillingCity === this.billingCity : true) && (this.billingState ? account.BillingState === this.billingState : true) && (this.billingCountry ? account.BillingCountry === this.billingCountry : true) && (this.shippingCity ? account.ShippingCity === this.shippingCity : true) && (this.shippingState ? account.ShippingState === this.shippingState : true) && (this.shippingCountry ? account.ShippingCountry === this.shippingCountry : true) && (this.type ? account.Type === this.type : true) && (this.industry ? account.Industry === this.industry : true) && (this.recordType ? account.RecordType === this.recordType : true)
            );
        });
    }

    exportToExcel() {
        let csvContent = "data:text/csv;charset=utf-8,";
        this.columns.forEach(col => {
            csvContent += col.label + ",";
        });
        csvContent += "\n";

        this.filteredAccounts.forEach(account => {
            this.columns.forEach(col => {
                csvContent += account[col.fieldName] + ",";
            });
            csvContent += "\n";
        });

        const encodedUri = encodeURI(csvContent);
        const link = document.createElement("a");
        link.setAttribute("href", encodedUri);
        link.setAttribute("download", "accounts.csv");
        document.body.appendChild(link);
        link.click();
    }
}