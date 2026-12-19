using ExpressiveAnnotations.Attributes;
using System;
using System.ComponentModel;
using System.ComponentModel.DataAnnotations;

namespace PPN.API.ViewModel.License
{
    public class GetLicenseTypeFromUri
    {
        public string userType { get; set; }
        public int? OrganizationId { get; set; }
    }

    public class OrgLicensePaymentGetInputViewModel
    {
        [Required]
        public int? OrganizationId { get; set; }
        public bool? IncludePendingPayment { get; set; }
        public int? PageNumber { get; set; }
        public int? PageSize { get; set; }
        public int? ShowAll { get; set; }
        public DateTime? FromDate { get; set; }
        public DateTime? ToDate { get; set; }
        public Decimal? Amount { get; set; }
    }
    public class OrgLicenseBillGetInputViewModel
    {
        [Required]
        public int? OrganizationId { get; set; }
        //public string BillType { get; set; }
        public bool? DueBillOnly { get; set; }
        public bool? PaidBillOnly { get; set; }
        public int? PageNumber { get; set; }
        public int? PageSize { get; set; }
        public int? ShowAll { get; set; }
        public DateTime? FromDate { get; set; }
        public DateTime? ToDate { get; set; }
        public Decimal? Amount { get; set; }
    }

    public class OrgLicenseUsedActivePlayerViewModel
    {
        [Required]
        public int? OrgLicenseId { get; set; }
        public int PageNumber { get; set; }
        public int PageSize { get; set; }
        public int ShowAll { get; set; }

    }

    public class OrgLicenseUpdateViewModel
    {
        public int OrgLicenseId { get; set; }
        public int OrganizationId { get; set; }

        [DisplayName("License Type")]
        public int LicenseTypeId { get; set; }

        [RequiredIf("PackageIds==null || PackageIds==''", ErrorMessage = "Please select at least one package or provide number of players.")]
        [DisplayName("Number Of Players")]
        public int? NumberOfPlayers { get; set; }

        [DisplayName("Number Of Player License")]
        public int? NumberOfPlayerLicense { get; set; }

        [DisplayName("License Amount")]
        public decimal? LicensePrice { get; set; }

        [DisplayName("Payment Frequency")]
        public string PaymentFrequency { get; set; }

        [DisplayName("Do you want to process payments through PPN ?")]
        public bool PaymentThroughPPN { get; set; }

        public string PackageIds { get; set; }
    }

    public class OrgLicenseListViewModel
    {
        public int OrganizationId { get; set; }

        [Display(Name = "Organization")]
        public string OrganizationName { get; set; }

        public int OrgLicenseId { get; set; }
        public int? LicenseTypeId { get; set; }

        [Display(Name = "License Type")]
        public string LicenseTypeName { get; set; }

        public bool? HasIntroductoryPlan { get; set; }
        public string PaymentFrequency { get; set; }
        [Display(Name = "License Status")]
        public string LicenseStatus { get; set; }
    }

    public class OrgLicenseNextBillPrviewInputViewModel
    {
        [Required]
        [Display(Name = "Organization License Id")]
        public int? OrgLicenseId { get; set; }
        public string PPNPackageIds { get; set; }
        public int? NumberOfPlayers { get; set; }

    }
    public class OrgLicenseUpdatePaidBillViewModel
    {
        /// <summary>
        /// Payment Id
        /// </summary>
        public int Id { get; set; }

        [Display(Name = "Payment Type")]
        public string PaymentType { get; set; }

        [Display(Name = "Check Amount")]
        public decimal ChequeAmount { get; set; }

        [Display(Name = "Check Number")]
        public string ChequeNumber { get; set; }

        [Display(Name = "Credit Card Number")]
        public string CreditCardNumber { get; set; }

        [Display(Name = "Amount")]
        public decimal CreditCardAmount { get; set; }
    }

    public class OrgLicensePendingBillPayViewModel
    {
        public int OrganizationId { get; set; }
        public int BillId { get; set; }
        [Display(Name = "Amount")]
        public decimal BillTotal { get; set; }
        [Display(Name = "Payment Method")]
        public string PaymentMethod { get; set; }
        [Display(Name = "Cheque Number")]
        public string ChequeNumber { get; set; }
        [Display(Name = "Confirmation Number")]
        public string ConfirmationNumber { get; set; }
        [Display(Name = "Remarks")]
        public string Remarks { get; set; }
    }

    public class OrgTrialLicenseExtendViewModel
    {
        public int LicenseId { get; set; }
        [Required(ErrorMessage = "Date is required.")]
        [Display(Name = "Extend Till")]
        public DateTime ExtendTillDate { get; set; }
    }

    public class OrgPaidAmountRefund
    {
        public string OrganizationName { get; set; }
        public int OrganizationId { get; set; }
        [Display(Name = "Refund Amount")]
        public decimal RefundAmount { get; set; }
        public decimal PaidAmount { get; set; }
        public int? OrgLicenseBillId { get; set; }
        public string RefundRemarks { get; set; }
        public string PaymentGUID { get; set; }
        public int OrgLicensePaymentId { get; set; }
    }

}