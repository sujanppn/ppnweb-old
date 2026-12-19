--========= 04-Feb-2019 ======
CREATE VIEW VW_LastTakeHHSummary AS 
WITH CTE AS
(
	SELECT 
		--ROW_NUMBER() OVER (PARTITION BY HH.EventMetaId, HH.UserId, HH.ReTakeId ORDER BY ISNULL(HH.ReTakeId,0)) AS RowNumber
		HH.EventMetaId, HH.UserId, HH.HitterRound, HH.ReTakeId,
		SUM(HH.Score) AS RoundTotal, Max(HH.Score) AS RoundHigh, Min(HH.Score) AS RoundLow, (Max(HH.Score) - Min(HH.Score)) AS RoundHH
	FROM
		HitterHandicap HH
	GROUP BY 
		HH.EventMetaId, HH.UserId, HH.HitterRound, HH.ReTakeId
),
CTEFinal as(
SELECT 
	ROW_NUMBER() OVER (PARTITION BY CTE.EventMetaId, CTE.UserId ORDER BY ISNULL(CTE.ReTakeId,0)) AS RowNumber,
	CTE.EventMetaId, CTE.UserId,CTE.ReTakeId
	,SUM(RoundTotal) AS TotalVelo
	,CAST(AVG(CAST(RoundHH AS FLOAT)) AS NUMERIC(12,2)) AS OverAllHH
FROM 
	CTE
GROUP BY CTE.EventMetaId, CTE.UserId,CTE.ReTakeId
)
select EventMetaId, UserId, ReTakeId,TotalVelo, OverAllHH  
FROM
	CTEFinal
WHERE 
	RowNUmber = 1 	