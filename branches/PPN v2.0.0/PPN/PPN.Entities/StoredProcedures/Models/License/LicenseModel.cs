using CodeFirstStoredProcs;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.ComponentModel.DataAnnotations;
using System.Data;
using Newtonsoft.Json;

namespace PPN.Entities.StoredProcedures.Models.License
{

    public class OrgLicenseListModel
    {
        public int OrganizationId { get; set; }

        [Display(Name = "Organization")]
        public string OrganizationName { get; set; }

        [Display(Name = "Owner")]
        public string OwnerName { get; set; }

        [Display(Name = "Phone Number")]
        public string PhoneNumber { get; set; }

        [Display(Name = "Email")]
        public string EmailAddress { get; set; }

        public int OrgLicenseId { get; set; }
        public int? LicenseTypeId { get; set; }

        [Display(Name = "License Type")]
        public string LicenseTypeName { get; set; }

        [Display(Name = "Is Trial?")]
        public bool IsTrial { get; set; }

        public bool? HasIntroductoryPlan { get; set; }
        public string PaymentFrequency { get; set; }
        [Display(Name = "License Status")]
        public string LicenseStatus { get; set; }
        [Display(Name = "Cancelled Date")]
        public DateTime? InActivatedDate { get; set; }

        public int? CanExtendTrialandDeleteBill { get; set; }

    }
    public class LicenseTypeViewModel
    {
        public int LicenseTypeId { get; set; }
        public int EditionCategoryId { get; set; }
        public string LicenseTypeName { get; set; }
        public string LookupName { get; set; }
        public string LicenseDescription { get; set; }
        public string EditionCategoryName { get; set; }
        public string ShortName { get; set; }
        public decimal YearlyFeePerPlayer { get; set; }
        public decimal MonthlyFeePerPlayer { get; set; }
        public bool? IsIntroductory { get; set; }
        public DateTime? EffectiveDate { get; set; }
        public decimal IntroductoryMonthlyFee { get; set; }
        public decimal IntroductoryYearlyFee { get; set; }
        public decimal MonthlyBasePriceTeamLicense { get; set; }
        public decimal YearlyBasePriceTeamLicense { get; set; }
    }
    public class LicenseFeeRangeModel
    {
        public int PlayerRangeFeeId { get; set; }
        public int LicenseSubTypeId { get; set; }
        public int MinPlayer { get; set; }
        public int MaxPlayer { get; set; }
        public decimal? LicenseFee { get; set; }

    }
    public class LicensceTypeForDdl
    {
        public int LicensceTypeId { get; set; }
        [DisplayName("Licensce Type")]
        public string LicensceTypeName { get; set; }
        public string LookupName { get; set; }
    }
    public class OrgLicenseHistory
    {
        public int OrganizationId { get; set; }
        [Display(Name = "Organization")]
        public string OrganizationName { get; set; }

        [Display(Name = "Payment Frequency")]
        public string PaymentFrequency { get; set; }

        [Display(Name = "License Type")]
        public string LicenseTypeName { get; set; }

        [Display(Name = "Bill From")]
        public DateTime? BillFromDate { get; set; }

        [Display(Name = "Bill To")]
        public DateTime? BillToDate { get; set; }

        [Display(Name = "Billed Amount")]
        public decimal BilledAmount { get; set; }

        [Display(Name = "Total Amount")]
        public decimal TotalAmount { get; set; }

        [Display(Name = "Paid Date")]
        public DateTime? PaidDate { get; set; }

        [Display(Name = "Payment Status")]
        public string PaymentStatus { get; set; }

        [Display(Name = "Payment By")]
        public string PaymentMethodSystemName { get; set; }
    }
    public class LicenseFee
    {

