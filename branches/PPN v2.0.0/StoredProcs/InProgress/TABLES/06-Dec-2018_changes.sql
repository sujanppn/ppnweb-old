--========== 06-Dec-2018 =========
INSERT INTO MeasurementType ( MeasurementName, ShortName, DisplayOrder, IsActive, CreatedDate, LookUpName)
VALUES
('Spin Rate', 'Spin', 1, 1, GETUTCDATE(), 'spinrate');


INSERT INTO MeasurementUnit
(UnitName, ShortName, DisplayOrder, IsActive, CreatedDate, LookUpName, UnitDataType)
VALUES
('Revolutions per minute', 'RPM', 1,1,GETUTCDATE(), 'revolutionsperminute', 'N2');

INSERT INTO MeasurementMap
(MeasurementTypeId, MeasurementUnitId, IsActive, CreatedDate)
values
((select TypeId from MeasurementType where LookUpName = 'spinrate')
, (SELECT MeasurementId FROM MeasurementUnit where LookUpName = 'revolutionsperminute'), 1, GETUTCDATE());