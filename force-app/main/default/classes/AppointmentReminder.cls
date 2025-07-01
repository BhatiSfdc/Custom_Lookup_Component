global class AppointmentReminder implements Schedulable {
    global void execute(SchedulableContext sc) {
        List<Event> upcomingAppointments = [SELECT Id, Subject, StartDateTime, WhoId FROM Event WHERE StartDateTime >= :Date.today().addDays(1)];
        System.debug('Upcoming Appointments: ' + upcomingAppointments);
        
        
        Set<Id> contactIds = new Set<Id>();
        Set<Id> leadIds = new Set<Id>();
        
        for (Event appt : upcomingAppointments) {
            if (appt.WhoId != null && String.valueOf(appt.WhoId).startsWith('003')) {
                contactIds.add(appt.WhoId);
            } else if (appt.WhoId != null && String.valueOf(appt.WhoId).startsWith('00Q')) {
                leadIds.add(appt.WhoId);
            }
        }
        
        System.debug('Contact IDs: ' + contactIds);
        System.debug('Lead IDs: ' + leadIds);
        
        Map<Id, Contact> contacts = new Map<Id, Contact>([SELECT Id, Name, Email FROM Contact WHERE Id IN :contactIds]);
        Map<Id, Lead> leads = new Map<Id, Lead>([SELECT Id, Name, Email FROM Lead WHERE Id IN :leadIds]);
        
        System.debug('Contacts: ' + contacts);
        System.debug('Leads: ' + leads);
        
        for (Event appt : upcomingAppointments) {
            String email = '';
            String name = '';
            
            if (contacts.containsKey(appt.WhoId)) {
                email = contacts.get(appt.WhoId).Email;
                name = contacts.get(appt.WhoId).Name;
            } else if (leads.containsKey(appt.WhoId)) {
                email = leads.get(appt.WhoId).Email;
                name = leads.get(appt.WhoId).Name;
            }
            
            System.debug('Email: ' + email);
            System.debug('Name: ' + name);
            
            if (email != null && email != '') {
                Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                mail.setTargetObjectId(appt.WhoId);
                mail.setSenderDisplayName('System Administrator');
                mail.setSubject('Appointment Reminder');
                String body = 'Dear ' + name + ',<br/><br/>';
                body += 'This is a reminder for your upcoming appointment scheduled on ' + appt.StartDateTime + '.<br/><br/>';
                body += 'Thank you,<br/>Your Healthcare Team';
                mail.setHtmlBody(body);
                mail.setSaveAsActivity(false);
                mail.setToAddresses(new String[]{email});
                Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
                
                System.debug('Email sent to: ' + email);
            }
        }
    }
}