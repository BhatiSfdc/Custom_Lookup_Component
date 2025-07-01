import { LightningElement, wire, track } from 'lwc';
import getAppointments from '@salesforce/apex/AppointmentController.getAppointments';

export default class AppointmentList extends LightningElement {
    @track appointments = [];
    @track filteredAppointments = [];
    @track sortedBy;
    @track sortedDirection = 'asc';
    @track error;
    locationFilter = '';

    columns = [
        { label: 'Subject', fieldName: 'Subject', sortable: true },
        { label: 'Start Date', fieldName: 'StartDateTime', type: 'date', sortable: true },
        { label: 'End Date', fieldName: 'EndDateTime', type: 'date', sortable: true },
        { label: 'Location', fieldName: 'Location', sortable: true },
        { label: 'Patient', fieldName: 'PatientName', sortable: true }
    ];

    @wire(getAppointments)
    wiredAppointments({ error, data }) {
        if (data) {
            this.appointments = data.map(appt => {
                return { ...appt, PatientName: appt.Who ? appt.Who.Name : '' };
            });
            this.filteredAppointments = this.appointments;
            console.log('Appointments loaded:', JSON.stringify(this.appointments));
        } else if (error) {
            this.error = error;
            console.error('Error loading appointments:', this.error);
        }
    }

    handleSort(event) {
        this.sortedBy = event.detail.fieldName;
        this.sortedDirection = event.detail.sortDirection;
        console.log('Sorting by:', this.sortedBy, 'Direction:', this.sortedDirection);
        this.filteredAppointments = [...this.filteredAppointments].sort((a, b) => {
            let fieldA = a[this.sortedBy];
            let fieldB = b[this.sortedBy];
            return this.sortedDirection === 'asc' ? (fieldA > fieldB ? 1 : -1) : (fieldA < fieldB ? 1 : -1);
        });
    }

    handleLocationChange(event) {
        this.locationFilter = event.target.value.toLowerCase();
    }

    handleFilter() {
        console.log('Filtering by location:', this.locationFilter);
        this.filteredAppointments = this.appointments.filter(appt => appt.Location && appt.Location.toLowerCase().includes(this.locationFilter));
    }
}