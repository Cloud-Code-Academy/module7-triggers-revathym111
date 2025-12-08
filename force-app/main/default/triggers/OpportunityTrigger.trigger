trigger OpportunityTrigger on Opportunity (before update, before delete) {
    if(Trigger.isDelete){
        //Collect AccountIds of Opportunities and store in a set
        Set<Id> accountIds = new Set<Id> ();
        //Loop through Opportunities and get the AccountIds, if not null
        for(Opportunity oldOpp: Trigger.old){
            if(oldOpp.AccountId != null){
                accountIds.add(oldOpp.AccountId);
            }
        }
        //To access Account fields ie Industry in this case, query the account with accountIds and store in a Map
        Map<Id, Account> accountMap = new Map<Id, Account> ([SELECT Id, Name, Industry FROM Account WHERE Id In :accountIds]);
        for(Opportunity oldOpp: Trigger.old){
            Account acc = accountMap.get(oldOpp.AccountId);
            if((oldOpp.StageName == 'Closed Won') && (acc.Industry == 'Banking')){
                oldOpp.addError('Cannot delete closed opportunity for a banking account that is won');
            }
        }
    }
    if(Trigger.isUpdate){
        //Collect AccountIds of Opportunities and store in a set
        Set<Id> accountIdsSet = new Set<Id> ();
        //Loop through Opportunities and get the AccountIds, if not null
        for(Opportunity opp: Trigger.new){
            if(opp.AccountId != null){
                accountIdsSet.add(opp.AccountId);
            }
        }
        Map<Id, Contact> accountIdContactsCEOMap = new Map<Id, Contact> ();
        //To get Contacts with the Accountid, query the Contact with AccountId in the set and Title with 'CEO'.
        for(Contact con: [SELECT Id, Name, AccountId, Title FROM Contact WHERE AccountId IN :accountIdsSet AND Title = 'CEO']){
            if(!accountIdContactsCEOMap.containsKey(con.AccountId)){
                accountIdContactsCEOMap.put(con.AccountId, con);
            }
        }
        for(Opportunity opp : Trigger.new){
            if(accountIdContactsCEOMap.containskey(opp.AccountId)){
                opp.Primary_Contact__c = accountIdContactsCEOMap.get(opp.AccountId).Id;
            }
        }
        //Opportunity Amount Validation
        //Trigger.oldMap retrieves the old version of the Opp record
        for(Opportunity opp: Trigger.new){
            Opportunity oldOpp = Trigger.oldMap.get(opp.Id);
            if(opp.Amount != oldOpp.Amount && opp.Amount <= 5000){
                opp.addError('Opportunity amount must be greater than 5000');
            }
        }
    }
}