// Assign only project-specific users created in this org.
Map<String,String> assignments=new Map<String,String>{'niklaus'=>'Permission_Platform_1','kol'=>'HandsMen_Inventory','hmmarket'=>'HandsMen_Marketing','hmsales'=>'Permission_Platform_1'};
Set<String> names=new Set<String>(assignments.values());
Map<String,Id> psets=new Map<String,Id>();
for (PermissionSet ps:[SELECT Id,Name FROM PermissionSet WHERE Name IN :names]) psets.put(ps.Name,ps.Id);
Set<String> aliases=assignments.keySet();
String suffix=UserInfo.getOrganizationId().toLowerCase();
Set<String> usernames=new Set<String>();
for(String a:aliases) usernames.add(a+'.'+suffix+'@handsmen.example');
List<User> users=[SELECT Id,Alias FROM User WHERE Username IN :usernames AND IsActive=true];
Set<Id> userIds=new Map<Id,User>(users).keySet();
Set<String> assigned=new Set<String>();
for(PermissionSetAssignment psa:[SELECT AssigneeId,PermissionSetId FROM PermissionSetAssignment WHERE AssigneeId IN :userIds]) assigned.add(psa.AssigneeId+':'+psa.PermissionSetId);
List<PermissionSetAssignment> additions=new List<PermissionSetAssignment>();
for(User u:users) {
    Id ps=psets.get(assignments.get(u.Alias));
    if(ps!=null && !assigned.contains(u.Id+':'+ps)) additions.add(new PermissionSetAssignment(AssigneeId=u.Id,PermissionSetId=ps));
}
Database.SaveResult[] results=Database.insert(additions,false);
for(Database.SaveResult result:results) System.debug(result);
