
/*
Created by:      Manoj Kumar Shrestha
Created Date:    30-May-2017
Desc:            Update Data to [dbo].[PPNPackage] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[sp.PPNPackage.Update]
	@ActionType  = 'UPDATE'
	,@PPNPackageId = 0
	,@PackageName = ''
	,@MonthlyFee = ''
	,@YearlyFee = ''
	,@IsActive = 1
	,@LookUpName = ''
	,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
	,@MsgType =	@MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT

	SELECT @MsgType, @MsgText, @ReturnPrimaryID 

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.PPNPackage.Update]
(
	@ActionType VARCHAR(10)
	,@PPNPackageId INT = 0
	,@PackageName VARCHAR(300) = ''
	,@MonthlyFee NUMERIC(12,2) = ''
	,@YearlyFee NUMERIC(12,2) = ''
	,@IsActive BIT = 1
	,@LookUpName VARCHAR(300) = ''
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @PPNPackageOutput TABLE (Id INT);
	DECLARE @CurDate DATETIME = GETUTCDATE();
	
	IF (
		(@ActionType <> 'ADD')
		AND NOT EXISTS (SELECT 1 FROM [dbo].[PPNPackage] WHERE [PPNPackageId] = @PPNPackageId)
	)
	BEGIN
		SET @ReturnPrimaryID = ''
		SET @MsgType='ERROR'
		SET @MsgText='Record does not exist.'
		RETURN;
	END
	
	IF (@ActionType <> 'DELETE')
	BEGIN
		IF (@ActionType = 'ADD')
		BEGIN
			INSERT INTO [dbo].[PPNPackage]
			(
				[PackageName]
				,[MonthlyFee]
				,[YearlyFee]
				,[IsActive]
				,[CreatedDate]
				,[LookUpName]
			)
			OUTPUT inserted.PPNPackageId INTO @PPNPackageOutput
			VALUES
			(
				@PackageName
				,@MonthlyFee
				,@YearlyFee
				,@IsActive
				,@CurDate
				,@LookUpName
			);
			

			SET @ReturnPrimaryID = (SELECT Id FROM @PPNPackageOutput);
			SET @MsgType='OK'
			SET @MsgText='Data added successfully.'
		END
		ELSE IF (@ActionType = 'UPDATE')
		BEGIN
			UPDATE [dbo].[PPNPackage]
			SET
				[PackageName] = CASE WHEN ISNULL(@PackageName,'') = '' THEN [PackageName] ELSE @PackageName END
				,[MonthlyFee] = CASE WHEN ISNULL(@MonthlyFee,'') = '' THEN [MonthlyFee] ELSE @MonthlyFee END
				,[YearlyFee] = CASE WHEN ISNULL(@YearlyFee,'') = '' THEN [YearlyFee] ELSE @YearlyFee END
				,[IsActive] = CASE WHEN ISNULL(@IsActive,1) = 1 THEN [IsActive] ELSE @IsActive END
				,[LookUpName] = CASE WHEN ISNULL(@LookUpName,'') = '' THEN [LookUpName] ELSE @LookUpName END
			WHERE PPNPackageId = @PPNPackageId


			SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@PPNPackageId)
			SET @MsgType='OK'
			SET @MsgText='Data edited successfully.'
		END
	END
	ELSE
	BEGIN
		DELETE FROM  [dbo].[PPNPackage] WHERE PPNPackageId = @PPNPackageId
			
		SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@PPNPackageId)
		SET @MsgType='OK'
		SET @MsgText='Data deleted successfully.'
	END
END
