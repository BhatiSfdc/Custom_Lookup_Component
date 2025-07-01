public class AppointmentControllers {
    public Event appointment { get; set; }

    public AppointmentControllers() {
        appointment = new Event();
    }

    public PageReference save() {
        try {
            insert appointment;
            sendEmailNotification(appointment);
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.CONFIRM, 'Appointment scheduled successfully.'));
        } catch (DmlException e) {
            ApexPages.addMessages(e);
            return null;
        }
        return null;
    }

    private void sendEmailNotification(Event appt) {
        String email = '';
        String name = '';
        
        if (appt.WhoId != null && String.valueOf(appt.WhoId).startsWith('003')) {
            Contact contact = [SELECT Id, Name, Email FROM Contact WHERE Id = :appt.WhoId LIMIT 1];
            email = contact.Email;
            name = contact.Name;
        } else if (appt.WhoId != null && String.valueOf(appt.WhoId).startsWith('00Q')) {
            Lead lead = [SELECT Id, Name, Email FROM Lead WHERE Id = :appt.WhoId LIMIT 1];
            email = lead.Email;
            name = lead.Name;
        }
        
        if (email != null && email != '') {
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            mail.setTargetObjectId(appt.WhoId);
            mail.setSenderDisplayName('System Administrator');
            mail.setSubject('Appointment Scheduled');
            String body = 'Dear ' + name + ',<br/><br/>';
            body += 'This is a confirmation for your appointment scheduled on ' + appt.StartDateTime + '.<br/><br/>';
            body += 'Thank you,<br/>Your Healthcare Team';
            mail.setHtmlBody(body);
            mail.setSaveAsActivity(false);
            mail.setToAddresses(new String[]{email});
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
        }
    }
}