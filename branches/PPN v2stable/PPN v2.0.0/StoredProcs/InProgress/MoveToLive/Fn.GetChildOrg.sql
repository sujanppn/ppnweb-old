
/*THIS FUNCTION IS USED TO GET CHILD ORGANIZATION OF GIVEN Organization
@Created By: Manoj Kumar Shrestha
Created Date: 19-OCT-2016
Test: 
	SELECT * FROM [dbo].[Fn.GetChildOrg] (21) AS OrganizationId
	
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER FUNCTION [dbo].[Fn.GetChildOrg]
(
	@OrganizationId	INT
) RETURNS @TmpTable TABLE (OrgId INT)
AS
BEGIN
	DECLARE @I INT = 1
	declare @TmpChild table (orgId INT, id int);

	insert into @TmpChild values(@OrganizationId,@I);

	WHILE @I < 10
	BEGIN
		
		INSERT INTO @TmpTable
		SELECT OrganizationId FROM [dbo].[OrganizationInfo] WHERE ParentId in (select OrgId from @TmpChild where id = @I);
		
		INSERT INTO @TmpChild
		SELECT OrganizationId, (@I + 1) FROM [dbo].[OrganizationInfo] WHERE ParentId  in (select OrgId from @TmpChild where id = @I);

		IF not exists (select 1 from @TmpChild where id = (@I + 1))
			BREAK
		
		SET @I = @I + 1
	
	END;
			
	RETURN;
END;
