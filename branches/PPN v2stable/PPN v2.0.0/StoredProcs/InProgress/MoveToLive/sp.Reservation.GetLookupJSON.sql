/****** Object:  StoredProcedure [dbo].[sp.Reservation.GetLookupJSON]    Script Date: 6/22/2017 4:29:58 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		Suraj Raj Shrestha
-- Create date: <Create Date,,>
-- Description:	Lookup for Reservation
-- =============================================
ALTER PROCEDURE [dbo].[sp.Reservation.GetLookupJSON]
( 
	   @LookupForCSV VARCHAR(500) = 'ALL',
        @LookupJSON   VARCHAR(MAX) OUTPUT
)
AS
     BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.
         SET NOCOUNT ON;

         SET @LookupForCSV = UPPER(RTRIM(@LookupForCSV));
	    SET @LookupJSON = '';

	    -- SELECTING INPUT PARAMTER FOR SEARCH
         SELECT 
		  items
         INTO #LookupList
         FROM [dbo].[SplitBy](@LookupForCSV, ',');	

         -- CHECKING FOR INPUT PARAMETER 'STATIONTYPE'
         IF EXISTS(SELECT 1 FROM #LookupList WHERE items IN('STATIONTYPE', 'ALL')) AND 
		  EXISTS(SELECT 1 FROM [dbo].[StationType] WITH (NOLOCK) WHERE IsActive = 1)
             BEGIN
			
                 -- Fill for Season List
                 SET @LookupJSON += '"STATIONTYPE" : ['

                 SELECT 
				@LookupJSON += ISNULL(SUBSTRING(
                        (SELECT ','
								+ '{"Id":' + CAST(StationTypeId AS VARCHAR(10)) +','
								+ '"Value":' + '"' + StationTypeName + '",'
								+ '"LookupName":' + '"' + LookupName +'" }'
					   FROM [dbo].[StationType] WITH (NOLOCK)
                            WHERE IsActive = 1
					   ORDER BY [StationTypeId] 
					   FOR XML PATH(''), ROOT('MyString'), TYPE
                        ).value('/MyString[1]', 'varchar(max)'), 2, 200000), '');
                 SET @LookupJSON+=']';
             END;
		  PRINT @LookupJSON;

		  -- CHECKING FOR INPUT PARAMETER 'RESERVATIONTYPE'
	    IF EXISTS (SELECT 1 FROM #LookupList WHERE items IN ('RESERVATIONTYPE','ALL')) AND
		    EXISTS (SELECT 1 FROM [dbo].[ReservationType] WITH(NOLOCK) WHERE  IsActive = 1)
			 BEGIN
		-- Fill for ReservationType
		SET @LookupJSON += ', "RESERVATIONTYPE" : ['
		
		SELECT 		
		@LookupJSON  +=  ISNULL(SUBSTRING(
			(SELECT ',' 
						+ '{"Id":' +  CAST( ReservationTypeId AS VARCHAR(4)) +',' 
						+ '"Value":' + '"' + ISNULL(ReservationTypeName,'') +  '",'
						+ '"Lookupname":' + '"' + Lookupname + '" }'
			FROM [dbo].[ReservationType] WITH(NOLOCK)
			WHERE  IsActive = 1
			ORDER BY [ReservationTypeId]
			FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),2,200000),'');
		
		SET @LookupJSON += ']';
	END ;  	-- RESERVATIONTYPE END IF
         
	   -- CHECKING FOR INPUT PARAMETER 'LOCATION'
	    IF EXISTS (SELECT 1 FROM #LookupList WHERE items IN ('LOCATION','ALL')) AND
		    EXISTS (SELECT 1 FROM [dbo].[Location] WITH(NOLOCK) WHERE  DeletedDate IS NULL)
			 BEGIN
		-- Fill for Location
		SET @LookupJSON += ', "LOCATION" : ['
		
		SELECT 		
		@LookupJSON  +=  ISNULL(SUBSTRING(
			(SELECT ',' 
						+ '{"Id":' +  CAST( LocationId AS VARCHAR(4)) +',' 
						+ '"Value":' + '"' + ISNULL(LocationName,'') +  '",'
						+ '"CountryId":' + '"' + CAST( CountryId as varchar) + '" }'
			FROM [dbo].[Location] WITH(NOLOCK)
			WHERE DeletedDate IS NULL 
			ORDER BY [LocationName]
			FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),2,200000),'');
		
		SET @LookupJSON += ']';
	END ;  	-- LOCATION END IF
	    
	    -- NEED TO MODIFY
	    -- CHECKING FOR INPUT PARAMETER 'STATIONSTATUS'
	    IF EXISTS(SELECT 1 FROM #LookupList WHERE items IN('STATIONSTATUS', 'ALL'))
             BEGIN
			
                 -- Fill for StationStatus List
                 SET @LookupJSON += ', "RESERVATIONSTATUS" : ['

                 SELECT 
				@LookupJSON += ISNULL(SUBSTRING(
                        (SELECT ','
								+ '{"Id":' + CAST(ReservationId AS VARCHAR(10)) +','
								+ '"Value":' + '"' + [Status] + '",'
								+ '"ColorCode":' + '"' +  ColorCode +'" }'
					   FROM [dbo].[udf.GetReservationStatus]()
					   FOR XML PATH(''), ROOT('MyString'), TYPE
                        ).value('/MyString[1]', 'varchar(max)'), 2, 200000), '');
                 SET @LookupJSON+=']';
             END;
	    
	    IF SUBSTRING(@LookupJSON, 1, 1) = ','
             BEGIN
                 SET @LookupJSON = STUFF(@LookupJSON, 1, 1, '');
             END;
         SET @LookupJSON = '{' + @LookupJSON + '}';
     END