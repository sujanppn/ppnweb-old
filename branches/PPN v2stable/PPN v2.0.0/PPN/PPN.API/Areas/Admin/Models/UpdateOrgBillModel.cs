using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Web;

namespace PPN.API.Areas.Admin.Models
{
    public class UpdateOrgBillModel
    {
        [Required]
        public int PPNBillId { get; set; }
        [Required]
        public int OrgLicenseDtlId { get; set; }
        [Required]
        public int NumberOfPlayers { get; set; }
        public int TotalMonths { get; set; }
        [Required]
        [Display(Name = "Effective To Date (MM/DD/YYYY)")]
        public DateTime EffectiveToDate { get; set; }
        [Required]
        [Display(Name = "Effective From Date (MM/DD/YYYY)")]
        public DateTime EffectiveFromDate { get; set; }
        public int RequestingUserId { get; set; }
        public int OrganizationId { get; set; }
        public decimal? TotalAmount { get; set; }
    }

    public class BillPaymentViewModel
    {
        public int? BillPaymentId { get; set; }
        public string PaidFor { get; set; }
        [Required]
        public int? OrganizationId { get; set; }
        public int? UserId { get; set; }
        [Required]
        public decimal? TotalAmount { get; set; }

        [Display(Name = "Paid Date (MM/DD/YYYY)")]
        public DateTime? PaidDate { get; set; }
        public int? PaidBy { get; set; }
        public string Remarks { get; set; }
        public int? PaymentStatusId { get; set; }
        public string PaymentMethodSystemName { get; set; }
        public int? BillingAddressId { get; set; }
        public string VatNumber { get; set; }
        public string VatBillNumber { get; set; }
        public double? VatAmount { get; set; }
        public double? DiscountAmt { get; set; }
        public string CardType { get; set; }
        public string BillingAddress { get; set; }
        public string CardName { get; set; }
        public string CardNumber { get; set; }
        public string MaskedCreditCardNumber { get; set; }
        public string CardCvv2 { get; set; }
        public string CardExpirationMonth { get; set; }
        public string CardExpirationYear { get; set; }
        public string AuthorizationTransactionId { get; set; }
        public string AuthorizationTransactionCode { get; set; }
        public string AuthorizationTransactionResult { get; set; }
        public string CaptureTransactionId { get; set; }
        public string CaptureTransactionResult { get; set; }
    }

}