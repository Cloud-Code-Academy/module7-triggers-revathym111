trigger AccountTrigger on Account (before insert, after insert) {
    if(Trigger.isBefore){
        for(Account acc: Trigger.new){
            if(acc.Type == null){
                acc.Type = 'Prospect';
            }
            if(acc.ShippingStreet != null){
                acc.BillingStreet = acc.ShippingStreet;
                acc.BillingCity = acc.ShippingCity;
                acc.BillingState = acc.ShippingState;
                acc.BillingPostalCode = acc.ShippingPostalCode;
                acc.BillingCountry = acc.ShippingCountry;
            }
            if((acc.Phone != null) && (acc.Website != null) && (acc.Fax != null)){
                acc.Rating = 'Hot';
            }
        }
    }
    List<Contact> conList = new List<Contact> ();
    if(Trigger.isAfter){
        if(Trigger.isInsert){
            for(Account acc: Trigger.new){
                conList.add(new Contact(LastName = 'DefaultContact', Email = 'default@email.com', AccountId = acc.Id));
            }
        }
        insert conList;
    }   
}