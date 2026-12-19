update 
k
SET K.OwnerOrganizationId = p.OrganizationId
FROM Kpm k
inner join
    PBActivity p
    ON k.KpmOf = p.PBActivityId
WHERE 
    K.KpmTypeId IN (1,2)
    and P.SecurityType = 'OR'