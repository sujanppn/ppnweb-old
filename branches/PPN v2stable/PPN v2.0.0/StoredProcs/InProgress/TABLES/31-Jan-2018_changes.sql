--==== 31-Jan-2018 ============
INSERT INTO MeasurementType
(MeasurementName, ShortName, DisplayOrder, IsActive, CreatedDate, LookUpName)
values
('Level', 'Level', 1, 1, GETUTCDATE(), 'level');

INSERT INTO MeasurementMap
(MeasurementTypeId, MeasurementUnitId, IsActive, CreatedDate) 
VALUES
((SELECT TypeId FROM MeasurementType WHERE LookUpName = 'level'), (select MeasurementId FROM MeasurementUnit WHERE LookUpName = 'numeric'), 1, GETUTCDATE())