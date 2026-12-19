/*
Created by:      Sunil
Created Date:    7/8/2015
Desc:            To Get Data From [dbo].[EventEmailInvitation] 
Test: 
EXEC [dbo].[sp.EventEmailInvitation.Get]
@EventEmailInvitationId = 0
,@EventEmailInvitationGuid = NULL
,@OrganizationId = 0
,@EventMetaId = 3577
,@InviteeEmail = ''
,@AcceptedDate = ''
,@InviteeStatus = ''
,@InviteeDeletedDate = ''
,@CreatedBy = 0
,@CreatedDate = ''
,@UpdatedBy = 0
,@UpdatedDate = ''
,@DeletedBy = 0
,@DeletedDate = ''
,@ReferralLink = ''
,@PageNumber = 1
,@PageSize = 2
,@ShowDeleted = 0
,@ShowAll = 1
,@IsSystemGenerated = NULL
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.EventEmailInvitation.Get]
(
	@EventEmailInvitationId INT = 0
	,@EventEmailInvitationGuid UNIQUEIDENTIFIER = NULL
	,@OrganizationId INT = 0
	,@EventMetaId INT
	,@InviteeEmail VARCHAR(200) = ''
	,@AcceptedDate DATETIME = ''
	,@InviteeStatus CHAR(1) = ''
	,@InviteeDeletedDate DATETIME = ''
	,@CreatedBy INT = 0
	,@CreatedDate DATETIME = ''
	,@UpdatedBy INT = 0
	,@UpdatedDate DATETIME = ''
	,@DeletedBy INT = 0
	,@DeletedDate DATETIME = ''
	,@IsSystemGenerated BIT = NULL
	,@ReferralLink VARCHAR(500) = ''
	,@PageNumber INT = 1
	,@ShowDeleted SMALLINT = 0
	,@PageSize INT = 20
	,@ShowAll INT = 0
) AS 
BEGIN


	DECLARE @TotalRecords INT = 0;
	Declare @EmptyGuid uniqueidentifier= '00000000-0000-0000-0000-000000000000';
	WITH TMP_TBL AS
	(
	SELECT
	(ROW_NUMBER() OVER(ORDER BY E.[EventEmailInvitationId]))  AS RowNumber
	,E.EventEmailInvitationId
	FROM
		[dbo].[EventEmailInvitation] E WITH(NOLOCK)
	LEFT JOIN
		[dbo].[userInfo] UI WITH (NOLOCK)
		ON E.InviteeEmail = UI.UserEmail
		AND UI.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[OrgPlayer] OP WITH (NOLOCK)
		ON UI.UserId = OP.UserId
		AND E.OrganizationId = OP.OrganizationId
		AND OP.DeletedDate IS NULL
	LEFT JOIN
		VWTerminatedUser VTU
        ON OP.OrganizationId = VTU.OrganizationId
        AND OP.UserId = VTU.UserId
	LEFT JOIN
		EventUnSubscribe ES ON ES.UserId = UI.UserId AND ES.EventMetaId = E.EventMetaId
		AND ES.DeletedDate IS NULL
	LEFT JOIN
		EmailUnsubscribed EU ON EU.Email = E.InviteeEmail AND EU.OrganizationId = E.OrganizationId
		AND EU.DeletedDate IS NULL
	WHERE 
		(ISNULL(@EventEmailInvitationId,0) = 0 OR E.EventEmailInvitationId = @EventEmailInvitationId)
		AND VTU.OrgUserStatusId IS NULL
		AND ES.EventUnSubscribeId IS NULL
		AND EU.EmailUnsubscribedId IS NULL
		AND (ISNULL(@EventEmailInvitationGuid,@EmptyGuid) = @EmptyGuid OR E.EventEmailInvitationGuid = @EventEmailInvitationGuid)
		AND E.EventMetaId = @EventMetaId
		AND (ISNULL(@InviteeEmail,'') = '' OR E.InviteeEmail = @InviteeEmail)
		AND (ISNULL(@AcceptedDate,'') = '' OR E.AcceptedDate = @AcceptedDate)
		AND (ISNULL(@InviteeStatus,'') = '' OR E.InviteeStatus = @InviteeStatus)
		AND (ISNULL(@InviteeDeletedDate,'') = '' OR E.InviteeDeletedDate = @InviteeDeletedDate)
		AND E.DeletedDate IS NULL
		AND E.IsSystemGenerated = (CASE WHEN @IsSystemGenerated IS NULL THEN E.IsSystemGenerated ELSE @IsSystemGenerated END) 
		AND (ISNULL(@ReferralLink,'') = '' OR E.ReferralLink = @ReferralLink)
	)

	SELECT
		RowNumber
		,ISNULL(E.[EventEmailInvitationId],0) AS EventEmailInvitationId
		,E.[EventEmailInvitationGuid] AS EventEmailInvitationGuid
		,ISNULL(E.[OrganizationId],0) AS OrganizationId
		,ISNULL(E.[EventMetaId],0) AS EventMetaId
		,ISNULL(E.[InviteeEmail],'') AS InviteeEmail
		,ISNULL(CONVERT(VARCHAR(10),E.[AcceptedDate],1),'') AS AcceptedDate
		,ISNULL(E.[InviteeStatus],'') AS InviteeStatus
		,ISNULL(CONVERT(VARCHAR(10),E.[InviteeDeletedDate],1),'') AS InviteeDeletedDate
		,ISNULL(E.[CreatedBy],0) AS CreatedBy
		,ISNULL(CONVERT(VARCHAR(10),E.[CreatedDate],1),'') AS CreatedDate
		,ISNULL(E.[UpdatedBy],0) AS UpdatedBy
		,ISNULL(CONVERT(VARCHAR(10),E.[UpdatedDate],1),'') AS UpdatedDate
		,ISNULL(E.[DeletedBy],0) AS DeletedBy
		,ISNULL(CONVERT(VARCHAR(10),E.[DeletedDate],1),'') AS DeletedDate
		,ISNULL(E.[IsSystemGenerated],1) AS IsSystemGenerated
		,ISNULL(E.[ReferralLink],'') AS ReferralLink
	
	INTO #TBL_EventEmailInvitation
	FROM 
	TMP_TBL T

	 INNER JOIN 

	[dbo].[EventEmailInvitation] E  WITH(NOLOCK) ON E.EventEmailInvitationId = T.EventEmailInvitationId

	 SELECT * FROM #TBL_EventEmailInvitation
	 WHERE 
	 (@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
	 AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	 -- Finally Bind Pagination Info
	 SELECT @TotalRecords = COUNT(1) FROM #TBL_EventEmailInvitation

	 SELECT
	 @PageNumber AS PageNumber
	 ,@PageSize AS PageSize
	 ,@TotalRecords AS TotalRecords
	 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
END


