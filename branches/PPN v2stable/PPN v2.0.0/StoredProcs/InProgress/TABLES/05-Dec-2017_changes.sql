--===================== 05-Dec-2017 =======
UPDATE EventPayment
SET
	CreatedBy = PaidBy
WHERE
	CreatedBy IS NULL;
	
--======= 08-DEC-2017 ==========
DROP PROCEDURE [Kpm.Kpm.UpdateByCoach]