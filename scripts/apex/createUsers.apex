// Optional: change false to true only after replacing the email with an address you own.
Boolean createActiveUsers=false;
String ownedEmail='REPLACE_WITH_YOUR_EMAIL';
if (!createActiveUsers || !ownedEmail.contains('@')) {
    System.debug('No users created. Edit script with your own email and enable explicitly.');
} else {
    List<Profile> profiles=[SELECT Id FROM Profile WHERE Name='Platform 1' LIMIT 1];
    if (profiles.isEmpty()) {
        System.debug('Create/deploy Platform 1 with Salesforce Platform license first.');
    } else {
        Map<String,Id> roleIds=new Map<String,Id>();
        for (UserRole r:[SELECT Id,DeveloperName FROM UserRole WHERE DeveloperName IN ('Sales','Inventory','Marketing')]) roleIds.put(r.DeveloperName,r.Id);
        List<String> firstNames=new List<String>{'Niklaus','Kol','Demo','Demo'};
        List<String> lastNames=new List<String>{'Mikaelson','Mikaelson','Marketing','Sales'};
        List<String> aliases=new List<String>{'niklaus','kol','hmmarket','hmsales'};
        List<String> roleNames=new List<String>{'Sales','Inventory','Marketing','Sales'};
        List<User> newUsers=new List<User>();
        String suffix=UserInfo.getOrganizationId().toLowerCase();
        Set<String> desired=new Set<String>();
        for (String a:aliases) desired.add(a+'.'+suffix+'@handsmen.example');
        Set<String> existing=new Set<String>();
        for (User u:[SELECT Username FROM User WHERE Username IN :desired]) existing.add(u.Username);
        for (Integer n=0;n<aliases.size();n++) {
            String username=aliases[n]+'.'+suffix+'@handsmen.example';
            if (existing.contains(username) || !roleIds.containsKey(roleNames[n])) continue;
            newUsers.add(new User(FirstName=firstNames[n],LastName=lastNames[n],Alias=aliases[n],Username=username,
                Email=ownedEmail,CommunityNickname=aliases[n]+suffix.left(8),ProfileId=profiles[0].Id,UserRoleId=roleIds.get(roleNames[n]),
                TimeZoneSidKey='Asia/Kolkata',LocaleSidKey='en_IN',EmailEncodingKey='UTF-8',LanguageLocaleKey='en_US',
UserPermissionsSFContentUser=false,
IsActive=true));
        }
        Database.SaveResult[] output=Database.insert(newUsers,false);
        for (Integer n=0;n<output.size();n++) System.debug(newUsers[n].Username+': '+(output[n].isSuccess()?'CREATED':String.valueOf(output[n].getErrors())));
    }
}
