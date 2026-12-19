Alter Table PlayerActivityAccuracy
Add ParticipantId INT
Alter Table PlayerActivityAccuracy
Add Constraint Fk_PlayerActivityAccuracy_Participants Foreign Key (ParticipantId) References Participants (ParticipantId)

Alter Table Tryouts
Add CompletedDate DATETIME
Alter Table Tryouts
Drop Column IsCompleted


------------------- 12-22-2-15 ( Tuesday) -------------------------------------------

Delete MeasurementMap Where MeasurementTypeId = (Select TypeId from MeasurementType Where LookupName = 'length')
Update MeasurementType Set DeletedDate = GETUTCDATE() Where LookupName in ('Reps','Sets')

Insert into MeasurementMap (MeasurementTypeId, MeasurementUnitId, IsActive, CreatedDate)

Select (Select TypeId from MeasurementType Where LookupName = 'length'),MeasurementUnitId, 1 , GETUTCDATE() from MeasurementMap WHere MeasurementTypeId = (Select TypeId from MeasurementType Where LookupName = 'distance')

