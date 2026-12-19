using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Web;
using System.Web.Management;
using System.Xml;
using System.Xml.Serialization;
using ExpressiveAnnotations.Attributes;

namespace PPN.API.ViewModel
{

    public class OrgMemberShipFeeCategoryInputViewModel
    {
        public int? OrgMemberShipFeeCategoryId { get; set; }
        [Required]
        public int? OrganizationId { get; set; }

        [Required(ErrorMessage = "Fee Category is required.")]
        public string FeeCategory { get; set; }

        [Required(ErrorMessage = "Short Name is required.")]
        public string ShortName { get; set; }

        public decimal? MonthlyFeeAmount { get; set; }

        public decimal? YearlyFeeAmount { get; set; }

        public decimal? MonthlyBaseAmount { get; set; }
        public decimal? YearlyBaseAmount { get; set; }
        public bool? TCandCCPaidByPlayer { get; set; }

        public bool HasFixedBillingDay { get; set; }

        //[RequiredIf(@"HasFixedBillingDay == true", ErrorMessage = "Billing day is required.")]
        public int? MonthDayToBill { get; set; }


        public bool? IsActive { get; set; }
    }

    public class OrgMemberShipFeeCategoryGetInputViewModel
    {
        [Required]
        public int? OrganizationId { get; set; }
        public string FeeCategory { get; set; }
        public bool? IsActive { get; set; }
        public int? PageNumber { get; set; }
        public int? PageSize { get; set; }
        public int? ShowAll { get; set; }
    }

    public class OrgMembershipRegistration_InputViewModel
    {
        public int? OrgMembershipRegistrationId { get; set; }
        [Required]
        public int OrgMemberShipFeeCategoryId { get; set; }
        [Required]
        public int? OrgId { get; set; }
        [Required]
        public string UserIds { get; set; }
        public decimal? DiscountAmt { get; set; }
        public decimal? MembershipFee { get; set; }
        public decimal? TaxAmt { get; set; }
        public decimal? TotalAmt { get; set; }

        [AssertThat("EffectiveFromDate < EffectiveToDate", ErrorMessage = "The Membership End Date must be greater than the Membership Begin Date.")]
        public DateTime? EffectiveFromDate { get; set; }
        public DateTime? EffectiveToDate { get; set; }
        public DateTime? GenerateNextBillOnSetByCoach { get; set; }
        public int? MembershipTypeId { get; set; }
        public bool? AutoCancelMembership { get; set; }
        public bool? Notify { get; set; }
        public int? NumberOfInstallment { get; set; }
        public bool? TCandCCPaidByPlayer { get; set; }
        public List<OrgMembershipRegistrationSplitDueDate> BillDueDates { get; set; }

    }

    [XmlType(TypeName = "BillDueDates")]
    public class OrgMembershipRegistrationSplitDueDate
    {
        public DateTime? BillDueDate { get; set; }
        public decimal? InstallmentAmount { get; set; }
    }

    public class OrgMemberGet_InputViewModel
    {
        public int? OrganizationId { get; set; }
        public int? OrgMemberShipFeeCategoryId { get; set; }
        public int? UserId { get; set; }
        public int? PageNumber { get; set; }
        public int? PageSize { get; set; }
        public int? ShowAll { get; set; }
        public string SearchText { get; set; }
    }

    public class GetOrgMemberDetailInputViewModel
    {
        public int? OrganizationId { get; set; }
        public int? OrgMembershipRegistrationId { get; set; }
        public int? UserId { get; set; }
    }

  

    public class OrgMembershipPayment_InputViewModel
    {
        public int? OrgMembershipBillId { get; set; }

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
        public string CardType { get; set; }

        [RequiredIf(@"CardId == null || CardId == 0", ErrorMessage = "Card holder's name is required.")]
        public string CardName { get; set; }

        [RequiredIf(@"CardId == null || CardId == 0", ErrorMessage = "Card number is required.")]
        public string CreditCardNumber { get; set; }
        public string MaskedCreditCardNumber { get; set; }

        [RequiredIf(@"CardId == null || CardId == 0", ErrorMessage = "CardCvv2 is required.")]
        public string CardCvv2 { get; set; }

        [RequiredIf(@"CardId == null || CardId == 0", ErrorMessage = "Card expiration month is required.")]
        public string CardExpirationMonth { get; set; }

