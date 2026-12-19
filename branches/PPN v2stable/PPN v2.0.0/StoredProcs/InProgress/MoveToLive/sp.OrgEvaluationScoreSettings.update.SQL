

/*THIS PROCEDURE IS USED TO SAVE Evaluation Score Settings
@Created By: Manoj Kumar Shrestha
Created Date: 9-Jul-20015
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[sp.OrgEvaluationScoreSettings.update]
	@ActionType  = 'UPDATE'
	,@EvaluationScoreSettingsId	= null
	,@OrganizationId = 8
	,@BestScore	= 1
	,@WorstScore= 8
	,@ScoreColorXML='<EvaluationSetting>
						<Evaluation>
							<EvaluationPoint>1</EvaluationPoint><EvaluationColor>#9c7474</EvaluationColor><EvaluationDescription>OUTSTANDING</EvaluationDescription>
						</Evaluation>
				<Evaluation>
					<EvaluationPoint>2</EvaluationPoint><EvaluationColor>#cf2d2d</EvaluationColor><EvaluationDescription>BEST</EvaluationDescription>
				</Evaluation>
				<Evaluation>
					<EvaluationPoint>3</EvaluationPoint><EvaluationColor>#a31414</EvaluationColor><EvaluationDescription>GOOD</EvaluationDescription>
				</Evaluation>
				<Evaluation><EvaluationPoint>4</EvaluationPoint><EvaluationColor>#ad2222</EvaluationColor></Evaluation>
				<Evaluation><EvaluationPoint>5</EvaluationPoint><EvaluationColor>#c81c1c</EvaluationColor></Evaluation></EvaluationSetting>'

	, @ReturnPrimaryID	 = @ReturnPrimaryID OUTPUT
	, @MsgType	 =	@MsgType OUTPUT
	, @MsgText	 =	@MsgText OUTPUT
	
	
SELECT @MsgType Msgtype, @MsgText MsgText, @ReturnPrimaryID RetrunPrimaryId
*/

