/* THIS PROCEDURE IS USED TO KNOW THE LICENSE OF ALL ORGANIZATION
Created by:      Manoj Kumar Shrestha
Created Date:    07-Jul-2016
Desc:            get data from [dbo].[OrganizationInfo] , OrgLicense, OrgLicenseDtl
Test: 
EXEC [dbo].[sp.AllOrgLicense.Get]
	@RequestingUserId	 = 0,
	@OrgName = ''
	,@PageNumber  = 1
	,@PageSize  = 20
	,@ShowAll  = 1
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.AllOrgLicense.Get]
(@RequestingUserId           INT=0,
 @HavingLicenseOnly          INT=1,
 @OrgName           VARCHAR(100)='',
 @PageNumber                 INT=1,
 @PageSize                   INT=20,
 @ShowAll                    INT=1
)
AS
	    BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
		   SET NOCOUNT ON;
		   DECLARE @CurDate DATE=CAST(GETUTCDATE() AS DATE);
		   DECLARE @TotalRecords INT=0;

		   SELECT ROW_NUMBER() OVER(ORDER BY [OI].[OrganizationName]) AS [RowNumber],
				[OI].[OrganizationId],
				[OI].[OrganizationName],
				[UP].[FullName] AS                                     [OwnerName],
				[OI].[EmailAddress],
				[OI].[PhoneNumber],
				[OL].[OrgLicenseId],
				[LT].[LicenseTypeId],
				[LT].[LicenseTypeName],
				[OL].[HasIntroductoryPlan],
				[OL].[PaymentFrequency],
				[OL].[InactivatedDate],
				(CASE
					WHEN [OL].[OrgLicenseId] IS NULL
						OR [LT].[LicenseTypeId] IS NULL
					THEN 'No License'
					WHEN ISNULL([OL].[InactivatedDate], @CurDate) > @CurDate
					THEN 'Inactive'
					ELSE 'Active'
					END) AS                                           [LicenseStatus],
				[OLB].[IsTrial],
				(CASE WHEN OLB.PrevBillTrial= 1 AND (OLB.PaymentStatusLookupName IS NULL  OR OLB.PaymentStatusLookupName IN ('pending', 'cancel'))
					THEN 1 ELSE 0 END) AS CanExtendTrialandDeleteBill
		   INTO [#Tmp_orgLicense]
		   FROM [dbo].[OrganizationInfo] AS [OI]
		   LEFT JOIN [OrgLicense] AS [OL] ON [OI].[OrganizationId] = [OL].[OrganizationId]
		   LEFT JOIN [dbo].[LicenseType] AS [LT] WITH (NOLOCK) ON [LT].[LicenseTypeId] = [OL].[LicenseTypeId]
		   LEFT JOIN [VW_UserProfile] AS [UP] ON [OI].[UserId] = [UP].[UserId]
		   LEFT JOIN [VWOrgLicenseWithLastBill] AS [OLB] ON [OL].[OrgLicenseId] = [OLB].[OrgLicenseId]
		   WHERE([OI].[OrganizationName] LIKE @OrgName+'%'
			    OR @OrgName = ''
			    OR @OrgName IS NULL)
			   AND CASE
					 WHEN @HavingLicenseOnly = 1
					 THEN [OL].[OrgLicenseId]
					 ELSE [OI].[OrganizationId]
					 END IS NOT NULL

--LEFT JOIN [dbo].[OrganizationInfo] AS [OI] WITH (NOLOCK) ON [OI].[OrganizationId] = [OL].[OrganizationId]
-- Paging 
		   SELECT *
		   FROM [#Tmp_orgLicense]
		   WHERE(@ShowAll = 1
			    OR ([RowNumber] > ((@PageNumber - 1) * @PageSize)))
			   AND ((@ShowAll = 1
				    OR [RowNumber] <= ((@PageNumber - 1) * @PageSize) + @PageSize))
		   ORDER BY [OrganizationName] ASC
-- Finally Bind Pagination Info
		   SELECT @TotalRecords=COUNT(1)
		   FROM [#Tmp_orgLicense]

		   IF(ISNULL(@ShowAll, 0) <> 1)
			  BEGIN
				 SELECT @PageNumber AS                                                    [PageNumber],
					   @PageSize AS                                                      [PageSize],
					   @TotalRecords AS                                                  [TotalRecords],
					   CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS [TotalPages]
			  END

		   DROP TABLE [#Tmp_orgLicense];

	    END;
