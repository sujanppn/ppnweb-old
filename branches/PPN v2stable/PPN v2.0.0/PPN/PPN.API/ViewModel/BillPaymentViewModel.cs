using ExpressiveAnnotations.Attributes;
using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Web;

namespace PPN.API.ViewModel
{

    public class BillPaymentGetInputViewModel
    {
        public DateTime? ToDate { get; set; }
        public DateTime? FromDate { get; set; }
        public int? OrganizationId { get; set; }

        public int? Page { get; set; }
        public int? PageSize { get; set; }
        public bool? ShowAll { get; set; }
        public string Field { get; set; }
        public string Dir { get; set; }
    }
    public class OrgLicensePaymentCardInputViewModel
    {
        public decimal? BillTotal { get; set; }
        public string Remarks { get; set; }
        public string PaymentMethodSystemName { get; set; }

        [Required(ErrorMessage = "Credit card number is required.")]
        public string CreditCardNumber { get; set; }
        public string CardType { get; set; }

        [Required(ErrorMessage = "Month is required.")]
        public string CardExpirationMonth { get; set; }

        [Required(ErrorMessage = "Year is required.")]
        public string CardExpirationYear { get; set; }

        [Required(ErrorMessage = "CVC is required.")]
        public string CardCvv2 { get; set; }

        [Required(ErrorMessage = "Card holder name is required.")]
        public string CardName { get; set; }

        [Required]
        public int? BillingAddressId { get; set; }
        public string OrgLicenseBillIds { get; set; }

        public int? OrganizationId { get; set; }

        public bool? SaveCreditCard { get; set; }
        public int? OrgLicensePaymentId { get; set; }


    }

    public class PPNBillInvoiceGetInputViewModel
    {
        public DateTime? ToDate { get; set; }
        public DateTime? FromDate { get; set; }
        public int? OrganizationId { get; set; }
        public string BillState { get; set; }
        public int? Page { get; set; }
        public int? PageSize { get; set; }
        public bool? ShowAll { get; set; }
        public string Field { get; set; }
        public string Dir { get; set; }

    }

    public class EventPaymentRefundInputViewModel
    {
        public int? EventPaymentId { get; set; }
        public decimal? Refund { get; set; }
        [RequiredIf("EventPaymentId = null || EventPaymentId==0")]
        public string PaymentGUID { get; set; }
    }

    public class EventPaymentCashChequeInputViewModel
    {
        public int? OrgId { get; set; }
        public int? EventPaymentId { get; set; }
        public Int64 EventMetaId { get; set; }
        public bool? AutoSignUpForEvent { get; set; }
        public string ChequeNumber { get; set; }
        public string CouponCode { get; set; }
        public int? UserId { get; set; }
        public decimal? ChequeAmount { get; set; }
    }

    public class MultipleEventPaymentCashChequeInputViewModel
    {
        public int? EventPaymentId { get; set; }
        public Int64[] EventMetaIds { get; set; }
        public bool? AutoSignUpForEvent { get; set; }
        public string ChequeNumber { get; set; }
        public string CouponCode { get; set; }
        public int? UserId { get; set; }
        public int? OrgId { get; set; }
        public decimal ChequeAmount { get; set; }
    }

    public class EventPaymentCashChequeByCoachInputViewModel
    {
        [Required]
        [Display(Name = "Payment Id")]
        public string PaymentGUID { get; set; }
        public decimal? ChequeAmount { get; set; }
        public string ChequeNumber { get; set; }

    }

    public class MembershipPaymentCashChequeByCoachInputViewModel
    {
        [Required]
        [Display(Name = "Payment Id")]
        public string PaymentGUID { get; set; }
        public decimal? ChequeAmount { get; set; }
        public string ChequeNumber { get; set; }
        public int? OrgMembershipPaymentId { get; set; }
    }

    public class EventPaymentInputViewModel
    {
        public int? EventPaymentId { get; set; }
        public Int64 EventMetaId { get; set; }

        [Required(ErrorMessage = "Total Amount is required.")]
        public decimal? TotalAmount { get; set; }
        public DateTime? PaidDate { get; set; }
        public int? UserId { get; set; }
        public string Remarks { get; set; }
        public int? PaymentStatusId { get; set; }
        public string PaymentMethodSystemName { get; set; }