        [RequiredIf(@"CardId == null || CardId == 0", ErrorMessage = "Card expiration year is required.")]
        public string CardExpirationYear { get; set; }
        public bool? RecurringPaymentEnable { get; set; }
        public int? CardId { get; set; }
        public bool? SaveCreditCard { get; set; }
        public int? UserId { get; set; }
    }



    public class OrgMembershipPartialPayment_InputViewModel
    {
        public int? OrgMembershipBillId { get; set; }

        //[Required(ErrorMessage = "Total Amount is required.")]
        //public decimal? TotalAmount { get; set; }


        [Required(ErrorMessage = "Base Amount is required.")]
        public decimal? BaseAmount { get; set; }                    // partial amount that player are entered
        [Required(ErrorMessage = "Base Amount is required.")]
        public decimal? PaidAmount { get; set; }                    // amount including with cr + tr+ baseAmount 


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
        public string CardType { get; set; }

        [RequiredIf(@"CardId == null || CardId == 0", ErrorMessage = "Card holder's name is required.")]
        public string CardName { get; set; }

        [RequiredIf(@"CardId == null || CardId == 0", ErrorMessage = "Card number is required.")]
        public string CreditCardNumber { get; set; }
        public string MaskedCreditCardNumber { get; set; }

        [RequiredIf(@"CardId == null || CardId == 0", ErrorMessage = "CardCvv2 is required.")]
        public string CardCvv2 { get; set; }

        [RequiredIf(@"CardId == null || CardId == 0", ErrorMessage = "Card expiration month is required.")]
        public string CardExpirationMonth { get; set; }

        [RequiredIf(@"CardId == null || CardId == 0", ErrorMessage = "Card expiration year is required.")]
        public string CardExpirationYear { get; set; }
        public bool? RecurringPaymentEnable { get; set; }
        public int? CardId { get; set; }
        public bool? SaveCreditCard { get; set; }
        public int? UserId { get; set; }
    }


    public class OrgMembershipCashCheckPayment_InputViewModel
    {
        public int? OrgMembershipBillId { get; set; }

        [Required(ErrorMessage = "Total Amount is required.")]
        public decimal? TotalAmount { get; set; }
        public DateTime? PaidDate { get; set; }
        public int? PaidBy { get; set; }
        public string Remarks { get; set; }
        public int? PaymentStatusId { get; set; }
        public string PaymentMethodSystemName { get; set; }

        public string VatNumber { get; set; }
        public string VatBillNumber { get; set; }
        public decimal? VatAmount { get; set; }

        public int? UserId { get; set; }
    }


    public class OrgMembershipCashCheckPaymentPartialViewModel
    {
        public int? OrgMembershipBillId { get; set; }

        [Required(ErrorMessage = "Paid Amount is required.")]
        public decimal? PaidAmount { get; set; }
        public decimal? BaseAmount { get; set; }

        public DateTime? PaidDate { get; set; }
        public int? PaidBy { get; set; }
        public string Remarks { get; set; }
        public int? PaymentStatusId { get; set; }
        public string PaymentMethodSystemName { get; set; }

        public string VatNumber { get; set; }
        public string VatBillNumber { get; set; }
        public decimal? VatAmount { get; set; }

        public int? UserId { get; set; }
        public int? OrgId { get; set; }
    }




    public class OrgMembershipPaymentSuccessModel
    {
        public int OrgMembershipBillId { get; set; }
        public string PaidAmount { get; set; }
        public string MaskedCreditCardNumber { get; set; }
        public string CardType { get; set; }
        public string ConfirmationNumber { get; set; }
        public string OrganizationLogo { get; set; }
        public string Location { get; set; }
        public string PaymentStatus { get; set; }
        public DateTime? PaidDate { get; set; }

    }
    public class OrgMembershipPaymentRefundInputViewModel
    {
        public int? OrgMembershipPaymentId { get; set; }
        public decimal? Refund { get; set; }
        public string PaymentGUID { get; set; }
    }


    public class CashChequePaymentByCoachModel
    {
        public int? PlayerUserId { get; set; }
        public decimal? PendingAmount { get; set; }
        public string ChequeNumber { get; set; }
        public int? OrgMembershipBillId { get; set; }
    }

    public class CashChequePaymentByCoachModelV2
    {
        public int? PlayerUserId { get; set; }
        public decimal? PaidAmount { get; set; }
        public decimal? BaseAmount { get; set; }
        public string ChequeNumber { get; set; }
        public int? OrgMembershipBillId { get; set; }
        public int? OrgMembershipPaymentId { get; set; }
    }

    
    //public class CashChequePaymentByCoachTempModelV2
    //{
    //    public int OrgMembershipBillId { get; set; }
    //    public int OrgMembershipPaymentId { get; set; }
    //}


