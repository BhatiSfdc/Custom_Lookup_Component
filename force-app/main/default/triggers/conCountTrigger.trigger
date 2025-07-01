trigger conCountTrigger on Contact (After Insert, After Update, After Delete) {
    Set<Id> accIds = new Set<Id>();
    if(trigger.isAfter && trigger.isInsert){
        if(!trigger.new.isEmpty()){
            for(Contact con: trigger.new){
                if(con.AccountId!=null){
                    accIds.add(con.AccountId);
                }
            }
        }
    }
    if(trigger.isAfter && trigger.isUpdate){
        if(!trigger.new.isEmpty()){
            for(Contact con: trigger.new){
                if(trigger.oldMap.get(con.Id).AccountId!=null){
                    if(trigger.oldMap.get(con.Id).AccountId!=con.AccountId){
                        accIds.add(trigger.oldMap.get(con.Id).AccountId);
                    }
                    if(con.AccountId!=null){
                        accIds.add(con.AccountId);
                    }
                }
            }
        }
    }
    if(trigger.isAfter && trigger.isDelete){
        if(!trigger.old.isEmpty()){
            for(Contact con: trigger.old){
                accIds.add(con.AccountId);
            }
        }
    }
    List<Account> accList = [Select Id,Count_Contacts__c, (Select Id,AccountId From Contacts) From Account Where ID IN: accIds];
    List<Account> accListToUpdate = new List<Account>();
    if(!accList.isEmpty()){
        for(Account acc: accList){
            acc.Count_Contacts__c = acc.Contacts.size();
            accListToUpdate.add(acc);
        }
    }
    if(!accListToUpdate.isEmpty()){
        Update accListToUpdate;
    }
}