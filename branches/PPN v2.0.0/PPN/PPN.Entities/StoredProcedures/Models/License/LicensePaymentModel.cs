using System;
using System.Collections.Generic;
using System.Data;
using CodeFirstStoredProcs;
using PPN.Entities.StoredProcedures.Models.Lookup;

namespace PPN.Entities.StoredProcedures.Models.License
{
    public class PPNBillInvoiceGetInputModel
    {

        [StoredProcAttributes.Name("ToDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? ToDate { get; set; }

        [StoredProcAttributes.Name("FromDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? FromDate { get; set; }

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? UserId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("Field")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Field { get; set; }

        [StoredProcAttributes.Name("Dir")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Dir { get; set; }

        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PageNumber { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PageSize { get; set; }


        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? ShowAll { get; set; }
    }

    public class PPNBillInvoiceModel
    {

        public int? InvoiceNumber { get; set; }
        public DateTime? InvoiceDate { get; set; }
        public string BillType { get; set; }
        public int? OrganizationId { get; set; }
        public int? UserId { get; set; }
        public decimal? TotalAmount { get; set; }
        public int? BillBy { get; set; }
        public string BillByFullName { get; set; }
        public DateTime? PaidDate { get; set; }
        public string Remarks { get; set; }
        public DateTime? DueDate { get; set; }
        public string LicenseTypeName { get; set; }
        public string LicenseSubTypeName { get; set; }
        public string BillOf { get; set; }
        public string BillState { get; set; }

    }

    public class PPNBillInvoicePagination : PaginationModel
    {
        public List<PPNBillInvoiceModel> Invoice { get; set; }
    }

    public class PPNBillInvoiceDetailModel
    {
        public string ItemName { get; set; }
        public int? Quantity { get; set; }
        public decimal? Rate { get; set; }
        public int? TotalMonth { get; set; }
        public decimal? TotalAmt { get; set; }

    }


    public class BillPaymentGetInputModel
    {
        [StoredProcAttributes.Name("ToDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? ToDate { get; set; }

        [StoredProcAttributes.Name("FromDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? FromDate { get; set; }

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? UserId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("Field")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Field { get; set; }

        [StoredProcAttributes.Name("Dir")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Dir { get; set; }

        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PageNumber { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PageSize { get; set; }


        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? ShowAll { get; set; }
    }

    public class BillPaymentModel
    {
        public int? BillPaymentId { get; set; }
        public int? OrganizationId { get; set; }
        public int? UserId { get; set; }
        public decimal? TotalAmount { get; set; }
        public DateTime? PaidDate { get; set; }
        public string PaidByFullName { get; set; }
        public string Remarks { get; set; }
        public int? PaymentStatusId { get; set; }
        public string PaymentStatusName { get; set; }
        public string PaymentMethod { get; set; }
        public string CardType { get; set; }
        public string AuthorizationCode { get; set; }
        public string BillingAddress { get; set; }
        public Guid PaymentGUID { get; set; }
        public string MaskedCreditCardNumber { get; set; }
        public string AuthorizationTransactionCode { get; set; }


    }

    public class BillPaymentPagination : PaginationModel
    {
        public List<BillPaymentModel> BillPayment { get; set; }
    }

    public class BillPaymentDetailModel
    {
        public string PayFor { get; set; }
        public int? DetailId { get; set; }
        public int? BillId { get; set; }
        public decimal? PaidAmount { get; set; }
        public string Remarks { get; set; }
        public string BillType { get; set; }
        public DateTime? BillEffectiveFromDate { get; set; }
        public DateTime? BillEffectiveToDate { get; set; }
        public DateTime? BillDate { get; set; }
        public string BillOf { get; set; }
    }

    public class BillPaymentCardDetailModel
    {
        public string CreditCardNumber { get; set; }
        public string CreditCardExpireYear { get; set; }
        public string CreditCardExpireMonth { get; set; }
        public string CreditCardCvv2 { get; set; }
        public string FirstName { get; set; }
        public string LastName { get; set; }
        public string Email { get; set; }
        public string City { get; set; }
        public string Address1 { get; set; }
        public string ZipPostalCode { get; set; }
        public string Company { get; set; }
        public string Country { get; set; }
        public string CountryTwoLetterIsoCode { get; set; }
        public string StateProvince { get; set; }
        public string StateProvinceAbbreviation { get; set; }
        public string OrderGuid { get; set; }
        public decimal TotalAmount { get; set; }
        public string CaptureTransactionId { get; set; }
        public string AuthorizationTransactionCode { get; set; }
        public string MaskedCreditCardNumber { get; set; }
        public decimal? RefundedAmount { get; set; }
        public int PaymentStatusId { get; set; }
        public string Title { get; set;}
        public int? OrganizationId { get; set; }
        public string OrganizationName { get; set; }
        public bool? IsSettled { get; set; }
    }
    public class OrgLicensePaymentInput
    {
        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("OrgLicensePaymentId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrgLicensePaymentId { get; set; }

        [StoredProcAttributes.Name("OrgLicenseBillIds")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string OrgLicenseBillIds { get; set; }

        [StoredProcAttributes.Name("BillTotal")]
        [StoredProcAttributes.ParameterType(SqlDbType.Money)]
        public decimal? BillTotal { get; set; }

        [StoredProcAttributes.Name("PaidDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? PaidDate { get; set; }

        [StoredProcAttributes.Name("PaidBy")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PaidBy { get; set; }

        [StoredProcAttributes.Name("Remarks")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Remarks { get; set; }

        [StoredProcAttributes.Name("PaymentStatusId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PaymentStatusId { get; set; }

        [StoredProcAttributes.Name("PaymentMethodSystemName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string PaymentMethodSystemName { get; set; }

        [StoredProcAttributes.Name("BillingAddressId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? BillingAddressId { get; set; }


        [StoredProcAttributes.Name("VatNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string VatNumber { get; set; }

        [StoredProcAttributes.Name("VatBillNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string VatBillNumber { get; set; }

        [StoredProcAttributes.Name("TaxAmount")]
        [StoredProcAttributes.ParameterType(SqlDbType.Money)]
        public double? TaxAmount { get; set; }

        [StoredProcAttributes.Name("DiscountAmt")]
        [StoredProcAttributes.ParameterType(SqlDbType.Money)]
        public double? DiscountAmt { get; set; }

        [StoredProcAttributes.Name("CardType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardType { get; set; }

        [StoredProcAttributes.Name("CardName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardName { get; set; }

        [StoredProcAttributes.Name("CardNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardNumber { get; set; }

        [StoredProcAttributes.Name("MaskedCreditCardNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string MaskedCreditCardNumber { get; set; }

        [StoredProcAttributes.Name("CardCvv2")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardCvv2 { get; set; }

        [StoredProcAttributes.Name("CardExpirationMonth")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardExpirationMonth { get; set; }

        [StoredProcAttributes.Name("CardExpirationYear")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardExpirationYear { get; set; }

        [StoredProcAttributes.Name("AuthorizationTransactionId")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string AuthorizationTransactionId { get; set; }

        [StoredProcAttributes.Name("AuthorizationTransactionCode")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string AuthorizationTransactionCode { get; set; }

        [StoredProcAttributes.Name("AuthorizationTransactionResult")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string AuthorizationTransactionResult { get; set; }

        [StoredProcAttributes.Name("CaptureTransactionId")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CaptureTransactionId { get; set; }

        [StoredProcAttributes.Name("CaptureTransactionResult")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CaptureTransactionResult { get; set; }

        [StoredProcAttributes.Name("PaymentGUID")]
        [StoredProcAttributes.ParameterType(SqlDbType.UniqueIdentifier)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(60)]
        public Guid? PaymentGUID { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryID")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
        public string ReturnPrimaryID { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(512)]
        public string MsgText { get; set; }

    }
    public class LicensePayementUpdateInput
    {
        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("LicensePaymentId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int LicensePaymentId { get; set; }

        [StoredProcAttributes.Name("OrgLicenseBillId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrgLicenseBillId { get; set; }

        [StoredProcAttributes.Name("OrgLicenseExceedBillId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrgLicenseExceedBillId { get; set; }

        [StoredProcAttributes.Name("PlayerLicenseBillId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PlayerLicenseBillId { get; set; }

        [StoredProcAttributes.Name("PaidAmt")]
        [StoredProcAttributes.ParameterType(SqlDbType.Money)]
        public double PaidAmt { get; set; }

        [StoredProcAttributes.Name("PaidDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime PaidDate { get; set; }

        [StoredProcAttributes.Name("PaidBy")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PaidBy { get; set; }

        [StoredProcAttributes.Name("Remarks")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Remarks { get; set; }

        [StoredProcAttributes.Name("PaymentStatus")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string PaymentStatus { get; set; }

        [StoredProcAttributes.Name("PaymentMethodSystemName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string PaymentMethodSystemName { get; set; }

        [StoredProcAttributes.Name("BillingAddressId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int BillingAddressId { get; set; }

        [StoredProcAttributes.Name("VatNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string VatNumber { get; set; }

        [StoredProcAttributes.Name("VatBillNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string VatBillNumber { get; set; }

        [StoredProcAttributes.Name("VatAmount")]
        [StoredProcAttributes.ParameterType(SqlDbType.Money)]
        public double VatAmount { get; set; }

        [StoredProcAttributes.Name("DiscountAmt")]
        [StoredProcAttributes.ParameterType(SqlDbType.Money)]
        public double DiscountAmt { get; set; }

        [StoredProcAttributes.Name("CardType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardType { get; set; }

        [StoredProcAttributes.Name("CardName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardName { get; set; }

        [StoredProcAttributes.Name("CardNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardNumber { get; set; }

        [StoredProcAttributes.Name("MaskedCreditCardNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string MaskedCreditCardNumber { get; set; }

        [StoredProcAttributes.Name("CardCvv2")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardCvv2 { get; set; }

        [StoredProcAttributes.Name("CardExpirationMonth")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardExpirationMonth { get; set; }

        [StoredProcAttributes.Name("CardExpirationYear")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardExpirationYear { get; set; }

        [StoredProcAttributes.Name("AuthorizationTransactionId")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string AuthorizationTransactionId { get; set; }

        [StoredProcAttributes.Name("AuthorizationTransactionCode")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string AuthorizationTransactionCode { get; set; }

        [StoredProcAttributes.Name("AuthorizationTransactionResult")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string AuthorizationTransactionResult { get; set; }

        [StoredProcAttributes.Name("CaptureTransactionId")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CaptureTransactionId { get; set; }

        [StoredProcAttributes.Name("CaptureTransactionResult")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CaptureTransactionResult { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryID")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        public string ReturnPrimaryID { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        public string MsgText { get; set; }

    }

    public class OrgLicenseUpdateOnPaymentFailureInput
    {
        [StoredProcAttributes.Name("OrgLicenseBillId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrgLicenseBillId { get; set; }


        [StoredProcAttributes.Name("OrgLicensePaymentId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrgLicensePaymentId { get; set; }


        [StoredProcAttributes.Name("IsPaymentsuccess")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool IsPaymentsuccess { get; set; }


        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(512)]
        public string MsgText { get; set; }
    }

    public class EventPaymentInput
    {

        [StoredProcAttributes.Name("EventPaymentId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? EventPaymentId { get; set; }

        [StoredProcAttributes.Name("EventMetaId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public Int64 EventMetaId { get; set; }

        [StoredProcAttributes.Name("EventFee")]
        [StoredProcAttributes.ParameterType(SqlDbType.Money)]
        public decimal? EventFee { get; set; }

        [StoredProcAttributes.Name("PaidDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? PaidDate { get; set; }

        [StoredProcAttributes.Name("PaidBy")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PaidBy { get; set; }


        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? RequestingUserId { get; set; }

        [StoredProcAttributes.Name("Remarks")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Remarks { get; set; }

        [StoredProcAttributes.Name("PaymentStatusId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PaymentStatusId { get; set; }

        [StoredProcAttributes.Name("PaymentMethodSystemName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string PaymentMethodSystemName { get; set; }
        
        [StoredProcAttributes.Name("VatNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string VatNumber { get; set; }

        [StoredProcAttributes.Name("VatBillNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string VatBillNumber { get; set; }

        [StoredProcAttributes.Name("VatAmount")]
        [StoredProcAttributes.ParameterType(SqlDbType.Money)]
        public decimal? VatAmount { get; set; }


        [StoredProcAttributes.Name("ChequeAmount")]
        [StoredProcAttributes.ParameterType(SqlDbType.Money)]
        public decimal? ChequeAmount { get; set; }


        [StoredProcAttributes.Name("DiscountAmt")]
        [StoredProcAttributes.ParameterType(SqlDbType.Money)]
        public decimal? DiscountAmt { get; set; }

        [StoredProcAttributes.Name("CardType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardType { get; set; }

        [StoredProcAttributes.Name("CardName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardName { get; set; }

        [StoredProcAttributes.Name("CardNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardNumber { get; set; }

        [StoredProcAttributes.Name("MaskedCreditCardNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string MaskedCreditCardNumber { get; set; }

        [StoredProcAttributes.Name("CardCvv2")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardCvv2 { get; set; }

        [StoredProcAttributes.Name("CardExpirationMonth")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardExpirationMonth { get; set; }

        [StoredProcAttributes.Name("CardExpirationYear")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardExpirationYear { get; set; }

        [StoredProcAttributes.Name("AuthorizationTransactionId")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string AuthorizationTransactionId { get; set; }

        [StoredProcAttributes.Name("AuthorizationTransactionCode")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string AuthorizationTransactionCode { get; set; }

        [StoredProcAttributes.Name("AuthorizationTransactionResult")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string AuthorizationTransactionResult { get; set; }

        [StoredProcAttributes.Name("CaptureTransactionId")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CaptureTransactionId { get; set; }

        [StoredProcAttributes.Name("BillingAddressId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? BillingAddressId { get; set; }
        
        [StoredProcAttributes.Name("CaptureTransactionResult")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CaptureTransactionResult { get; set; }

        [StoredProcAttributes.Name("ChequeNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ChequeNumber { get; set; }

        [StoredProcAttributes.Name("CouponCode ")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CouponCode { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryID")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
        public string ReturnPrimaryID { get; set; }

        [StoredProcAttributes.Name("PaymentGUID")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(512)]
        public string PaymentGUID { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(512)]
        public string MsgText { get; set; }

    }

    public class MultipleEventPaymentInput
    {

        [StoredProcAttributes.Name("EventPaymentId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? EventPaymentId { get; set; }

        [StoredProcAttributes.Name("EventMetaIds")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string EventMetaIds { get; set; }

        [StoredProcAttributes.Name("EventFee")]
        [StoredProcAttributes.ParameterType(SqlDbType.Money)]
        public decimal? EventFee { get; set; }

        [StoredProcAttributes.Name("PaidDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? PaidDate { get; set; }

        [StoredProcAttributes.Name("PaidBy")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PaidBy { get; set; }

        [StoredProcAttributes.Name("Remarks")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Remarks { get; set; }

        [StoredProcAttributes.Name("PaymentStatusId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PaymentStatusId { get; set; }

        [StoredProcAttributes.Name("PaymentMethodSystemName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string PaymentMethodSystemName { get; set; }

        [StoredProcAttributes.Name("VatNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string VatNumber { get; set; }

        [StoredProcAttributes.Name("VatBillNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string VatBillNumber { get; set; }

        [StoredProcAttributes.Name("VatAmount")]
        [StoredProcAttributes.ParameterType(SqlDbType.Money)]
        public decimal? VatAmount { get; set; }

        [StoredProcAttributes.Name("DiscountAmt")]
        [StoredProcAttributes.ParameterType(SqlDbType.Money)]
        public decimal? DiscountAmt { get; set; }

        [StoredProcAttributes.Name("CardType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardType { get; set; }

        [StoredProcAttributes.Name("CardName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardName { get; set; }

        [StoredProcAttributes.Name("CardNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardNumber { get; set; }

        [StoredProcAttributes.Name("MaskedCreditCardNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string MaskedCreditCardNumber { get; set; }

        [StoredProcAttributes.Name("CardCvv2")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardCvv2 { get; set; }

        [StoredProcAttributes.Name("CardExpirationMonth")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardExpirationMonth { get; set; }

        [StoredProcAttributes.Name("CardExpirationYear")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardExpirationYear { get; set; }

        [StoredProcAttributes.Name("AuthorizationTransactionId")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string AuthorizationTransactionId { get; set; }

        [StoredProcAttributes.Name("AuthorizationTransactionCode")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string AuthorizationTransactionCode { get; set; }

        [StoredProcAttributes.Name("AuthorizationTransactionResult")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string AuthorizationTransactionResult { get; set; }

        [StoredProcAttributes.Name("CaptureTransactionId")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CaptureTransactionId { get; set; }

        [StoredProcAttributes.Name("BillingAddressId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? BillingAddressId { get; set; }

        [StoredProcAttributes.Name("CaptureTransactionResult")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CaptureTransactionResult { get; set; }

        [StoredProcAttributes.Name("ChequeNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ChequeNumber { get; set; }

        [StoredProcAttributes.Name("ChequeAmount")]
        [StoredProcAttributes.ParameterType(SqlDbType.Money)]
        public decimal? ChequeAmount { get; set; }


        [StoredProcAttributes.Name("CouponCode ")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CouponCode { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryID")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
        public string ReturnPrimaryID { get; set; }

        [StoredProcAttributes.Name("PaymentGUID")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(512)]
        public string PaymentGUID { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(512)]
        public string MsgText { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? RequestingUserId { get; set; }

    }

    public class EventPaymentCashChequeInput
    {

        [StoredProcAttributes.Name("EventPaymentId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? EventPaymentId { get; set; }


        [StoredProcAttributes.Name("PaymentGUID")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string PaymentGUID { get; set; }

        [StoredProcAttributes.Name("PaymentStatusId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PaymentStatusId { get; set; }

        [StoredProcAttributes.Name("ChequeNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ChequeNumber { get; set; }

        [StoredProcAttributes.Name("ChequeAmount")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal? ChequeAmount { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(512)]
        public string MsgText { get; set; }

    }


    public class MemberPaymentCashChequeInput
    {

        [StoredProcAttributes.Name("OrgMembershipPaymentId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrgMembershipPaymentId { get; set; }


        [StoredProcAttributes.Name("PaymentGUID")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string PaymentGUID { get; set; }

        [StoredProcAttributes.Name("PaymentStatusId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PaymentStatusId { get; set; }

        [StoredProcAttributes.Name("ChequeNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ChequeNumber { get; set; }

        [StoredProcAttributes.Name("ChequeAmount")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal? ChequeAmount { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(512)]
        public string MsgText { get; set; }

    }

    public class EventPaymentRefundInput
    {

        [StoredProcAttributes.Name("EventPaymentId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? EventPaymentId { get; set; }

        [StoredProcAttributes.Name("PaymentGUID")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string PaymentGUID { get; set; }


        [StoredProcAttributes.Name("RefundedAmount")]
        [StoredProcAttributes.ParameterType(SqlDbType.Money)]
        public decimal? RefundedAmount { get; set; }


        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(512)]
        public string MsgText { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? RequestingUserId { get; set; }

    }

    public class OrgMembershipPaymentRefundInput
    {

        [StoredProcAttributes.Name("OrgMembershipPaymentId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrgMembershipPaymentId { get; set; }

        [StoredProcAttributes.Name("PaymentGUID")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string PaymentGUID { get; set; }


        [StoredProcAttributes.Name("RefundedAmount")]
        [StoredProcAttributes.ParameterType(SqlDbType.Money)]
        public decimal? RefundedAmount { get; set; }


        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(512)]
        public string MsgText { get; set; }

    }

    public class OrgLicensePaymentRefundInput
    {

        [StoredProcAttributes.Name("OrgLicensePaymentId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrgLicensePaymentId { get; set; }

        [StoredProcAttributes.Name("PaymentGUID")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string PaymentGUID { get; set; }


        [StoredProcAttributes.Name("RefundedAmount")]
        [StoredProcAttributes.ParameterType(SqlDbType.Money)]
        public decimal? RefundedAmount { get; set; }

        [StoredProcAttributes.Name("RefundRemarks")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string RefundRemarks { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("AuthorizationTransactionCode")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string AuthorizationTransactionCode { get; set; }


        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(512)]
        public string MsgText { get; set; }

    }

}