        [Required(ErrorMessage = "Billing address is required.")]
        public int? BillingAddressId { get; set; }
        public string VatNumber { get; set; }
        public string VatBillNumber { get; set; }
        public decimal? VatAmount { get; set; }
        public decimal? DiscountAmt { get; set; }
        public string CardType { get; set; }

        [Required(ErrorMessage = "Card holder name is required.")]
        public string CardName { get; set; }

        [Required(ErrorMessage = "Credit card number is required.")]
        public string CreditCardNumber { get; set; }
        public string MaskedCreditCardNumber { get; set; }

        [Required(ErrorMessage = "CVC is required.")]
        public string CardCvv2 { get; set; }

        [Required(ErrorMessage = "Month is required.")]
        public string CardExpirationMonth { get; set; }

        [Required(ErrorMessage = "Year is required.")]
        public string CardExpirationYear { get; set; }
        public bool? AutoSignUpForEvent { get; set; }
        public string CouponCode { get; set; }
        //public string ChequeNumber { get; set; }
    }

    public class MultipleEventPaymentInputViewModel
    {
        [Required(ErrorMessage = "Event is required")]
        public Int64[] EventMetaIds { get; set; }
        public int? EventPaymentId { get; set; }
        //public Int64 EventMetaId { get; set; }

        [Required(ErrorMessage = "Total Amount is required.")]
        public decimal? TotalAmount { get; set; }
        public DateTime? PaidDate { get; set; }
        public int? PaidBy { get; set; }
        public string Remarks { get; set; }
        public int? PaymentStatusId { get; set; }
        public string PaymentMethodSystemName { get; set; }

        [Required(ErrorMessage = "Billing address is required.")]
        public int? BillingAddressId { get; set; }
        public string VatNumber { get; set; }
        public string VatBillNumber { get; set; }
        public decimal? VatAmount { get; set; }
        public decimal? DiscountAmt { get; set; }
        public string CardType { get; set; }

        [Required(ErrorMessage = "Card holder name is required.")]
        public string CardName { get; set; }

        [Required(ErrorMessage = "Credit card number is required.")]
        public string CreditCardNumber { get; set; }
        public string MaskedCreditCardNumber { get; set; }

        [Required(ErrorMessage = "CVC is required.")]
        public string CardCvv2 { get; set; }

        [Required(ErrorMessage = "Month is required.")]
        public string CardExpirationMonth { get; set; }

        [Required(ErrorMessage = "Year is required.")]
        public string CardExpirationYear { get; set; }
        public bool? AutoSignUpForEvent { get; set; }
        public string CouponCode { get; set; }
        public int? UserId { get; set; }
    }

    public class EventPaymentSuccessModel
    {
        public string EventTitle { get; set; }
        public string PaidAmount { get; set; }
        public string MaskedCreditCardNumber { get; set; }
        public string CardType { get; set; }
        public string ConfirmationNumber { get; set; }
        public string OrganizationLogo { get; set; }
        public string Location { get; set; }
        public DateTime StartDateWithTimeZone { get; set; }
        public DateTime EndDateWithTimeZone { get; set; }
        public string TimeZoneDisplayName { get; set; }
        public decimal CheckOutPriceWithoutDiscount { get; set; }
        public decimal DiscountAmount { get; set; }
        public string PaymentStatus { get; set; }
        public DateTime? PaidDate { get; set; }

    }

    public class EventCashPaymentCancelInputModel
    {
        public string PaymentGUID { get; set; }
        public Int64? EventMetaId { get; set; }
        public int? RequestingUserId { get; set; }
    }

    public class MembershipCashPaymentCancelInputModel
    {
        public string PaymentGUID { get; set; }
        public Int64? OrgMembershipPaymentId { get; set; }
        public int? RequestingUserId { get; set; }
    }

    public partial class CreditCardNumberInputViewModel
    {
        public int Id { get; set; }

        public string CardType { get; set; }
        [Required]
        [Display(Name = "Cardholder Name")]
        public string CardName { get; set; }
        [Required]
        public string CreditCardNumber { get; set; }
        [Required]
        public string CardCvv2 { get; set; }
        [Required]
        [Display(Name = "Card Expiration Month")]
        public string CardExpirationMonth { get; set; }
        [Required]
        [Display(Name = "Card Expiration Year")]
        public string CardExpirationYear { get; set; }
        public int? OrganizationId { get; set; }
        public int? BillingAddressId { get; set; }
        public bool? IsPrimary { get; set; }
        public int? UserId { get; set; }
    }

}