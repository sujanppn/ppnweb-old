

/*THIS PROCEDURE IS USED TO GET LATEST PLAYER EVALUATION RESULT FOR PERFORMANCE CENTER
@Created By: Vivek Shrestha
Created Date: 18-Jul-2015
Test: 

EXEC [dbo].[PB.PlayerLatestEvaluation.Get]
	@UserId = 335
	,@RequestingUserId = NULL
	,@TimeZone = 'Nepal Standard Time'
	,@IsOffered = 0
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[PB.PlayerLatestEvaluation.Get]
(
	@UserId		INT
	,@RequestingUserId INT = NULL
	,@TimeZone VARCHAR (100) = 'Central Standard Time'
	,@IsOffered BIT = 0
)
AS
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

-- GET LATEST TRYOUT FOR WHICH EVALUATION POINT IS ALREADY INSERTED
DECLARE  @tryoutId INT
Select TOP 1 @tryoutId = T.TryoutId from UserInfo UI
		JOIN
	Tryouts T ON UI.UserId = T.UserId
		JOIN
	EventMeta EM ON EM.EventMetaId = T.EventMetaId
		JOIN
	EventStatus ES ON ES.EventStatusId = EM.EventStatusId
		JOIN
	PlayerActivityMeasurement PAA ON PAA.TryoutId = T.TryoutId
		LEFT JOIN
	TryoutContract TC ON TC.TryoutId = T.TryoutId AND TC.DeletedDate IS NULL
		LEFT JOIN
	ContractStatus CS ON TC.ContractStatusId = CS.StatusId AND CS.DeletedDate IS NULL 
	WHERE UI.DeletedDate IS NULL
	AND T.DeletedDate IS NULL
	AND EM.DeletedDate IS NULL
	AND PAA.DeletedDate IS NULL
	AND UI.UserId = @UserId
	AND ISNULL(T.AverageScore, 0) <> 0
	AND ES.LookUpName != 'cancelled'
	AND (ISNULL(@IsOffered, 0) = 0 OR (CS.StatusName = 'Offer' AND CS.UseFor = 'evaluation'))
	ORDER BY EM.StartDate DESC

	--SELECT @tryoutId AS TRYOUT
IF @tryoutId IS NULL
	RETURN;

SET @TimeZone = [TSqlToolbox].[DateTimeUtil].[Fn.CheckTimeZone](@TimeZone);
--GET EVALUATION AVERAGES FOR EACH ACTIVITY GROUP
DECLARE @JsonResult VARCHAR(MAX) = '['
SELECT 		
	@JsonResult  +=  ISNULL(SUBSTRING(
		(SELECT ',' 
					+ '{"Id":"' + CAST(PAG.ActivityGroupId AS VARCHAR(15)) + '",' 
					+ '"Name":"' +  AG.ActivityGroupName + '",' 
					+ '"Value":' + '"' + CAST(CAST(ROUND (AVG( CAST (PAA.EvaluationPoint AS DECIMAL (8,2))), 2) AS float) AS VARCHAR(20)) + '" }'
		from PlayerActivityMeasurement PAA 
			JOIN 
		PBTemplateActivity PTA ON PTA.PBTemplateActivityId = PAA.PBTemplateActivityId 
		INNER JOIN
			[dbo].[PBTemplateActivitySection] PAS WITH (NOLOCK)
			ON PAS.PBTemplateActivitySectionId = PTA.PBTemplateActivitySectionId
		INNER JOIN
			[dbo].[PBTemplateActivityGroup] PAG WITH (NOLOCK)
			ON PAS.PBTemplateActivityGroupId = PAG.PBTemplateActivityGroupId
		LEFT JOIN
			ActivityGroup AG ON PAG.ActivityGroupId = AG.ActivityGroupId AND AG.DeletedDate IS NULL
		where PAA.TryoutId = @tryoutId
			AND PTA.DeletedDate IS NULL
			AND PAA.DeletedDate IS NULL
			AND PAG.DeletedDate IS NULL
			AND PAA.EvaluationPoint >= 0
			Group by PAG.PBTemplateId, PAG.ActivityGroupId, AG.ActivityGroupName
		FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),2,200000),'');
SET @JsonResult += ']';


Select 
	T.TryoutId as TryoutId
	,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZone,EM.[StartDate] ) AS StartDate
	,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZone,TC.[ContractChangedDate]) AS OfferedDate
	,EM.EventTitle AS EventTitle
	,OI.OrganizationName AS OrgName
	,ISNULL(A.City,'') AS OrgCity
	,ISNULL(SP.StateName, '') AS OrgState
	,@JsonResult AS EvaluationAverage
	,ISNULL(T.TotalScore, 0) AS TotalScore
	,ISNULL(T.AverageScore, 0) AS AverageScore
 from Tryouts T 
		JOIN
	EventMeta EM ON T.EventMetaId = EM.EventMetaId
		JOIN
	OrganizationInfo OI ON OI.OrganizationId = EM.OwnerOrganizationId
		LEFT JOIN
	TryoutContract TC ON T.TryoutId = TC.TryoutId AND TC.DeletedDate IS NULL
		LEFT JOIN
	Address A ON OI.OrganizationId = A.OrganizationId AND A.DeletedDate IS NULL
		LEFT JOIN
	StateProvince SP ON A.StateId = SP.StateId AND SP.DeletedDate IS NULL
	WHERE T.TryoutId = @tryoutId
	AND T.DeletedDate IS NULL
	AND EM.DeletedDate IS NULL
	AND OI.DeletedDate IS NULL
	AND ISNULL(T.AverageScore, 0) <> 0
END
