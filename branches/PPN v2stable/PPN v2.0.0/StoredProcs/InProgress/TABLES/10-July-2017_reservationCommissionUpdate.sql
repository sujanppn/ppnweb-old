Update RP
SET OrgCommission =  [dbo].[fn.OrgComission.Get](rp.CheckOutPrice, r.OrganizationId)
from ReservationPayment as rp 
INNER JOIN Reservation as r on r.ReservationId = rp.ReservationId