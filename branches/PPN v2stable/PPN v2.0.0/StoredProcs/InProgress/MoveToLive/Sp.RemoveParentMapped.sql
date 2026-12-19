-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
ALTER PROCEDURE [dbo].[Sp.RemoveParentMapped]
(
 @EmailId          VARCHAR(400)       = NULL,
 @RequestingUserId      INT =NULL,
 @MsgType                VARCHAR(10)    = NULL OUTPUT,
 @MsgText                VARCHAR(200)   = NULL OUTPUT
 
)
AS
         BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
             SET NOCOUNT ON;
             BEGIN TRY
                 BEGIN

				 Declare @UserId int 

				 SET  @UserId=(select UserId from UserInfo where UserEmail=@EmailId)

					if(@UserId>0)
					 BEGIN


					BEGIN TRY  
						DELETE From ParentToPlayerRequest where UserEmail=@EmailId and RequestedBy=@RequestingUserId;
					END TRY  
					BEGIN CATCH  
     
					END CATCH  

					BEGIN TRY  
						DELETE From ParentPlayerMap where ParentUserId=@UserId;
					END TRY  
					BEGIN CATCH  
     
					END CATCH 

					 END;

                 END;
                
                 SET @MsgType = 'OK';
                 SET @MsgText = '';
             END TRY
             BEGIN CATCH
                
                 SET @MsgType = 'ERROR';
                 SET @MsgText = 'Unable to Remove Mapped Parent.';
             END CATCH;
         END;




	--select * from ParentPlayerMap where PlayerUserId=335

--select * from ParentToPlayerRequest where RequestedBy=335

		 --delete from ParentToPlayerRequest where RequestedBy=335

		 --delete from ParentPlayerMap where PlayerUserId=335

		--select * from FamilyInfo where UserId=335

		--delete from FamilyInfo where UserId=335  


		--DELETE From ParentToPlayerRequest where UserEmail='hari@gmail.com' and RequestedBy=335;
	



