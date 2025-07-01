trigger eventTrigger on Event (After insert) {
    Set<Id> evtIds = new Set<Id>();
    if(trigger.isAfter && trigger.isInsert){
        if(trigger.new.isEmpty()){
            for(Event evt : trigger.new){
                if(evt.WhoId != null){
                    evtIds.add(evt.WhoId);
                }
            }
        }
    }
    List<Contact> relatedCons = [Select Id, Email, Name From Contact Where ID IN: evtIds];
    List<Messaging.SingleEmailMessage> emailMessage = new List<Messaging.SingleEmailMessage>();
    for(Contact con: relatedCons){
        Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
        email.setTargetObjectId(con.Id);
        email.setSenderDisplayName('System Administrator');
        email.setSubject('Appointment Reminder');
        String body = 'Dear ' + con.Name + ',<br/><br/>';
        
        body += 'Thank you for yur Appoitnment';
        email.setHtmlBody(body);
        email.setSaveAsActivity(false);
        email.setToAddresses(new String[]{con.Email});
        emailMessage.add(email);
       // Messaging.sendEmail(new Messaging.SingleEmailMessage[] { email });
    }
    if(!emailMessage.isEmpty()){
        Messaging.sendEmail(emailMessage);
    }
}