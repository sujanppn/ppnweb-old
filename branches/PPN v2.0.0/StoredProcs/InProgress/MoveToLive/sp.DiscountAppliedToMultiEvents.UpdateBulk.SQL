
/*
Created by:      Manoj Kumar Shrestha
Created Date:    14-Nov-2016
Desc:            Update Data to [dbo].[DiscountAppliedToEvents] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)

	EXEC [dbo].[sp.DiscountAppliedToMultiEvents.UpdateBulk]
	@DiscountIds = '1,2,3'
	,@EventMetaId = ''
	,@RequestingUserId = 0
	,@MsgType =	@MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText 

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.DiscountAppliedToMultiEvents.UpdateBulk]
(
	@EventMetaId UT_EventMetaId READONLY
	,@DiscountIds VARCHAR(200) = ''
	,@RequestingUserId INT = 0
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurDate DATETIME = GETUTCDATE();
	DECLARE @Tmp_Discount TABLE (Id INT);
	
	-- CHECKING, Eventmetaid given or not
	/*IF ISNULL(@EventMetaId,0) = 0
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Please, select the Event meta id '
		RETURN;
	END;*/
	
	IF ISNULL(@RequestingUserId,0) = 0
		SET @RequestingUserId = NULL;
	
	-- getting Discount Id in tabular form
	SELECT
		E.EventMetaId,
		T.items
	INTO #Tmp_Discount 
	FROM [dbo].[SplitBy](@DiscountIds,',') T
	CROSS JOIN
		@EventMetaId E;
	
	-- insert the new discountId for the eventmeta
	INSERT INTO [dbo].[DiscountAppliedToEvents]
	(EventMetaId, DiscountId, CreatedBy, CreatedDate)
	SELECT T.EventMetaId, Items, @RequestingUserId, @CurDate
	FROM
		#Tmp_Discount T
	LEFT JOIN
		[dbo].[DiscountAppliedToEvents] DAE WITH (NOLOCK)
		ON T.Items = DAE.DiscountId
		AND DAE.EventMetaId = T.EventMetaId
	WHERE
		DAE.DiscountAppliedToEventsId IS NULL
	
	-- delete from DiscountAppliedToEvents table if discount id not found in temp table
	DELETE DAE
	FROM
		[dbo].[DiscountAppliedToEvents] DAE WITH (NOLOCK)
	INNER JOIN
		#Tmp_Discount T
		ON T.Items = DAE.DiscountId
		AND DAE.EventMetaId = T.EventMetaId
	WHERE
		T.Items IS NULL
	
	SET @MsgType = 'OK'
	SET @MsgText = 'Data updated successfully.'
	
END
