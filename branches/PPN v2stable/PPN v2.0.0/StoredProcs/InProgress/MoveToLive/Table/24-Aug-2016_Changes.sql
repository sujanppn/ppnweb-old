
-- to add the template for the player added in organization and player terminated from organization
Insert into NotificationTemplate values 
('UP0010','Player status changed to Terminated', 'Important Notification - Player Terminated','%USERNAME% has terminated %PLAYERNAME ON %DATE%',NULL, 'web'
,'Admin Coach', NULL,NULL,'%USERNAME% has terminated %PLAYERNAME ON %DATE%',NULL,NULL)


insert into NotificationTemplate 
values
('ORG0011','Player added to Organization','Notification - Player Added'
  ,'Player %PLAYERNAME% has been added to the %ORGANIZATIONNAME%',null,'web', 'Organization', null, GETUTCDATE(),'Player %PLAYERNAME% has been added to the %ORGANIZATIONNAME%',null,null)