/*
Created by:      Prashant
Created Date:    3/31/2015
Desc:            Update Data to [dbo].[OrgSponsor] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[sp.OrgSponsor.Update]
@ActionType  = 'ADD'
,@OrgSponsorId = 0
,@OrganizationId = 1060
,@SponsorName = 'MyName'
,@Address = 'My address'
,@PhoneNumber = '9805343434'
,@Email = 'test'
,@IsActive = 1
,@CreatedBy = 43
,@CreatedDate = '2015-04-17'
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
Updated By: Vivek Shrestha
Change Log Date: 4/16/2015
Desc: Added insert columns PhoneNumber and Email
Change Log Date: 4/22/2015
Desc: Added insert columns ContactPerson varchar(100) and FundAmount DECIMAL(19,4)

*/

ALTER PROCEDURE [dbo].[sp.OrgSponsor.Update]
(
	@ActionType VARCHAR(10)
	,@OrgSponsorId INT = 0
	,@OrganizationId INT = 0
	,@SeasonTeamId INT = 0
	,@SponsorName VARCHAR(100) = ''
	,@Address VARCHAR(200) = ''
	,@PhoneNumber VARCHAR(20) = NULL
	,@Email VARCHAR(300) = NULL
	,@ContactPerson VARCHAR(20) = NULL
	,@FundAmount NUMERIC(19,4) = NULL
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
	AND NOT EXISTS (SELECT 1 FROM [dbo].[OrgSponsor] WHERE [OrgSponsorId] = @OrgSponsorId)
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
				INSERT INTO [dbo].[OrgSponsor]
				(
					--[OrgSponsorId]
					[OrganizationId]
					,[SeasonTeamId]
					,[SponsorName]
					,[Address]
					,[PhoneNumber]
					,[Email]
					,[ContactPerson]
					,[FundAmount]
					,[IsActive]
					,[CreatedBy]
					,[CreatedDate]
				)
				VALUES
				(
					--@OrgSponsorId
					@OrganizationId
					,@SeasonTeamId
					,@SponsorName
					,@Address
					,@PhoneNumber
					,@Email
					,@ContactPerson
					,@FundAmount
					,@IsActive
					,@CreatedBy
					,@CreatedDate
				)

				SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@@IDENTITY)
				SET @MsgType='OK'
				SET @MsgText='Data added successfully.'
			END
		ELSE IF (@ActionType = 'UPDATE')
			BEGIN
				UPDATE [dbo].[OrgSponsor]
				SET
				--	[OrgSponsorId] = CASE WHEN ISNULL(@OrgSponsorId,0) = 0 THEN [OrgSponsorId] ELSE @OrgSponsorId END
					[OrganizationId] = CASE WHEN ISNULL(@OrganizationId,0) = 0 THEN [OrganizationId] ELSE @OrganizationId END
					,[SeasonTeamId] = CASE WHEN ISNULL(@SeasonTeamId,0) = 0 THEN [SeasonTeamId] ELSE @SeasonTeamId END
					,[SponsorName] = CASE WHEN ISNULL(@SponsorName,'') = '' THEN [SponsorName] ELSE @SponsorName END
					,[Address] = CASE WHEN ISNULL(@Address,'') = '' THEN [Address] ELSE @Address END
					,[PhoneNumber] = CASE WHEN ISNULL(@PhoneNumber,'') = '' THEN [PhoneNumber] ELSE @PhoneNumber END
					,[Email] = CASE WHEN ISNULL(@Email,'') = '' THEN [Email] ELSE @Email END
					,[ContactPerson] = CASE WHEN ISNULL(@ContactPerson,'') = '' THEN [ContactPerson] ELSE @ContactPerson END
					,[FundAmount] = CASE WHEN ISNULL(@FundAmount,0) = 0 THEN [FundAmount] ELSE @FundAmount END
					,[IsActive] = CASE WHEN ISNULL(@IsActive,1) = 1 THEN [IsActive] ELSE @IsActive END
					,[CreatedBy] = CASE WHEN ISNULL(@CreatedBy,0) = 0 THEN [CreatedBy] ELSE @CreatedBy END
					,[CreatedDate] = CASE WHEN ISNULL(@CreatedDate,'') = '' THEN [CreatedDate] ELSE @CreatedDate END
					,[UpdatedBy] = CASE WHEN ISNULL(@UpdatedBy,0) = 0 THEN [UpdatedBy] ELSE @UpdatedBy END
					,[UpdatedDate] = CASE WHEN ISNULL(@UpdatedDate,'') = '' THEN [UpdatedDate] ELSE @UpdatedDate END
					,[DeletedBy] = CASE WHEN ISNULL(@DeletedBy,0) = 0 THEN [DeletedBy] ELSE @DeletedBy END
					,[DeletedDate] = CASE WHEN ISNULL(@DeletedDate,'') = '' THEN [DeletedDate] ELSE @DeletedDate END
				WHERE OrgSponsorId = @OrgSponsorId


				SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@OrgSponsorId)
				SET @MsgType='OK'
				SET @MsgText='Data edited successfully.'
			END
	END
ELSE
	BEGIN
		UPDATE [dbo].[OrgSponsor]
		SET 
			[IsActive] = 0
			,[DeletedDate] = @DeletedDate
		WHERE OrgSponsorId = @OrgSponsorId
		SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@OrgSponsorId)
		SET @MsgType='OK'
		SET @MsgText='Data deleted successfully.'
	END
END




