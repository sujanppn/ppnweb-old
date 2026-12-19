
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
/*
EXEC [dbo].[sp.SalesAgent.GetSalesAgentWithPackage]
	@UserId = 3,
	@SalesAgentId=36
	
*/
/*
Updated By: Manoj Kumar Shrestha
Change Log Date: 30-Oct-2017 
Desc: Assigned commission type selected in Json format

*/
-- =============================================
ALTER PROCEDURE [dbo].[sp.SalesAgent.GetSalesAgentWithPackage]
(
	@UserId INT,
	@SalesAgentId INT=0
)
AS
BEGIN
	SET NOCOUNT ON;
	
	SELECT 
		SA.SalesAgentId,
		[sa].[UserId],
		[UI].[Fullname] AS        [AgentName],
		[sa].[SalesAgentId],
		[sa].[OrganizationId],
		[oi].[OrganizationName],
		[sa].[EffectiveDate] AS   [EffectiveFrom],
		[sa].[EffectiveToDate] AS [EffectiveTo],
		'[' + STUFF((SELECT ', ' 
				+ '{"Id":' + CAST(CT.Id AS  VARCHAR(10)) + ','
				+ '"Value":"' + CT.Value + '",'
				+'"CommissionPercent":"' + CAST(SAD.CommissionPercent AS VARCHAR(10))+ '",'
				+'"LookupName":"' + CT.LookUpName + '" }'
			FROM
				CommissionType CT
			INNER JOIN
				SalesAgentDtl SAD
				ON CT.Id = SAD.CommissionTypeId
			WHERE 
				SAD.AgentId = SA.SalesAgentId
			FOR XML PATH(''), root('MyString'), type 
				 ).value('/MyString[1]','varchar(max)'), 1, 2, '') + ']' AS SalesAgentCommissionDtl,

		'' + STUFF((SELECT ', ' 
				
				+ '' + CT.Value + ': '
				+' ' + CAST(SAD.CommissionPercent AS VARCHAR(10))+ ''
				
			FROM
				CommissionType CT
			INNER JOIN
				SalesAgentDtl SAD
				ON CT.Id = SAD.CommissionTypeId
			WHERE 
				SAD.AgentId = SA.SalesAgentId
			FOR XML PATH(''), root('MyString'), type 
				 ).value('/MyString[1]','varchar(max)'), 1, 2, '') + '' AS SalesAgentCommissionStr
	FROM 
		[SalesAgent] AS [sa]
	INNER JOIN 
		[VW_UserProfile] AS [ui] 
		ON [sa].[UserId] = [ui].[UserId]
	 INNER JOIN 
		[OrganizationInfo] AS [oi] 
		ON [sa].[OrganizationId] = [oi].[OrganizationId]
	WHERE 
	[sa].[UserId] = @UserId AND
	((ISNULL(@SalesAgentId,0) = 0) OR ([sa].[SalesAgentId]=@SalesAgentId))
	 

		  
END
