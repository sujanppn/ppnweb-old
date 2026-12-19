
--=========== 3-Apr-2018 ==============
ALTER TABLE PlayerActivityGroupNote ADD  NoteVisibleToPlayer BIT;


--=========== 9-Apr-2018 ==============
ALTER TABLE [PBActivity] ADD UseInPlayerActivityLog BIT NULL;


----- 17 April 2018
update NotificationTemplate set [Text] = '%EVENTNAME% (%TEAMNAME%) game is scheduled by %CREATEDBY% on %FROMDATE%. See calendar for detail.', 
TextMobile = '%EVENTNAME% (%TEAMNAME%) game is scheduled by %CREATEDBY% on %FROMDATE%. See calendar for detail.'
WHERE Code = 'RST0013'