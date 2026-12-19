--========== 12-Nov-2018 ==== CHANGES ========

INSERT INTO CoachTitle
(CoachTitle, ShortName, IsActive, CreatedDate)
values
('Orthopedic','Orth',1, GETUTCDATE()),
('Physical Therapist','Phy',1, GETUTCDATE()),
('Sports Performance Coach','Sports',1, GETUTCDATE()),
('Physiotherapist','physio',1, GETUTCDATE());


INSERT INTO InjuryType
(InjuryTypeName, LookupName)
values
('Shoulder Pain', 'shoulderpain'),
('Elbow Pain', 'elbowpain'),
('Knee Pain', 'kneepain'),
('Angle/Foot Pain', 'anglefootpain'),
('Other', 'other');