    public class OrgMembershipBillUpdateModel
    {
        public int? OrganizationId { get; set; }
        public int? OrgMembershipBillId { get; set; }
        public decimal DiscountAmt { get; set; }
        public decimal MembershipFee { get; set; }
        public string Remarks { get; set; }
    }

    public class OrgMembershipBillGetInputModelCoach
    {

        [Required]
        public int? OrganizationId { get; set; }
        public int? UserId { get; set; }
        public int? OrgMemberShipFeeCategoryId { get; set; }
        public int? MembershipTypeId { get; set; }
        /// <summary>
        ///  'pending'  -- 'pending', 'paid','all'
        /// </summary>
        public string BillState { get; set; }
        public int? PageNumber { get; set; }
        public int? PageSize { get; set; }
        public int? ShowAll { get; set; }
        public DateTime? BillFromDate { get; set; }
        public DateTime? BillToDate { get; set; }
        public string SearchText { get; set; }
    }

    public class OrgMembershipBillGetInputModelCoachPartial
    {

        [Required]
        public int? OrganizationId { get; set; }
        public int? UserId { get; set; }
        public int? OrgMemberShipFeeCategoryId { get; set; }
        public int? MembershipTypeId { get; set; }
        /// <summary>
        ///  'pending'  -- 'pending', 'paid','all'
        /// </summary>
        public string GetFor { get; set; }
        public int? PageNumber { get; set; }
        public int? PageSize { get; set; }
        public int? ShowAll { get; set; }
        public DateTime? BillFromDate { get; set; }
        public DateTime? BillToDate { get; set; }
        public string SearchText { get; set; }
    }
    public class OrgMembershipBillGetInputModelPlayer
    {
        /// <summary>
        ///  'pending'  -- 'pending', 'paid','all'
        /// </summary>
        public string BillState { get; set; }
        public int? PageNumber { get; set; }
        public int? PageSize { get; set; }
        public int? ShowAll { get; set; }
        public int? OrgId { get; set; }
        public int? UserId { get; set; }
    }

    public class OrgMembershipBillGetInputModelPlayer_Partial
    {
        /// <summary>
        ///  'pending'  -- 'pending', 'paid','all'
        /// </summary>
        public string GetFor { get; set; }
        public int? PageNumber { get; set; }
        public int? PageSize { get; set; }
        public int? ShowAll { get; set; }
        public int? OrgId { get; set; }
        public int? UserId { get; set; }
    }

    public class OrgMemberShipCancelInputViewModel
    {
        [Required]
        public int? OrgMembershipRegistrationId { get; set; }
        public DateTime? DiscontinueFrom { get; set; }
        public bool IsRemoveBills { get; set; }
        public int? UserId { get; set; }
    }

    public class OrgMemberShipInvoiceDateUpdateInputViewModel
    {
        [Required]
        public int? OrgMembershipRegistrationId { get; set; }
        [Required]
        public DateTime? GenerateNextBillOn { get; set; }
    }

    public class PendingMembershipPaymentProcessModel
    {
        public int[] OrgMembershipBillIds { get; set; }
        public int? OrganizationId { get; set; }
        public string ProcessType { get; set; }
    }

    public class OrgMembershipPaymentSettingUpdateModel
    {
        public int? OrganizationId { get; set; }
        public bool EnableAutoPayment { get; set; }
        public bool EnableMultipleMembership { get; set; }
    }


    public class OrgMembershipPaymentSettingGetModel
    {
        public int? OrganizationId { get; set; }
    }

    public class OrgMembershipBGManualViewModel
    {
        [Required]
        public decimal BillAmount { get; set; }

        [Required]
        [Display(Name = "Remarks")]
        public string Remarks { get; set; }

        [Required]
        [DataType(DataType.DateTime)]
        public DateTime? FromDate { get; set; }


        [Required]
        [DataType(DataType.DateTime)]
        public DateTime? ToDate { get; set; }

        [Required]
        public int OrgMembershipRegistrationId { get; set; }

        [Required]
        public int UserId { get; set; }

        [Required]
        public string OrgMemberShipName { get; set; }

    }

    public class OrgMembershipSuspend_ViewModel
    {
        public int? OrgMembershipRegistrationId { get; set; }
        public bool? IsSuspended { get; set; }
    }

}