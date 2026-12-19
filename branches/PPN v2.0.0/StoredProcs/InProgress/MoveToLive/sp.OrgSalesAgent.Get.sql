/*
Created by:      Manoj Kumar Shrestha
Created Date:    25-May-2017
Desc:            To Get Data From [dbo].[OrgSalesAgent] 
Test: 
EXEC [dbo].[sp.OrgSalesAgent.Get]
	@OrgSalesAgentId = 0
	,@SalesAgentId = 0
	,@OrganizationId = 0
	,@PageNumber = 1
	,@PageSize = 2
	,@ShowAll = 1
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrgSalesAgent.Get]
(
	@OrgSalesAgentId INT = 0
	,@SalesAgentId INT = 0
	,@UserId	 INT = 0
	,@OrganizationId INT = 0
	,@PageNumber INT = 1
	,@PageSize INT = 20
	,@ShowAll INT = 0
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurDate DATETIME = GETUTCDATE();	
	DECLARE @TotalRecords INT = 0;
	
	WITH TMP_TBL AS
	(
	SELECT
		(ROW_NUMBER() OVER(ORDER BY UI.FullName, OI.OrganizationName))  AS RowNumber
		,S.OrgSalesAgentId
		,UI.UserId
		,(UI.FullName) AS UserFullName
		,OI.OrganizationName AS OrganizationName
	FROM
		[dbo].[OrgSalesAgent] S WITH(NOLOCK)
	INNER JOIN
		dbo.SalesAgent SA
		ON SA.SalesAgentId = S.SalesAgentId
	INNER JOIN
		VW_UserProfile UI WITH (NOLOCK)
		ON UI.UserId = SA.UserId
	INNER JOIN
		OrganizationInfo  OI WITH (NOLOCK)
		ON OI.OrganizationId = S.OrganizationId
	WHERE 
		(S.OrgSalesAgentId = (CASE WHEN ISNULL(@OrgSalesAgentId,0) = 0 THEN S.OrgSalesAgentId ELSE @OrgSalesAgentId END))
		AND (S.SalesAgentId = (CASE WHEN ISNULL(@SalesAgentId,0) = 0 THEN S.SalesAgentId ELSE @SalesAgentId END))
		AND (SA.UserId = (CASE WHEN ISNULL(@UserId,0) = 0 THEN SA.UserId ELSE @UserId END))
		AND (S.OrganizationId = (CASE WHEN ISNULL(@OrganizationId,0) = 0 THEN S.OrganizationId ELSE @OrganizationId END))
	)
	SELECT
		RowNumber
		,ISNULL(S.[SalesAgentId],0) AS SalesAgentId
		,ISNULL(S.OrgSalesAgentId,0) AS OrgSalesAgentId
		,T.UserId
		,T.UserFullName
		,ISNULL(S.[OrganizationId],0) AS OrganizationId
		,T.OrganizationName
		,S.[EffectiveDate] AS EffectiveDate
		,S.[EffectiveToDate] AS EffectiveToDate
		,PPNPackageJson = '[' + STUFF((SELECT ', ' 
								+ '{"Id":' + CAST(CT.Id AS  VARCHAR(10)) + ','
								+ '"Value":"' + CT.Value + '",'
								+'"CommissionPercent":"' + CAST(SAD.CommissionPercent AS VARCHAR(10))+ '",'
								+'"LookupName":"' + CT.LookUpName + '" }'
							FROM
								CommissionType CT
							INNER JOIN
								OrgSalesAgentDtl SAD
								ON CT.Id = SAD.CommissionTypeId
							WHERE 
								SAD.OrgSalesAgentId = S.OrgSalesAgentId
							FOR XML PATH(''), root('MyString'), type 
								 ).value('/MyString[1]','varchar(max)'), 1, 2, '') + ']'
		  ,STUFF((SELECT ', ' 
				
				+ '' + CT.Value + ': '
				+' ' + CAST(SAD.CommissionPercent AS VARCHAR(10))+ ''
				
			FROM
				CommissionType CT
			INNER JOIN
				OrgSalesAgentDtl SAD
				ON CT.Id = SAD.CommissionTypeId
			WHERE 
				SAD.OrgSalesAgentId = S.OrgSalesAgentId
			FOR XML PATH(''), root('MyString'), type 
				 ).value('/MyString[1]','varchar(max)'), 1, 2, '') + '' AS SalesAgentCommissionStr
	INTO
		#TBL_SalesAgent
	FROM
		TMP_TBL T
	INNER JOIN
		[dbo].[OrgSalesAgent] S  WITH(NOLOCK) 
		ON S.OrgSalesAgentId = T.OrgSalesAgentId
	
	
	SELECT * FROM #TBL_SalesAgent
	WHERE 
		(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #TBL_SalesAgent

	IF @ShowAll <> 1
	BEGIN
		SELECT
		@PageNumber AS PageNumber
		,@PageSize AS PageSize
		,@TotalRecords AS TotalRecords
		,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END;
END
