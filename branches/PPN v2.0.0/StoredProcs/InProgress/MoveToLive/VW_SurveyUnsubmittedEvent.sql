ALTER VIEW [dbo].[VW_SurveyUnsubmittedEvent]
AS
SELECT E.EventMetaId
, [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (E.EventTimeZone, E.EndDate ) SurveyEndDate
FROM 
	EventMeta E
INNER JOIN
	VW_EventInviteesUsers EI
	ON E.EventMetaId = EI.EventMetaId
LEFT JOIN
	UserSurvey US
	ON EI.EventMetaId = US.EventMetaId
	AND EI.UserId = US.UserId
WHERE
	ISNULL(E.SurveyId,0) <> 0
	AND ISNULL(US.IsSubmitted,0) =0
	--AND CAST(E.EndDate AS DATE) BETWEEN DATEADD(day,-1,CAST(GETUTCDATE() AS DATE)) AND CAST(GETUTCDATE() AS DATE)
GROUP BY 
	E.EventMetaId,E.EndDate, E.EventTimeZone
GO


