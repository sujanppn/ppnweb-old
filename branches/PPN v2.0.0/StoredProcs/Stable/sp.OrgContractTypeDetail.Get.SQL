
/*
Created by:      Sunil
Created Date:    2/8/2016
Desc:            To Get Data From [dbo].[OrgContractType] 
Test: 
DECLARE @MsgText VARCHAR(100), @MsgType VARCHAR(10)
EXEC [dbo].[sp.OrgContractTypeDetail.Get]
@ContractTypeId = 1
,@RequestingUserId=3
,@MsgType =	@MsgType  OUTPUT
	,@MsgText =	@MsgText OUTPUT
	
SELECT @MsgType As MsgType, @MsgText AS MsgText
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrgContractTypeDetail.Get]
(
	@ContractTypeId INT
	,@RequestingUserId INT	
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
-- TO DO : Need to check permission 
		BEGIN
	
		SELECT * from OrgContractType WITH (NOLOCK) 
		WHERE ContractTypeId = @ContractTypeId
		AND DeletedOnUtc IS NULL;
	END

	BEGIN
	
		SET @MsgType = 'OK'
		SET @MsgText = 'Success';
	END
END