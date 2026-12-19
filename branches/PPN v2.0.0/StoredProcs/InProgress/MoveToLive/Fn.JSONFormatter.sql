ALTER FUNCTION [dbo].[Fn.JSONFormatter] 
(@value varchar(max))

RETURNS varchar(max)
WITH SCHEMABINDING AS
BEGIN
  DECLARE @RetunValue varchar(max) ;
	Set @RetunValue= REPLACE( REPLACE(@value, '\', '\\'),'"','\"');
	
	--SET @RetunValue= REPLACE(@RetunValue,'''','\''');
	SET @RetunValue= REPLACE(@RetunValue,char(10),'\n');
	
  RETURN @RetunValue ;
END;
