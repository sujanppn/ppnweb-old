/*
Created by:      Prashant
Created Date:    2/5/2015
Desc:            Update Data to [dbo].[AcademicInfo] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[sp.AcademicInfo.Update]
@ActionType  = 'UPDATE'
,@AcademicInfoId = 0
,@UserId = 0
,@GraduationYear = null
,@SchoolType = ''
,@SchoolName = ''
,@Address1 = ''
,@Address2 = ''
,@City = ''
,@StateId = 0
,@CountryId = 0
,@ZipCode = ''
,@PhoneNumber = ''
,@Counselor = ''
,@CounselorPhoneNumber = ''
,@CounselorEmail = ''
,@GPA = NULL
,@SATScore = NULL
,@ACTScore = NULL
,@Starr = NULL
,@ClassRank = NULL
,@Acheivement = ''
,@ExtraActivity = ''
,@Volunteer = ''
,@VisibilityMode = 0
,@IsActive = 1
,@CreatedBy = 0
,@CreatedDate = ''
,@UpdatedBy = 0
,@UpdatedDate = ''
,@DeletedBy = 0
,@DeletedDate = ''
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

ALTER PROCEDURE [dbo].[sp.AcademicInfo.Update]
(
	@ActionType VARCHAR(10)
	,@AcademicInfoId INT = 0
	,@UserId INT = 0
	,@GraduationYear SMALLINT = NULL
	,@SchoolType VARCHAR(20) = ''
	,@SchoolName VARCHAR(60) = ''
	,@Address1 VARCHAR(300) = ''
	,@Address2 VARCHAR(300) = ''
	,@City VARCHAR(100) = ''
	,@StateId INT = 0
	,@CountryId INT = 0
	,@ZipCode VARCHAR(10) = ''
	,@PhoneNumber VARCHAR(20) = ''
	,@Counselor VARCHAR(60) = ''
	,@CounselorPhoneNumber VARCHAR(20) = ''
	,@CounselorEmail VARCHAR(300) = ''
	,@GPA NUMERIC = NULL
	,@SATScore NUMERIC = NULL
	,@ACTScore NUMERIC = NULL
	,@Starr NUMERIC = NULL
	,@ClassRank NUMERIC = NULL
	,@Acheivement VARCHAR(100) = ''
	,@ExtraActivity VARCHAR(100) = ''
	,@Volunteer VARCHAR(100) = ''
	,@VisibilityMode INT = 0
	,@IsActive BIT = 1
	,@CreatedBy INT = 0
	,@CreatedDate DATETIME = ''
	,@UpdatedBy INT = 0
	,@UpdatedDate DATETIME = ''
	,@DeletedBy INT = 0
	,@DeletedDate DATETIME = ''
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;


IF (
	(@ActionType <> 'ADD')
	AND NOT EXISTS (SELECT 1 FROM [dbo].[AcademicInfo] WHERE [AcademicInfoId] = @AcademicInfoId)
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
				INSERT INTO [dbo].[AcademicInfo]
				(
					[UserId]
					,[GraduationYear]
					,[SchoolType]
					,[SchoolName]
					,[Address1]
					,[Address2]
					,[City]
					,[StateId]
					,[CountryId]
					,[ZipCode]
					,[PhoneNumber]
					,[Counselor]
					,[CounselorPhoneNumber]
					,[CounselorEmail]
					,[GPA]
					,[SATScore]
					,[ACTScore]
					,[Starr]
					,[ClassRank]
					,[Acheivement]
					,[ExtraActivity]
					,[Volunteer]
					,[VisibilityMode]
					,[IsActive]
					,[CreatedBy]
					,[CreatedDate]
					,[UpdatedBy]
					,[UpdatedDate]
					,[DeletedBy]
					,[DeletedDate]
				)
				VALUES
				(
					@UserId
					,@GraduationYear
					,@SchoolType
					,@SchoolName
					,@Address1
					,@Address2
					,@City
					,@StateId
					,@CountryId
					,@ZipCode
					,@PhoneNumber
					,@Counselor
					,@CounselorPhoneNumber
					,@CounselorEmail
					,@GPA
					,@SATScore
					,@ACTScore
					,@Starr
					,@ClassRank
					,@Acheivement
					,@ExtraActivity
					,@Volunteer
					,@VisibilityMode
					,@IsActive
					,@CreatedBy
					,@CreatedDate
					,@UpdatedBy
					,@UpdatedDate
					,@DeletedBy
					,@DeletedDate
				)

				SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@@IDENTITY)
				SET @MsgType='OK'
				SET @MsgText='Data added successfully.'
			END
		ELSE IF (@ActionType = 'UPDATE')
			BEGIN
				UPDATE [dbo].[AcademicInfo]
				SET
					[UserId] = CASE WHEN ISNULL(@UserId,0) = 0 THEN [UserId] ELSE @UserId END
					,[GraduationYear] = @GraduationYear 
					,[SchoolType] = CASE WHEN ISNULL(@SchoolType,'') = '' THEN [SchoolType] ELSE @SchoolType END
					,[SchoolName] = CASE WHEN ISNULL(@SchoolName,'') = '' THEN [SchoolName] ELSE @SchoolName END
					,[Address1] = CASE WHEN ISNULL(@Address1,'') = '' THEN [Address1] ELSE @Address1 END
					,[Address2] = CASE WHEN ISNULL(@Address2,'') = '' THEN [Address2] ELSE @Address2 END
					,[City] = CASE WHEN ISNULL(@City,'') = '' THEN [City] ELSE @City END
					,[StateId] = CASE WHEN ISNULL(@StateId,0) = 0 THEN [StateId] ELSE @StateId END
					,[CountryId] = CASE WHEN ISNULL(@CountryId,0) = 0 THEN [CountryId] ELSE @CountryId END
					,[ZipCode] = CASE WHEN ISNULL(@ZipCode,'') = '' THEN [ZipCode] ELSE @ZipCode END
					,[PhoneNumber] = CASE WHEN ISNULL(@PhoneNumber,'') = '' THEN [PhoneNumber] ELSE @PhoneNumber END
					,[Counselor] = CASE WHEN ISNULL(@Counselor,'') = '' THEN [Counselor] ELSE @Counselor END
					,[CounselorPhoneNumber] = CASE WHEN ISNULL(@CounselorPhoneNumber,'') = '' THEN [CounselorPhoneNumber] ELSE @CounselorPhoneNumber END
					,[CounselorEmail] = CASE WHEN ISNULL(@CounselorEmail,'') = '' THEN [CounselorEmail] ELSE @CounselorEmail END
					,[GPA] = @GPA 
					,[SATScore] = @SATScore 
					,[ACTScore] = @ACTScore 
					,[Starr] = @Starr 
					,[ClassRank] = @ClassRank 
					,[Acheivement] = CASE WHEN ISNULL(@Acheivement,'') = '' THEN [Acheivement] ELSE @Acheivement END
					,[ExtraActivity] = CASE WHEN ISNULL(@ExtraActivity,'') = '' THEN [ExtraActivity] ELSE @ExtraActivity END
					,[Volunteer] = CASE WHEN ISNULL(@Volunteer,'') = '' THEN [Volunteer] ELSE @Volunteer END
					,[VisibilityMode] = CASE WHEN ISNULL(@VisibilityMode,0) = 0 THEN [VisibilityMode] ELSE @VisibilityMode END
					,[IsActive] = CASE WHEN ISNULL(@IsActive,1) = 1 THEN [IsActive] ELSE @IsActive END
					,[CreatedBy] = CASE WHEN ISNULL(@CreatedBy,0) = 0 THEN [CreatedBy] ELSE @CreatedBy END
					,[CreatedDate] = CASE WHEN ISNULL(@CreatedDate,'') = '' THEN [CreatedDate] ELSE @CreatedDate END
					,[UpdatedBy] = CASE WHEN ISNULL(@UpdatedBy,0) = 0 THEN [UpdatedBy] ELSE @UpdatedBy END
					,[UpdatedDate] = CASE WHEN ISNULL(@UpdatedDate,'') = '' THEN [UpdatedDate] ELSE @UpdatedDate END
					,[DeletedBy] = CASE WHEN ISNULL(@DeletedBy,0) = 0 THEN [DeletedBy] ELSE @DeletedBy END
					,[DeletedDate] = CASE WHEN ISNULL(@DeletedDate,'') = '' THEN [DeletedDate] ELSE @DeletedDate END
				WHERE AcademicInfoId = @AcademicInfoId


				SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@AcademicInfoId)
				SET @MsgType='OK'
				SET @MsgText='Data edited successfully.'
			END
	END
ELSE
	BEGIN
		UPDATE [dbo].[AcademicInfo]
		SET 
			[IsActive] = 0
			,[DeletedDate] = @DeletedDate
		WHERE AcademicInfoId = @AcademicInfoId
		SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@AcademicInfoId)
		SET @MsgType='OK'
		SET @MsgText='Data deleted successfully.'
	END
END





