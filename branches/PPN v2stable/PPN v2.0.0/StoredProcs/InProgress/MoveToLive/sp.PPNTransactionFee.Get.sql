
/*
Created by:      RAJ SILWAL
Created Date:    9/23/2016
Desc:            To Get Data From [dbo].[PPNTransactionFee] 
Test: 
EXEC [dbo].[sp.PPNTransactionFee.Get]
@PPNTransactionFeeId = 0
,@OrgId = null
,@UpToCost = 50
,@TransactionFee =0
,@PageNumber = 1
,@PageSize = 2
,@ShowDeleted = 0
,@ShowAll = 1
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.PPNTransactionFee.Get]
(
	@PPNTransactionFeeId INT = 0
	,@OrgId INT = 0
	,@UpToCost DECIMAL = null
	,@TransactionFee DECIMAL = null
	,@PageNumber INT = 1
	,@ShowDeleted SMALLINT = 0
	,@PageSize INT = 20
	,@ShowAll INT = 0
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	/*CREATE TABLE #Tmp_TransactionFee
	(
		PPNTranCommissionId		INT
		,PPNTransactionFeeId	INT
		,UptoCost				MONEY
		,TransactionFee			MONEY
		,OrganizationId			INT
		,OrganizationName		VARCHAR(100)
		,OrgCommissionPercent 	Numeric(5,2)
	);
	INSERT INTO #Tmp_TransactionFee
		(PPNTranCommissionId, PPNTransactionFeeId, UptoCost, TransactionFee
			, OrganizationId, OrganizationName, OrgCommissionPercent)
	*/
	
	

	IF ISNULL(@PPNTransactionFeeId,0) <> 0
	BEGIN		
		SELECT PTC.PPNTranOrgCommissionId AS PPNTranOrgCommissionId
			, PTF.PPNTransactionFeeId AS PPNTransactionFeeId
			, PTF.UptoCost AS UptoCost
			,PTF.TransactionFee AS TransactionFee
			, @OrgId AS OrganizationId 
			, (SELECT OrganizationName FROM [dbo].[OrganizationInfo] WITH (NOLOCK) 
				WHERE OrganizationId = @OrgId AND DeletedDate Is NULL) AS OrganizationName
			, ISNULL(PTC.OrgCommissionPercent, PTF.OrgCommissionPercent) AS OrgCommissionPercent
		FROM
			[dbo].[PPNTransactionFee] PTF WITH(NOLOCK)
		LEFT JOIN
			[dbo].[PPNTranOrgCommission] PTC WITH (NOLOCK)
			ON PTF.PPNTransactionFeeId = PTC.PPNTransactionFeeId
			AND PTC.OrganizationId = @OrgId
		WHERE 
			PTF.PPNTransactionFeeId=ISNULL(@PPNTransactionFeeId,PTF.PPNTransactionFeeId)
		ORDER BY PTF.TransactionFee
	END;
	ELSE
	BEGIN
		SELECT PTC.PPNTranOrgCommissionId AS PPNTranOrgCommissionId
			, PTF.PPNTransactionFeeId AS PPNTransactionFeeId
			, PTF.UptoCost AS UptoCost
			,PTF.TransactionFee AS TransactionFee
			, @OrgId AS OrganizationId 
			, (SELECT OrganizationName FROM [dbo].[OrganizationInfo] WITH (NOLOCK) 
				WHERE OrganizationId = @OrgId AND DeletedDate Is NULL) AS OrganizationName
			, ISNULL(PTC.OrgCommissionPercent, PTF.OrgCommissionPercent) AS OrgCommissionPercent
		FROM
			[dbo].[PPNTransactionFee] PTF  WITH(NOLOCK)
		LEFT JOIN
			[dbo].[PPNTranOrgCommission] PTC WITH (NOLOCK)
			ON PTF.PPNTransactionFeeId = PTC.PPNTransactionFeeId
			AND PTC.OrganizationId = @OrgId
		ORDER BY PTF.TransactionFee
		
	END;
	
END


