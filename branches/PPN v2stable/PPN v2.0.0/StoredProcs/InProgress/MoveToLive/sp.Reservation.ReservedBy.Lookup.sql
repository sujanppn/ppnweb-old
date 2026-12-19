-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
/*

    Test: 
    EXEC [dbo].[sp.Reservation.ReservedBy.Lookup] 98, 'abc'
*/

-- =============================================
ALTER PROCEDURE [dbo].[sp.Reservation.ReservedBy.Lookup] @OrganizationId INT          = NULL,
                                                         @SearchText     VARCHAR(100) = NULL
AS
         BEGIN
      -- SET NOCOUNT ON added to prevent extra result sets from
      -- interfering with SELECT statements.
             SET NOCOUNT ON;
             SELECT DISTINCT
                    ReservedBy
             INTO #Tmp_ReservedBy
             FROM Reservation
             WHERE OrganizationId = @OrganizationId;
             SELECT u.UserId,
                    U.FullName AS Username
             --Concat(u.FirstName, ' ', u.Lastname) AS Username
             FROM VW_UserProfile AS u
                  INNER JOIN #Tmp_ReservedBy tr ON u.UserId = tr.ReservedBy
             WHERE u.EmailVerified = 1
                   AND (u.FullName LIKE '%'+@SearchText+'%'
                        OR ISNULL(@SearchText, '') = '');
         END;
  