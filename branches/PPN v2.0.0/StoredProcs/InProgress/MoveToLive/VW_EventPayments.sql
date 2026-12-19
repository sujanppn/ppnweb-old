--========= 05-Apr-2019 ======== view of EventPayment with payment Status lookup
ALTER VIEW VW_EventPayment AS 
SELECT EP.EventPaymentId, EP.EventMetaId, EP.EventFee, EP.PaidDate, EP.PaidBy, EP.Remarks,EP.PaymentMethodSystemName,EP.BillingAddressId, EP.PaymentGUID
,EP.TransactionFee, EP.CreditCardFee, EP.CheckOutPrice, EP.NetPayAmt, EP.OrgCommission,EP.CreditCardFeesByInvitee, EP.TransactionFeesByInvitee, EP.ChequeNumber
,EP.DiscountAmount, EP.IsGroupPayment, EP.IsSettled, EP.ReverseId, EP.IsReversed, EP.ReverseRemarks,EP.CreatedBy, EP.PaymentTries, EP.ErrorRemarks
,PS.PaymentStatusName, PS.LookupName,EP.CardType, EP.AuthorizationTransactionCode
FROM EventPayment ep
inner join
	PaymentStatus PS
	ON EP.PaymentStatusId = PS.PaymentStatusId