        public int LicenseTypeId { get; set; }
        [Display(Name = "License Type")]
        public string LicenseTypeName { get; set; }
        [Display(Name = "Description")]
        public string LicenseDescription { get; set; }
        [Display(Name = "Is Introductory")]
        public bool IsIntroductory { get; set; }
        [Display(Name = "Is Free")]
        public bool IsFree { get; set; }
        [Display(Name = "Effective Date")]
        public DateTime EffectiveDate { get; set; }
        [Display(Name = "Cut Off Days")]
        public int CutOffDays { get; set; }
        [Display(Name = "Price Per Addition Player")]
        public decimal PricePerAdditionPlayer { get; set; }
        [Display(Name = "Monthly Fee")]
        public decimal PlayerMonthlyFee { get; set; }
        [Display(Name = "Yearly Fee")]
        public decimal YearlyFeePerPlayer { get; set; }
        [Display(Name = "Monthly Fee (Introductory)")]
        public decimal IntroductoryMonthlyFee { get; set; }
        [Display(Name = "Yearly Fee (Introductory)")]
        public decimal IntroductoryYearlyFee { get; set; }
    }
    /// <summary>
    /// License Fee Setup
    /// </summary>
    public class LicenseFeeUpdateModel
    {
        [StoredProcAttributes.Name("LicenseTypeId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int LicenseTypeId { get; set; }

        [StoredProcAttributes.Name("LicenseTypeName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string LicenseTypeName { get; set; }

        [StoredProcAttributes.Name("Description")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string LicenseDescription { get; set; }

        [StoredProcAttributes.Name("IsIntroductory")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool IsIntroductory { get; set; }

        [StoredProcAttributes.Name("IsFree")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool IsFree { get; set; }

        [StoredProcAttributes.Name("EffectiveDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime EffectiveDate { get; set; }

        [StoredProcAttributes.Name("CutOffDays")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int CutOffDays { get; set; }

        [StoredProcAttributes.Name("PricePerAdditionPlayer")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal PricePerAdditionPlayer { get; set; }

        [StoredProcAttributes.Name("PlayerMonthlyFee")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal PlayerMonthlyFee { get; set; }

        [StoredProcAttributes.Name("PlayerYearlyFee")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal YearlyFeePerPlayer { get; set; }

        [StoredProcAttributes.Name("IntroductoryMonthlyFee")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal IntroductoryMonthlyFee { get; set; }

        [StoredProcAttributes.Name("IntroductoryYearlyFee")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal IntroductoryYearlyFee { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(200)]
        public string MsgText { get; set; }
    }
    public class OrgLicenseGetModel
    {
        public int OrgLicenseId { get; set; }
        public int OrganizationId { get; set; }
        [Display(Name = "License")]
        public int LicenseTypeId { get; set; }
        [Display(Name = "Number Of Players")]
        public int NumberOfPlayers { get; set; }
        [Display(Name = "Number Of Player License")]
        public int? NumberOfPlayerLicense { get; set; }
        [Display(Name = "License Price")]
        public decimal? LicensePrice { get; set; }
        [Display(Name = "Payment Frequency")]
        public string PaymentFrequency { get; set; }
        [Display(Name = "Payment Through PPN")]
        public bool PaymentThroughPPN { get; set; }
        public string SelectedPackageIds { get; set; }
        [Display(Name = "With Unlimited Storage")]
        public bool WithUnlimitedStorage { get; set; }
        [Display(Name = "Charge Per Player")]
        public bool ChargePerPlayer { get; set; }
        public bool? IsTeamLicense { get; set; }
        public bool HasIntroductoryPlan { get; set; }

        public DateTime AdvLicenseStartDate { get; set; }
        public int? OrgLicenseAdvanceId { get; set; }

    }

    public class OrgAdvLicenseDtlModel
    {

        public decimal? EnterpriseLicensePrice { get; set; }
        public DateTime? EffectiveDate { get; set; }
        public int OrgLicenseAdvanceId { get; set; }
        //public int OrganizationId { get; set; }
        [Display(Name = "License")]
        public int LicenseTypeId { get; set; }
        [Display(Name = "Number Of Players")]
        public int NumberOfPlayers { get; set; }
        [Display(Name = "Number Of Player License")]
        public int? NumberOfPlayerLicense { get; set; }
        [Display(Name = "License Price")]
        public decimal? LicensePrice { get; set; }
        [Display(Name = "Payment Frequency")]
        public string PaymentFrequency { get; set; }
        [Display(Name = "Payment Through PPN")]
        public bool PaymentThroughPPN { get; set; }
        public string SelectedPackageIds { get; set; }
        [Display(Name = "With Unlimited Storage")]
        public bool WithUnlimitedStorage { get; set; }
        [Display(Name = "Charge Per Player")]
        public bool ChargePerPlayer { get; set; }

        public decimal? PrevLicensePrice { get; set; }

        public bool HasIntroductoryPlan { get; set; }
    }

    public class OrgLicenseWithPackageGetModel
    {
        public OrgLicenseWithPackageGetModel()
        {
            OrgLicense = new OrgLicenseGetModel();
            PPNPackageList = new List<PPNPackageModel>();
            OrgAdvLicenseDtlModel = new OrgAdvLicenseDtlModel();
            AdvancePPNPackageList = new List<AdvancePPNPackageModel>();
        }
        public OrgLicenseGetModel OrgLicense { get; set; }
        public List<PPNPackageModel> PPNPackageList { get; set; }
        public OrgAdvLicenseDtlModel OrgAdvLicenseDtlModel { get; set; }
        public List<AdvancePPNPackageModel> AdvancePPNPackageList { get; set; }
    }

    public class OrgLicenseToBeRenewed
    {
        public int Id { get; set; }
        public string ForPurpose { get; set; }
    }

    public class OrgTeamLicenseToBeRenewed
    {
        public int TeamLicenseDetailId { get; set; }
        public string ForPurpose { get; set; }
    }

    public class OrgLicenseBillGenerateModel
    {
        [StoredProcAttributes.Name("OrgLicenseId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrgLicenseId { get; set; }

        // This value is not required for normal org license bills but since bill generation sp is same for normal and team license
        // therefore sp expects this parameter, so it can be either null or 0 for normal org license bills
        [StoredProcAttributes.Name("TeamLicenseDetailId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? TeamLicenseDetailId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? RequestingUserId { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryID")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Size(20)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        public string ReturnPrimaryID { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(500)]
        public string MsgText { get; set; }
    }

    public class OrgLicenseAdvanceToCurrentImplementModel
    {
        [StoredProcAttributes.Name("OrgLicenseAdvanceId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrgLicenseAdvanceId { get; set; }

        [StoredProcAttributes.Name("OrgLicenseId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrgLicenseId { get; set; }


        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(500)]
        public string MsgText { get; set; }
    }

    public class OrgLicenseBillDetailModel
    {
        public string OrgLogo { get; set; }
        public int BillId { get; set; }
        public int OrgLicenseId { get; set; }
        public DateTime BillFromDate { get; set; }
        public DateTime BillToDate { get; set; }
        public decimal TotalAmount { get; set; }
        public DateTime BillCreatedDate { get; set; }
        public bool IsTrial { get; set; }
        public string BillState { get; set; }
        public int? PaymentStatusId { get; set; }
        public int OrganizationId { get; set; }
        public string OrganizationName { get; set; }
        public int LicenseTypeId { get; set; }
        public string LicenseTypeName { get; set; }
        public string OrganizationPhoneNumber { get; set; }
        public bool? IsDueBill { get; set; }
        public int OrgOwnerId { get; set; }
        public int AssignedTeamLicenseCoachUserId { get; set; }
        public string FullName { get; set; }
        public string UserEmail { get; set; }
        public string OrgEmail { get; set; }
        public string BillingAddress1 { get; set; }
        public string BillingAddress2 { get; set; }
        public string BillingPhoneNumber { get; set; }
        public string BillingCountry { get; set; }
        public string BillingCountryTwoLetterIsoCode { get; set; }
        public string BillingStateProvince { get; set; }
        public string BillingEmailAddress { get; set; }
        public string BillingCity { get; set; }
        public string BillingZipPostalCode { get; set; }

        public string OrganizationAddress1 { get; set; }
        public string OrganizationAddress2 { get; set; }
        public string OrganizationCountry { get; set; }
        public string OrganizationCountryTwoLetterIsoCode { get; set; }
        public string OrganizationStateProvince { get; set; }
        public string OrganizationEmailAddress { get; set; }
        public string OrganizationCity { get; set; }
        public string OrganizationZipPostalCode { get; set; }
        public string PaymentFrequency { get; set; }


    }
    public class OrgLicensePackageListModel
    {
        public int OrgLicenseBillDtlId { get; set; }
        public string BillFor { get; set; }
        public int Quantity { get; set; }
        public decimal TotalAmount { get; set; }
        public string BillDescription { get; set; }
    }

    public class OrgLicenseBillDetailResponseModel
    {
        public OrgLicenseBillDetailResponseModel()
        {
            OrgLicenseBillDetail = new OrgLicenseBillDetailModel();
            OrgLicensePackageList = new List<OrgLicensePackageListModel>();
        }
        public OrgLicenseBillDetailModel OrgLicenseBillDetail { get; set; }
        public List<OrgLicensePackageListModel> OrgLicensePackageList { get; set; }
    }
    public class OrgLicenseBillToBePaid
    {
        public int Id { get; set; }
        public bool HasCreditCard { get; set; }
        public string LookupName { get; set; }
        public int? AssignedToUserId { get; set; }
        public int? OrganizationId { get; set; }
    }

    public class OrgLicenseAdvanceToBeImplement
    {
        public int OrgLicenseAdvanceId { get; set; }
        public int OrgLicenseId { get; set; }
        public string ForPurpose { get; set; }
    }

    public class OrgLicensePaymentSpModel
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

    public class OrgLicensePendingBill
    {
        public int BillId { get; set; }
        public int OrganizationId { get; set; }
        [Display(Name = "Organization")]
        public string OrganizationName { get; set; }
        [Display(Name = "Bill From")]
        public DateTime BillFromDate { get; set; }
        [Display(Name = "Bill To")]
        public DateTime BillToDate { get; set; }
        [Display(Name = "Total")]
        public decimal TotalAmount { get; set; }
    }
    public class OrgLicensePendingBillPayModel
    {
        [StoredProcAttributes.Name("BillId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int BillId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("PaymentGuid")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string PaymentGuid { get; set; }

        [StoredProcAttributes.Name("PaymentMethod")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string PaymentMethod { get; set; }

        [StoredProcAttributes.Name("ChequeNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ChequeNumber { get; set; }

        [StoredProcAttributes.Name("BillTotal")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal BillTotal { get; set; }

        [StoredProcAttributes.Name("Remarks")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Remarks { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("IsSystemRequest")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool IsSystemRequest { get; set; }

        [StoredProcAttributes.Name("PaymentStatusId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PaymentStatusId { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(200)]
        public string MsgText { get; set; }
    }

    public class OrgLicensePaidAmountRefund
    {
        [StoredProcAttributes.Name("OrgLicensePaymentId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrgLicensePaymentId { get; set; }

        [StoredProcAttributes.Name("PaymentGUID")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(512)]
        public string PaymentGUID { get; set; }

        [StoredProcAttributes.Name("RefundedAmount")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal RefundedAmount { get; set; }

        [StoredProcAttributes.Name("RefundRemarks")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string RefundRemarks { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("AuthorizationTransactionCode")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string AuthorizationTransactionCode { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(200)]
        public string MsgText { get; set; }
    }


    public class OrgLicensePaidBill
    {
        [Display(Name = "Organization Name")]
        public string OrganizationName { get; set; }

        [Display(Name = "From Date")]
        public DateTime BillFromDate { get; set; }

        [Display(Name = "To Date")]
        public DateTime BillToDate { get; set; }

        [Display(Name = "Paid Amount")]
        public decimal PaidAmount { get; set; }

        [Display(Name = "Bill Amount")]
        public decimal BillAmount { get; set; }

        [Display(Name = "Paid Date")]
        public DateTime PaidDate { get; set; }

        [Display(Name = "Status")]
        public string PaymentStatus { get; set; }

        [Display(Name = "Payment By")]
        public string PaymentBy { get; set; }

        [Display(Name = "OrganizationId")]
        public int OrganizationId { get; set; }

        public int OrgLicenseBillId { get; set; }
        public decimal RefundedAmount { get; set; }
        public DateTime RefundedDate { get; set; }
        public string RefundRemarks { get; set; }
        public int OrgLicensePaymentId { get; set; }
        public object PaymentGUID { get; set; }
    }
    public class OrgLicenseUpdatePaidBill
    {
        [StoredProcAttributes.Name("LicensePaymentId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int LicensePaymentId { get; set; }

        [StoredProcAttributes.Name("PaymentType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string PaymentType { get; set; }

        [StoredProcAttributes.Name("ChequeNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ChequeNumber { get; set; }

        [StoredProcAttributes.Name("ChequeAmount")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal ChequeAmount { get; set; }

        [StoredProcAttributes.Name("CreditCardNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CreditCardNumber { get; set; }

        [StoredProcAttributes.Name("CreditCardAmount")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal CreditCardAmount { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(200)]
        public string MsgText { get; set; }
    }
    public class OrgLicenseNextBillPrviewInputModel
    {
        [StoredProcAttributes.Name("OrgLicenseId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrgLicenseId { get; set; }

        [StoredProcAttributes.Name("PPNPackageIds")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string PPNPackageIds { get; set; }

        [StoredProcAttributes.Name("NumberOfPlayers")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? NumberOfPlayers { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? RequestingUserId { get; set; }

        [StoredProcAttributes.Name("IsSystemUser")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool IsSystemUser { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(500)]
        public string MsgText { get; set; }
    }
    public class OrgLicenseChangeUpgradeInputModel
    {
        [StoredProcAttributes.Name("OrgLicenseId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrgLicenseId { get; set; }

        [StoredProcAttributes.Name("PPNPackageIds")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string PPNPackageIds { get; set; }

        [StoredProcAttributes.Name("NumberOfPlayers")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? NumberOfPlayers { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? RequestingUserId { get; set; }

        [StoredProcAttributes.Name("IsSystemUser")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool IsSystemUser { get; set; }


        [StoredProcAttributes.Name("ReturnPrimaryID")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
        public string ReturnPrimaryID { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(500)]
        public string MsgText { get; set; }
    }
    public class OrgLicenseNextBillPrviewModel
    {
        public DateTime NextBillFromDate { get; set; }
        public DateTime NextBillToDate { get; set; }
        public int? NextBillNumberOfPlayers { get; set; }
        public decimal? TotalPrice { get; set; }
        public decimal? NextBillTotalLicensePrice { get; set; }
        private object _nextBillPackage;
        public object NextBillPackage
        {
            get { return _nextBillPackage == null ? null : JsonConvert.DeserializeObject(_nextBillPackage.ToString()); }
            set { _nextBillPackage = value; }
        }
    }
    public class OrgLicenseSearchModel
    {
        public string SearchText { get; set; }
        public DateTime? FromDate { get; set; }
        public DateTime? ToDate { get; set; }
    }
    public class OrgLicenseCancelModel
    {
        [StoredProcAttributes.Name("OrgLicenseId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrgLicenseId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("IsSystemRequest")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool IsSystemRequest { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(200)]
        public string MsgText { get; set; }
    }
    public class OrgLicenseCancelResponseModel
    {
        public string OrganizationName { get; set; }
        public int UserId { get; set; }
        public string Username { get; set; }
        public string UserEmail { get; set; }
        public string LicenseTypeName { get; set; }
        public DateTime? InactivatedDate { get; set; }
    }
    public class OrgLicenseToBeDowngradeModel
    {
        public int OrganizationId { get; set; }
        public string OrganizationName { get; set; }
        public string OrganizationEmail { get; set; }
        public int OrgOwnerUserId { get; set; }
        public string OrgOwnerFullName { get; set; }
        public string OrgOwnerEmailAddress { get; set; }
        public int OrgLicenseBillId { get; set; }
        public bool? IsBillNotified { get; set; }
        public DateTime BillFromDate { get; set; }
        public DateTime BillToDate { get; set; }
        public decimal TotalAmount { get; set; }
        public DateTime? InActivatedDate { get; set; }
    }
    public class OrgLicenseDowngradeModel
    {
        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryId")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ReturnPrimaryId { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(200)]
        public string MsgText { get; set; }
    }
    public class OrgTrialLicenseExtendModel
    {
        [StoredProcAttributes.Name("LicenseId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int LicenseId { get; set; }

        [StoredProcAttributes.Name("ExtendedTill")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime ExtendedTill { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(200)]
        public string MsgText { get; set; }
    }
}