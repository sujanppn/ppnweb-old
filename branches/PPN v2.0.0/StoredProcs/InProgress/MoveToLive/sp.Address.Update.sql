
/*
Created by: Prashant
Created on: 2/2/2015
DESC: UPDATE DATA TO TABLE [dbo].[Address]

*/


/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.Address.Update]
(
	@ActionType			VARCHAR(10)
	,@AddressId			INT = 0
	,@UserId			INT = 0
	,@OrganizationId	INT = 0
	,@AddressOf			VARCHAR(100) = NULL
	,@AddressType		INT = NULL
	,@Address1			VARCHAR(300) = NULL
	,@Address2			VARCHAR(300) = NULL
	,@City				VARCHAR(100) = NULL
	,@StateId			INT  = 0
	,@CountryId			INT = 0
	,@ZipCode			VARCHAR(10) = NULL
	,@PhoneNumber		VARCHAR(20) = NULL
	,@Email				VARCHAR(300) = NULL
	,@FirstName			VARCHAR(100) = NULL
	,@LastName			VARCHAR(100) = NULL
	,@IsActive			BIT = NULL
	,@CreatedDate		DATETIME = NULL
	,@UpdatedDate		DATETIME = NULL
	,@DeletedDate		DATETIME = NULL
	,@ApartmentSuite	VARCHAR(60) = NULL
	,@CreatedBy			INT = NULL
	,@UpdatedBy			INT = NULL
	,@ReturnPrimaryID	VARCHAR(25) =	NULL OUTPUT
	,@MsgType			VARCHAR(10) =	NULL OUTPUT
	,@MsgText			VARCHAR(100) =	NULL OUTPUT
)
AS 
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	SET @ReturnPrimaryID = ''
	
	IF (
		@ActionType <> 'ADD' 
		AND NOT EXISTS (SELECT 1 FROM [dbo].[Address] WHERE [AddressId] = @AddressId)
	)
	BEGIN


		SET @ReturnPrimaryID = ''
		SET @MsgType='ERROR'
		SET @MsgText='Record does not exist.'
		RETURN
	END


IF (@ActionType <> 'DELETE')
	BEGIN
		IF (@ActionType = 'ADD')
		BEGIN
			BEGIN TRY
				INSERT INTO [dbo].[Address]
				(
					[UserId]
					,[OrganizationId]
					,[AddressOf]
					,[AddressType]
					,[Address1]
					,[Address2]
					,[City]
					,[StateId]
					,[CountryId]
					,[ZipCode]
					--,[PhoneNumber]
					,[IsActive]
					,[CreatedDate]
					,[ApartmentSuite]
					,FirstName
					,LastName
					,PhoneNumber
					,Email
					,[CreatedBy]
				)
				VALUES
				(
					@UserId
					,@OrganizationId
					,@AddressOf
					,@AddressType
					,@Address1
					,@Address2
					,@City
					,@StateId
					,@CountryId
					,@ZipCode
					--,@PhoneNumber
					,@IsActive
					,@CreatedDate
					,@ApartmentSuite
					,@FirstName
					,@LastName
					,@PhoneNumber
					,@Email
					,@CreatedBy
				)
				SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@@IDENTITY)
				SET @MsgType='OK'
				SET @MsgText='Data added successfully.'
			END TRY
			BEGIN CATCH
				SET @MsgType='ERROR'
				SET @MsgText='Error in inserting address.'
			END CATCH
		END
		ELSE IF (@ActionType = 'UPDATE')
		BEGIN
			BEGIN TRY
				UPDATE [dbo].[Address]
				SET 
					[UserId] = @UserId
					,[OrganizationId] = @OrganizationId
					,[AddressOf] = CASE WHEN ISNULL(@AddressOf,'') = '' THEN [AddressOf] ELSE @AddressOf END
					,[AddressType] = CASE WHEN ISNULL(@AddressType,0) = 0 THEN [AddressType] ELSE @AddressType END
					,[Address1] = @Address1
					,[Address2] = @Address2
					,[City] = @City
					,[StateId] = @StateId
					,[CountryId] = @CountryId
					,[ZipCode] = @ZipCode
					--,[PhoneNumber] = @PhoneNumber
					,[IsActive] = @IsActive
					,[UpdatedDate] = @UpdatedDate
					,[ApartmentSuite] = @ApartmentSuite
					,FirstName = @FirstName
					,LastName = @LastName
					,PhoneNumber = @PhoneNumber
					,Email = @Email
					,[UpdatedBy] = @UpdatedBy
				WHERE AddressId = @AddressId
				
				SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@AddressId)
				SET @MsgType='OK'
				SET @MsgText='Data edited successfully.'
			END TRY
			BEGIN CATCH
				SET @MsgType='ERROR'
				SET @MsgText='Error in updating address.'
			END CATCH
		END
			
	END
ELSE
	BEGIN
		
		UPDATE [dbo].[Address]
		SET 
			[IsActive] = 0
			,[DeletedDate] = @DeletedDate
		WHERE AddressId = @AddressId

		SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@AddressId)
		SET @MsgType='OK'
		SET @MsgText='Data deleted successfully.'
	END