/*
Updated By: Manoj Kumar Shrestha	
Change Log Date: 13-Aug-2018	
Desc: EvaluationDescription Field added in table 'EvaluationScoreColor' and <EvaluationDescription> xml field added to the '@ScoreColorXML' parameter
*/
ALTER PROCEDURE [dbo].[sp.OrgEvaluationScoreSettings.update]
(
	@ActionType						VARCHAR(10)
	,@EvaluationScoreSettingsId		INT = NULL
	,@OrganizationId				INT
	,@BestScore						INT
	,@WorstScore					INT
	,@UseColorCode					BIT
	,@ScoreColorXML					xml
	,@RequestingUserId				INT = NULL
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@MsgType		VARCHAR(10) = NULL OUTPUT
	,@MsgText		VARCHAR(100) = NULL	OUTPUT
)
AS
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @ScoreSettingOutput table ( ID int );
	DECLARE @CurrentDate DATETIME = GETUTCDATE();
	DECLARE @SettingsId	INT;
	
	IF  ISNULL (@OrganizationId,0) = 0
	BEGIN
		SET @ReturnPrimaryID = ''
		SET @MsgType = 'ERROR'
		SET @MsgText = 'No operation'
		RETURN
	END;
	
	/*IF (@ActionType IN ('UPDATE','DELETE') AND ISNULL (@OrganizationId,0) = 0)
	BEGIN
		SET @ReturnPrimaryID = ''
		SET @MsgType = 'ERROR'
		SET @MsgText = ' Update/Delete Operation can not be performed.'
		RETURN
	END;*/
	/*IF (@ActionType IN ('UPDATE','DELETE') AND 
		NOT EXISTS (SELECT 1 FROM [dbo].[EvaluationScoreSettings] WITH (NOLOCK) WHERE OrganizationId = @OrganizationId AND DeletedDate IS NULL))
	BEGIN
		SET @ReturnPrimaryID = ''
		SET @MsgType = 'ERROR'
		SET @MsgText = ' Record does not exist.'
		RETURN
	END;*/
	
	IF (@ActionType <> 'DELETE')
	BEGIN
		
		--Initialize XML Pointer
		DECLARE @XmlPtr AS INT;
		DECLARE @TeamCnt INT;
		
		-- INSERTING XML DATA INTO TEMPORARY TABLE
		SELECT
			ROW_NUMBER() OVER(ORDER BY doc.col.value('EvaluationPoint[1]', 'int')) AS ID
			,doc.col.value('EvaluationPoint[1]', 'int') EvaluationPoint
			,doc.col.value('EvaluationColor[1]', 'varchar(12)') EvaluationColor
			,doc.col.value('EvaluationDescription[1]', 'varchar(500)') EvaluationDescription
		INTO #tmpEvaluationColorPoint
		FROM  @ScoreColorXML.nodes('/EvaluationSetting/Evaluation') doc(col)

		/*EXECUTE sp_xml_preparedocument @XmlPtr OUTPUT, @ScoreColorXML;	
		SELECT ROW_NUMBER() OVER(ORDER BY EvaluationPoint) AS ID, * INTO #tmpEvaluationColorPoint FROM
			OPENXML (@XmlPtr, '/EvaluationSetting/Evaluation', 2) WITH
			(
				EvaluationPoint INT,
				EvaluationColor VARCHAR(12)
			);

		EXECUTE sp_xml_removedocument @XmlPtr;*/
		SELECT * FROM #tmpEvaluationColorPoint
		--================== INSERTING DATA ==========
		IF (@ActionType= 'ADD')
		BEGIN
			-- INSERTING INTO MAIN TABLE
			INSERT INTO [dbo].[EvaluationScoreSettings]
			(OrganizationId, BestScore, worstScore,UseColorCode, CreatedDate)
			Output inserted.EvaluationScoreSettingsId into @ScoreSettingOutput
			VALUES
			(@OrganizationId, @BestScore, @worstScore, @UseColorCode, @CurrentDate);
			
			SELECT @SettingsId = ID FROM @ScoreSettingOutput;
			
			-- INSERTING INTO Score Color Table
			INSERT INTO [dbo].[EvaluationScoreColor]
			(EvaluationScoreSettingsId, EvaluationPoint, EvaluationColor,EvaluationDescription, CreatedDate)
			SELECT @SettingsId, EvaluationPoint, EvaluationColor,EvaluationDescription, @CurrentDate FROM #tmpEvaluationColorPoint;
			
			SET @ReturnPrimaryID = ''
			SET @MsgType = 'OK'
			SET @MsgText = 'Data added successfully.'
		END;
		ELSE IF (@ActionType= 'UPDATE')
		BEGIN
			PRINT 'INSIDE UPDATE'
			IF EXISTS (SELECT 1 FROM [dbo].[EvaluationScoreSettings] WITH (NOLOCK) WHERE OrganizationId = @OrganizationId AND DeletedDate IS NULL)
			BEGIN
				-- UPDATEING MAIN TABLE
				UPDATE
					[dbo].[EvaluationScoreSettings]
				SET 
					BestScore = (CASE WHEN @BestScore IS NULL THEN BestScore ELSE @BestScore END)
					,worstScore = (CASE WHEN @worstScore IS NULL THEN worstScore ELSE @worstScore END)
					,UseColorCode = @UseColorCode
					,UpdatedDate = @CurrentDate
				WHERE
					OrganizationId = @OrganizationId
					AND DeletedDate IS NULL;
					
				SELECT @EvaluationScoreSettingsId = EvaluationScoreSettingsId FROM [dbo].[EvaluationScoreSettings] WITH (NOLOCK) 
				WHERE OrganizationId = @OrganizationId AND DeletedDate IS NULL
				
			END;
			ELSE
			BEGIN
				INSERT INTO [dbo].[EvaluationScoreSettings]
				(OrganizationId, BestScore, worstScore, UseColorCode, CreatedDate)
					Output inserted.EvaluationScoreSettingsId into @ScoreSettingOutput
				VALUES
				(@OrganizationId, @BestScore, @worstScore, @UseColorCode, @CurrentDate);
				
				SELECT @EvaluationScoreSettingsId = ID FROM @ScoreSettingOutput;
			END;
			
			
				
			-- UPDATING DETAIL TABLE
			
			--========== UPDATING RECORDS ======
			UPDATE
				ESC
			SET 
				ESC.EvaluationColor = T.EvaluationColor
				,ESC.EvaluationDescription = T.EvaluationDescription
				,UpdatedDate = @CurrentDate
			FROM 
				[dbo].[EvaluationScoreColor] ESC WITH (NOLOCK)
			INNER JOIN
				#tmpEvaluationColorPoint T
				ON ESC.EvaluationPoint = T.EvaluationPoint
			WHERE
				ESC.EvaluationScoreSettingsId = @EvaluationScoreSettingsId
				AND ESC.DeletedDate IS NULL
			
			-- INSERTING ADDITIONAL NUMBER
			INSERT INTO [dbo].[EvaluationScoreColor]
			(EvaluationScoreSettingsId, EvaluationPoint, EvaluationColor,EvaluationDescription, CreatedDate)
			SELECT @EvaluationScoreSettingsId, T.EvaluationPoint, T.EvaluationColor,T.EvaluationDescription, @CurrentDate 
			FROM 
				#tmpEvaluationColorPoint T
			LEFT JOIN 
				/*(SELECT EvaluationScoreSettingsId, EvaluationPoint 
				FROM 
					[dbo].[EvaluationScoreColor]  WITH (NOLOCK) 
				WHERE EvaluationScoreSettingsId = @EvaluationScoreSettingsId
				AND DeletedDate IS NULL) ESC
				ON T.EvaluationPoint =  ESC.EvaluationPoint*/
				[dbo].[EvaluationScoreColor] ESC WITH (NOLOCK)
				ON T.EvaluationPoint =  ESC.EvaluationPoint
				AND EvaluationScoreSettingsId = @EvaluationScoreSettingsId
				AND ESC.DeletedDate IS NULL
			WHERE 
				ESC.EvaluationScoreSettingsId IS NULL
				
			--============ DELETING NOT AVAILABLE RECORDS
			UPDATE
				ESC
			SET 
				ESC.DeletedDate = @CurrentDate
			FROM 
				[dbo].[EvaluationScoreColor] ESC WITH (NOLOCK)
			LEFT JOIN
				#tmpEvaluationColorPoint T
				ON ESC.EvaluationPoint = T.EvaluationPoint				
			WHERE
				ESC.EvaluationScoreSettingsId = @EvaluationScoreSettingsId
				AND ESC.DeletedDate IS NULL
				AND T.EvaluationPoint IS NULL
			
			SET @ReturnPrimaryID = ''
			SET @MsgType = 'OK'
			SET @MsgText = 'Data saved successfully.'
		END;
	END;
	ELSE
	BEGIN
		-- DELETING FROM MAIN TABLE
		UPDATE
			[dbo].[EvaluationScoreSettings]
		SET 
			DeletedDate = @CurrentDate
		WHERE
			EvaluationScoreSettingsId = @EvaluationScoreSettingsId;
		
		-- DELETING FROM DETAIL TABLE
		UPDATE
			[dbo].[EvaluationScoreColor]
		SET 
			DeletedDate = @CurrentDate
		WHERE
			EvaluationScoreSettingsId = @EvaluationScoreSettingsId;
			
		SET @ReturnPrimaryID = ''
		SET @MsgType = 'OK'
		SET @MsgText = 'Data deleted successfully.'
	END;

END;

