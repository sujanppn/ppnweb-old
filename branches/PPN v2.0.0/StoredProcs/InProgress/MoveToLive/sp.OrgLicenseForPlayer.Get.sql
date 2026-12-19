

/* THIS PROCEDURE IS USED TO get Player List OF Organization
Created by:      Manoj Kumar Shrestha
Created Date:    21-Jul-2016
Desc:            get data from [dbo].[OrgLicense] , OrgLicenseForPlayer
Test: 
EXEC [dbo].[sp.OrgLicenseForPlayer.Get]
	@OrganizationId = 2
	,@RequestingUserId	 = 0
	,@PageNumber  = 1
	,@PageSize  = 20
	,@ShowAll  = 0


*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrgLicenseForPlayer.Get]
(
	@OrganizationId	INT = 0
	,@RequestingUserId	INT = 0
	,@SearchText 	VARCHAR(100) = ''
	,@Field			VARCHAR(50) = NULL
	,@Dir		VARCHAR(6) = NULL
	,@PageNumber INT = 1
	,@PageSize INT = 20
	,@ShowAll INT = 0
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @CurDate DATE = CAST(GETUTCDATE() AS DATE);
	DECLARE @TotalRecords INT = 0;
	
	--=== CHECK IF ORGANIZATION HAVE Enterprise License
	IF EXISTS (SELECT 1 FROM VWOrgLicense VOL
				INNER JOIN LicenseType LT WITH (NOLOCK)
					ON VOL.LicenseTypeId = LT.LicenseTypeId
				WHERE
					VOL.OrganizationId = @OrganizationId
					AND LT.LookUpName = 'enterprise')
	BEGIN
	
		SELECT ROW_NUMBER() OVER (ORDER BY (CASE WHEN VOLP.OrgLicenseId IS NULL THEN 0 ELSE 1 END) DESC, UI.FirstName ) RowNumber
		 ,UI.UserId, (UI.FirstName + ' ' + UI.LastName) AS PlayerName
		 , (CASE WHEN VOLP.OrgLicenseId IS NULL THEN 0 ELSE 1 END) AS HasLicense
		 ,VOLP.OrgLicenseForPlayerId
		 ,VOLP.OrgLicenseId, VOLP.EffectiveFromDate, VOLP.EffectiveToDate
		 ,VOLP.LicenseTypeId, VOLP.LicenseSubTypeId, VOLP.Remarks
		INTO #Tmp_License
		FROM 
			[dbo].[OrgPlayer] OP WITH (NOLOCK)
		INNER JOIN
			[dbo].[UserInfo] UI WITH (NOLOCK)
			ON OP.UserId = UI.UserId
		LEFT JOIN
			VWOrgLicenseForPlayer VOLP
			ON UI.UserId = VOLP.UserId
			AND OP.OrganizationId = VOLP.OrganizationId
		WHERE
			OP.OrganizationId = @OrganizationId
			AND (UI.FirstName LIKE (CASE WHEN ISNULL(@SearchText,'') = '' THEN '%%' ELSE '%'+ @SearchText +'%' END)
				OR UI.LastName LIKE '%'+ @SearchText +'%' )
		
		/*WHERE
			OL.OrganizationId = @OrganizationId
			AND @CurDate BETWEEN CAST(OLP.EffectiveFromDate AS DATE) AND CAST(OLP.EffectiveToDate AS DATE)*/
			
		
		-- ADDED FOR SORTING PURPOSE ONLY ======
		SELECT * INTO #Tmp_License1 FROM #Tmp_License WHERE 1 = 0;
		
		ALTER TABLE #Tmp_License1 ADD RowNumber1 INT IDENTITY;	
		
		DECLARE @SQL NVARCHAR(MAX) = N'INSERT INTO #Tmp_License1
										SELECT * FROM #Tmp_License ORDER BY  '
										+ (CASE WHEN ISNULL(@Field,'') = '' THEN 'RowNumber' ELSE @Field END) + ' '+
										(CASE WHEN ISNULL(@Dir,'') = '' THEN 'ASC' ELSE @Dir END) 
										
		EXECUTE sp_executeSQL      -- Dynamic T-SQL
				@SQL	
		-- ADDED FOR SORTING PURPOSE ONLY ====== END
		
		-- Paging
		SELECT * FROM #Tmp_License1
		WHERE 
			(@ShowAll =1 OR (RowNumber1 > ((@PageNumber-1) * @PageSize)))
			AND  ((@ShowAll = 1 OR RowNumber1 <=((@PageNumber-1) * @PageSize) +@PageSize))
		-- Finally Bind Pagination Info
		SELECT @TotalRecords = COUNT(1) FROM #Tmp_License

		IF (ISNULL(@ShowAll,0) <> 1)
		BEGIN
			 SELECT
				 @PageNumber AS PageNumber
				 ,@PageSize AS PageSize
				 ,@TotalRecords AS TotalRecords
				 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
		END
		
		DROP TABLE #Tmp_License;
		DROP TABLE #Tmp_License1;
	END;
	
END;
	