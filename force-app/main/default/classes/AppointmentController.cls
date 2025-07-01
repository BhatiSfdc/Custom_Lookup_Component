public with sharing class AppointmentController {
    @AuraEnabled(cacheable=true)
    public static List<Event> getAppointments() {
        return [SELECT Id, Subject, StartDateTime, EndDateTime, Location, WhoId, Who.Name FROM Event];
    }
}