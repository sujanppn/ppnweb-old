using System;
using System.Collections.Generic;
using System.Data;
using CodeFirstStoredProcs;
using Newtonsoft.Json;
using PPN.Entities.StoredProcedures.Models.Lookup;

namespace PPN.Entities.StoredProcedures.Models.Org
{
    public class OrgMemberShipFeeCategoryInputModel
    {

        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("OrgMemberShipFeeCategoryId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? OrgMemberShipFeeCategoryId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("FeeCategory")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string FeeCategory { get; set; }

        [StoredProcAttributes.Name("ShortName")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ShortName { get; set; }

        [StoredProcAttributes.Name("MonthlyFeeAmount")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Decimal)]
        public decimal? MonthlyFeeAmount { get; set; }

        [StoredProcAttributes.Name("YearlyFeeAmount")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Decimal)]
        public decimal? YearlyFeeAmount { get; set; }

        [StoredProcAttributes.Name("IsActive")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool? IsActive { get; set; }




        [StoredProcAttributes.Name("MonthlyBaseAmount")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Decimal)]
        public decimal? MonthlyBaseAmount { get; set; }

        [StoredProcAttributes.Name("YearlyBaseAmount")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Decimal)]
        public decimal? YearlyBaseAmount { get; set; }

        [StoredProcAttributes.Name("TCandCCPaidByPlayer")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool? TCandCCPaidByPlayer { get; set; }


        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int RequestingUserId { get; set; }


        [StoredProcAttributes.Name("HasFixedBillingDay")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool? HasFixedBillingDay { get; set; }

        [StoredProcAttributes.Name("MonthDayToBill")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? MonthDayToBill { get; set; }



        [StoredProcAttributes.Name("ReturnPrimaryID")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Size(20)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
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

    public class OrgMemberShipFeeCategoryGetInputModel
    {

        [StoredProcAttributes.Name("OrgMembershipFeeCategoryId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrgMembershipFeeCategoryId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? RequestingUserId { get; set; }

        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PageNumber { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PageSize { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int ShowAll { get; set; }
    }

    public class OrgMemberShipFeeCategoryPaginationModel : PaginationModel
    {
        public List<OrgMemberShipFeeCategoryModel> OrgMemberShipFeeCategory { get; set; }
    }

    public class MemmberShipTotalCalcModel
    {
        public decimal? TotalMonthlyFeeAmount { get; set; }
        public decimal? TotalYearlyFeeAmount { get; set; }
        public int? TotalActiveMemberCount { get; set; }
        public decimal? TotalAmt { get; set; }
        public decimal? TotalRevenueCurrentMonth { get; set; }
        public decimal? TotalRevenueCurrentYear { get; set; }
    }

    public class OrgMemberShipFeeCategoryModel
    {
        public int OrgMemberShipFeeCategoryId { get; set; }
        public int OrganizationId { get; set; }
        public string FeeCategory { get; set; }
        public string ShortName { get; set; }
        public decimal? MonthlyFeeAmount { get; set; }
        public decimal? YearlyFeeAmount { get; set; }
        public bool IsActive { get; set; }
        public int? ActiveMemberCount { get; set; }
        public string OrganizationName { get; set; }
        //MonthlyBaseAmount, YearlyBaseAmount, TCandCCPaidByPlayer
        public decimal? MonthlyBaseAmount { get; set; }
        public decimal? YearlyBaseAmount { get; set; }
        public bool TCandCCPaidByPlayer { get; set; }

        public bool? HasFixedBillingDay { get; set; }
        public Int16? MonthDayToBill { get; set; }
        public string InfoMessage { get; set; }
    }

    public class OrgMembershipRegistrationInputModel
    {

        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("OrgMembershipRegistrationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? OrgMembershipRegistrationId { get; set; }

        [StoredProcAttributes.Name("OrgMemberShipFeeCategoryId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int OrgMemberShipFeeCategoryId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("NumberOfInstallment")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? NumberOfInstallment { get; set; }

        [StoredProcAttributes.Name("UserIds")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string UserIds { get; set; }

        [StoredProcAttributes.Name("MembershipTypeId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.SmallInt)]
        public int MembershipTypeId { get; set; }

        [StoredProcAttributes.Name("MembershipFee")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Decimal)]
        public decimal? MembershipFee { get; set; }

        [StoredProcAttributes.Name("DiscountAmt")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Decimal)]
        public decimal? DiscountAmt { get; set; }

        [StoredProcAttributes.Name("TaxAmt")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Decimal)]
        public decimal? TaxAmt { get; set; }

        [StoredProcAttributes.Name("TotalAmt")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Decimal)]
        public decimal? TotalAmt { get; set; }

        [StoredProcAttributes.Name("EffectiveDate")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.DateTime)]
        public DateTime? EffectiveDate { get; set; }

        [StoredProcAttributes.Name("EffectiveToDate")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.DateTime)]
        public DateTime? EffectiveToDate { get; set; }

        [StoredProcAttributes.Name("GenerateNextBillOnSetByCoach")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.DateTime)]
        public DateTime? GenerateNextBillOnSetByCoach { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("TCandCCPaidByPlayer")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool TCandCCPaidByPlayer { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryID")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Size(20)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        public string ReturnPrimaryID { get; set; }

        [StoredProcAttributes.Name("ReturnMembershipBillId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Size(20)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        public string ReturnMembershipBillId { get; set; }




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

        [StoredProcAttributes.Name("AutoCancelMembership")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool? AutoCancelMembership { get; set; }

        [StoredProcAttributes.Name("BillDueDateXML")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string BillDueDateXML { get; set; }


    }



    public class OrgMembershipUnverifiedBillCancelSPInputModel
    {

        [StoredProcAttributes.Name("OrgMembershipPaymentId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int OrgMembershipPaymentId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int RequestingUserId { get; set; }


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

    public class OrgMemberGetCommon_InputModel
    {
        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("OrgMemberShipFeeCategoryId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrgMemberShipFeeCategoryId { get; set; }

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? UserId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? RequestingUserId { get; set; }


        [StoredProcAttributes.Name("SearchText")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.NVarChar)]
        public string SearchText { get; set; }


        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PageNumber { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PageSize { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int ShowAll { get; set; }

        [StoredProcAttributes.Name("RootURL")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string RootURL { get; set; }

    }

    public class OrgMemberGetDetail_InputModel
    {
        [StoredProcAttributes.Name("OrgMembershipRegistrationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrgMembershipRegistrationId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? UserId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }
    }

    public class OrgMemberListPaginationModel : PaginationModel
    {
        public List<OrgMemberListModel> OrgMemberList { get; set; }
    }


    public class OrgMembershipLookupModel
    {
        public List<OrgMembershipLookup> OrgMembershipLookupList { get; set; }
    }
    public class OrgMembershipLookup
    {
        public int? OrganizationId { get; set; }
        public string OrganizationName { get; set; }
        public string UserFullName { get; set; }
    }
    public class OrgMemberListModel
    {
        public int OrgMembershipRegistrationId { get; set; }
        public bool IsSuspended { get; set; }
        public int OrganizationId { get; set; }
        public string OrganizationName { get; set; }
        public int UserId { get; set; }
        public string UserFullName { get; set; }
        public int OrgMembershipFeeCategoryId { get; set; }
        public string FeeCategory { get; set; }
        public int MembershipTypeId { get; set; }
        public string MembershipTypeName { get; set; }
        public DateTime? EffectiveDate { get; set; }
        public DateTime? EffectiveToDate { get; set; }
        public decimal? MembershipFee { get; set; }
        public decimal? DiscountAmt { get; set; }
        public decimal? TaxAmt { get; set; }
        public decimal? TotalAmt { get; set; }
        public int? CreatedBy { get; set; }
        public DateTime? CreatedDate { get; set; }
        public DateTime? GenerateNextBillOn { get; set; }
        public string UserProfileImage { get; set; }
        public bool? AutoCancelMembership { get; set; }
        public int? CancelBy { get; set; }
        public string CancelByName { get; set; }
        public DateTime? CancelledDate { get; set; }
        public DateTime? CancelFrom { get; set; }
        public bool? HasPaymentLog { get; set; }

        public bool? TCandCCPaidByPlayer { get; set; }

        private object _billDueDates;

        public object BillDueDates
        {
            get { return _billDueDates == null ? null : JsonConvert.DeserializeObject(_billDueDates.ToString()); }
            set { _billDueDates = value; }
        }

    }

    public class OrgMembershipDetailModel
    {
        public int OrgMembershipRegistrationId { get; set; }
        public DateTime? GenerateNextBillOn { get; set; }
        public string InfoMessage { get; set; }
        public int OrganizationId { get; set; }
        public string OrganizationName { get; set; }
        public int UserId { get; set; }
        public string UserFullName { get; set; }
        public string UserEmail { get; set; }
        public int OrgMembershipFeeCategoryId { get; set; }
        public string FeeCategory { get; set; }
        public int MembershipTypeId { get; set; }
        public string MembershipTypeName { get; set; }
        public DateTime? EffectiveDate { get; set; }
        public DateTime? EffectiveToDate { get; set; }
        public decimal? MembershipFee { get; set; }
        public decimal? DiscountAmt { get; set; }
        public decimal? TaxAmt { get; set; }
        public decimal? TotalAmt { get; set; }
        public int? CreatedBy { get; set; }
        public int? OrgMembershipBillId { get; set; }
        public DateTime? BillFromDate { get; set; }
        public DateTime? BillToDate { get; set; }
        public decimal? BillAmount { get; set; }
        public bool? IsBillPaid { get; set; }
        public DateTime? CreatedDate { get; set; }
        public bool? AutoCancelMembership { get; set; }
        public int? CancelBy { get; set; }
        public string CancelByName { get; set; }
        public DateTime? CancelledDate { get; set; }
        public DateTime? CancelFrom { get; set; }
        public bool? HasPaymentLog { get; set; }
        public int? NumberOfInstallment { get; set; }
        public DateTime? AutomaticPaymentDate { get; set; }
        // public string BillDueDates { get; set; }
    }

    public class MembershipPaidDetailsModel
    {
        public string PaymentMethodSystemName { get; set; }
        public string Unverified { get; set; }
        public int OrgMembershipPaymentId { get; set; }
        public int PaymentStatusId { get; set; }
        public string PaymentStatusName { get; set; }
        public string PaymentStatusLookUpName { get; set; }
        public decimal? PaidBaseAmount { get; set; }
        public decimal? PaidAmount { get; set; }
        public decimal? RefundedAmount { get; set; }
        public DateTime PaidDate { get; set; }
    }


    public class OrgMembershipRefundNotificationModel
    {
        public int OrgMembershipPaymentId { get; set; }
        public decimal RefundAmount { get; set; }
        public DateTime RefundedDate { get; set; }
        public int? RefundedByUserId { get; set; }
        public string RefundedByUsername { get; set; }
        public string RefundedByUserEmail { get; set; }
        public int? OrgId { get; set; }
        public string OrganizationName { get; set; }

        public DateTime BillFromDate { get; set; }
        public DateTime BillToDate { get; set; }
        public decimal? BillAmount { get; set; }
        public decimal? TotalAmountPaidByPlayer { get; set; }
        public DateTime PaidDate { get; set; }
        public string RefundedToUserEmail { get; set; }
        public string FeeCategory { get; set; }
        public string OrgEmail { get; set; }

        public bool? AdminNotification { get; set; }
        public List<OrgAdminUserId> Admin { get; set; }
     
        public int? RefundedToUserId { get; set; }
        public string RefundedToUsername { get; set; }
       
    }

    public class OrgMembershipPayment_SpInputModel
    {

        [StoredProcAttributes.Name("OrgMembershipPaymentId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrgMembershipPaymentId { get; set; }

        [StoredProcAttributes.Name("OrgMembershipBillId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrgMembershipBillId { get; set; }

        //[StoredProcAttributes.Name("BillAmount")]
        //[StoredProcAttributes.ParameterType(SqlDbType.Money)]
        //public decimal? BillAmount { get; set; }

        [StoredProcAttributes.Name("PaidAmount")]
        [StoredProcAttributes.ParameterType(SqlDbType.Money)]
        public decimal? PaidAmount { get; set; }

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


        [StoredProcAttributes.Name("CheckNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CheckNumber { get; set; }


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

    //public class OrgMembershipPaidDetail_SpModel
    //{
    //    public int? OrgMembershipBillId { get; set; }
    //    public int? RequestingUserId { get; set; }
    //}

    public class OrgMembershipPaymentPartial_SpInputModel
    {
        [StoredProcAttributes.Name("OrgMembershipPaymentId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrgMembershipPaymentId { get; set; }

        [StoredProcAttributes.Name("OrgMembershipBillId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrgMembershipBillId { get; set; }

        [StoredProcAttributes.Name("PaidDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? PaidDate { get; set; }

        [StoredProcAttributes.Name("PaidBy")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PaidBy { get; set; }

        [StoredProcAttributes.Name("Remarks")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Remarks { get; set; }

        [StoredProcAttributes.Name("BaseAmount")]
        [StoredProcAttributes.ParameterType(SqlDbType.Money)]
        public decimal? BaseAmount { get; set; }

        [StoredProcAttributes.Name("PaidAmount")]
        [StoredProcAttributes.ParameterType(SqlDbType.Money)]
        public decimal? PaidAmount { get; set; }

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

        [StoredProcAttributes.Name("VatAmount")]
        [StoredProcAttributes.ParameterType(SqlDbType.Money)]
        public decimal? VatAmount { get; set; }

        [StoredProcAttributes.Name("CheckNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CheckNumber { get; set; }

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

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? RequestingUserId { get; set; }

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

    public class OrgMembershipBillDelete_SpInputModel
    {


        [StoredProcAttributes.Name("OrgMembershipBillId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrgMembershipBillId { get; set; }


        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? RequestingUserId { get; set; }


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

    public class OrgMembershipBillUpdate_SpInputModel
    {

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("OrgMembershipBillId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrgMembershipBillId { get; set; }

        [StoredProcAttributes.Name("DiscountAmt")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal DiscountAmt { get; set; }


        [StoredProcAttributes.Name("Remarks")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Remarks { get; set; }


        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? RequestingUserId { get; set; }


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

    public class OrgMembershipCashCheckPayment_SpInputModel
    {

        [StoredProcAttributes.Name("OrgMembershipPaymentId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrgMembershipPaymentId { get; set; }

        [StoredProcAttributes.Name("OrgMembershipBillId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrgMembershipBillId { get; set; }

        //[StoredProcAttributes.Name("BillAmount")]
        //[StoredProcAttributes.ParameterType(SqlDbType.Money)]
        //public decimal? BillAmount { get; set; }

        [StoredProcAttributes.Name("PaidAmount")]
        [StoredProcAttributes.ParameterType(SqlDbType.Money)]
        public decimal? PaidAmount { get; set; }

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

    public class OrgMembershipBillGetInputModel
    {
        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("OrgMemberShipFeeCategoryId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrgMemberShipFeeCategoryId { get; set; }

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? UserId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? RequestingUserId { get; set; }

        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PageNumber { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PageSize { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int ShowAll { get; set; }

        [StoredProcAttributes.Name("BillState")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string BillState { get; set; }


        [StoredProcAttributes.Name("BillFromDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? BillFromDate { get; set; }

        [StoredProcAttributes.Name("BillToDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? BillToDate { get; set; }

        [StoredProcAttributes.Name("SearchText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string SearchText { get; set; }
    }


    public class OrgMembershipBillGetInputPartialModel
    {
        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("OrgMembershipBillId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrgMembershipBillId { get; set; }


        [StoredProcAttributes.Name("OrgMemberShipFeeCategoryId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrgMemberShipFeeCategoryId { get; set; }

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? UserId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? RequestingUserId { get; set; }

        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PageNumber { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PageSize { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int ShowAll { get; set; }

        [StoredProcAttributes.Name("GetFor")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string GetFor { get; set; }


        [StoredProcAttributes.Name("BillFromDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? BillFromDate { get; set; }

        [StoredProcAttributes.Name("BillToDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? BillToDate { get; set; }

        [StoredProcAttributes.Name("SearchText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string SearchText { get; set; }
    }


    public class CashChequePayByCoachInputModel
    {


        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? UserId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? RequestingUserId { get; set; }

        [StoredProcAttributes.Name("ChequeNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ChequeNumber { get; set; }


        [StoredProcAttributes.Name("Amount")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal Amount { get; set; }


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

    public class OrgMembershipBillDetailModel
    {
        public int OrganizationId { get; set; }
        public string OrganizationName { get; set; }
        public string PlayerName { get; set; }
        public string PlayerEmail { get; set; }
        public string MembershipFeeCategory { get; set; }
        public string MembershipTypeName { get; set; }
        public DateTime? MembershipFromDate { get; set; }
        public DateTime? MembershipToDate { get; set; }
        public DateTime? BillFromDate { get; set; }
        public DateTime? BillToDate { get; set; }
        public decimal? MembershipFee { get; set; }
        public decimal? DiscountAmt { get; set; }
        public decimal? TaxAmt { get; set; }
        public decimal? TotalAmt { get; set; }
        public decimal? BillTotalAmt { get; set; }
        public decimal? PaidAmount { get; set; }
        public DateTime? PaidDate { get; set; }
        public string Remarks { get; set; }
        public int UserId { get; set; }
        public int? OrgMembershipBillId { get; set; }
        public string PaymentMethodSystemName { get; set; }
        public decimal? PendingAmount { get; set; }
        public DateTime BillDueDate { get; set; }
        public string CardType { get; set; }
        public string CardName { get; set; }
        public string MaskedCreditCardNumber { get; set; }
        public string CaptureTransactionId { get; set; }

        public decimal? TransactionFee { get; set; }
        public decimal? CreditCardFee { get; set; }
        public bool TCandCCPaidByPlayer { get; set; }
    }




    public class OrgMembershipBillPaginationModel : PaginationModel
    {
        public List<OrgMembershipBillModel> OrgMembershipBill { get; set; }
    }

    public class OrgMembershipBillPartialPaginationModel : PaginationModel
    {
        public List<OrgMembershipBillPartialModel> OrgMembershipBill { get; set; }
    }
    public class OrgMembershipBillModel
    {
        public string OrganizationName { get; set; }
        public int OrganizationId { get; set; }
        public string PlayerName { get; set; }
        public string MembershipFeeCategory { get; set; }
        public string MembershipTypeName { get; set; }
        public DateTime? MembershipFromDate { get; set; }
        public DateTime? MembershipToDate { get; set; }
        public DateTime? BillFromDate { get; set; }
        public DateTime? BillToDate { get; set; }
        public decimal? MembershipFee { get; set; }
        public decimal? DiscountAmt { get; set; }
        public decimal? TaxAmt { get; set; }
        public decimal? TotalAmt { get; set; }
        public decimal? BillTotalAmt { get; set; }
        public decimal? PaidAmount { get; set; }
        public DateTime? PaidDate { get; set; }
        public string Remarks { get; set; }
        public int? UserId { get; set; }
        public int? OrgMembershipBillId { get; set; }
        public string PaymentMethodSystemName { get; set; }
        public decimal? PendingAmount { get; set; }
        public DateTime? BillDueDate { get; set; }
        public DateTime? LastPaidDate { get; set; }
        public decimal? TransactionFee { get; set; }
        public decimal? CreditCardFee { get; set; }

        public decimal? PaidTransactionFee { get; set; }
        public decimal? PaidCreditCardFee { get; set; }
        public bool? HasCreditCard { get; set; }

        public string ErrorRemarks { get; set; }
        public int? PaymentTries { get; set; }
        public bool IsManualBill { get; set; }

        public int? PaymentStatusId { get; set; }
        public string PaymentStatusName { get; set; }
    }


    public class OrgMembershipBillPartialModel
    {
        public int? OrgMembershipBillId { get; set; }
        public string OrganizationName { get; set; }
        public int? UserId { get; set; }
        public string PlayerName { get; set; }
        public string MembershipFeeCategory { get; set; }
        public string MembershipTypeName { get; set; }
        public DateTime? MembershipFromDate { get; set; }
        public DateTime? MembershipToDate { get; set; }
        public bool? TCandCCPaidByPlayer { get; set; }
        public DateTime? BillFromDate { get; set; }
        public DateTime? BillToDate { get; set; }
        public decimal? MembershipFee { get; set; }
        public decimal? DiscountAmt { get; set; }
        public decimal? TaxAmt { get; set; }
        public decimal? TransactionFee { get; set; }
        public decimal? CreditCardFee { get; set; }
        public decimal? BillTotalAmt { get; set; }
        public DateTime? BillDueDate { get; set; }
        public string Remarks { get; set; }
        public bool? HasCreditCard { get; set; }
        public decimal? PaidBillAmount { get; set; }
        public decimal? UnverifiedAmount { get; set; }
        public decimal? RefundedAmount { get; set; }
        public decimal? BillDueAmount { get; set; }
        public string ErrorRemarks { get; set; }
        public int? PaymentTries { get; set; }
        public DateTime? LastPaidDate { get; set; }
        public bool IsManualBill { get; set; }
        public int OrganizationId { get; set; }
        public string PlayerEmail { get; set; }

        public decimal? CreditCardFeeForDueAmt { get; set; }
        public decimal? TransactionFeeForDueAmt { get; set; }
    }

    public class OrgMemberShipCancelInputModel
    {
        [StoredProcAttributes.Name("OrgMembershipRegistrationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrgMembershipRegistrationId { get; set; }

        [StoredProcAttributes.Name("DiscontinueFrom")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? DiscontinueFrom { get; set; }

        [StoredProcAttributes.Name("IsDelete")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsDelete { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? RequestingUserId { get; set; }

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

    public class OrgMemberShipInvoiceDateUpdateInputModel
    {
        [StoredProcAttributes.Name("OrgMembershipRegistrationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrgMembershipRegistrationId { get; set; }

        [StoredProcAttributes.Name("GenerateNextBillOn")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? GenerateNextBillOn { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? RequestingUserId { get; set; }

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

    public class OrgMemberShipResumeInputModel
    {
        [StoredProcAttributes.Name("OrgMembershipRegistrationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrgMembershipRegistrationId { get; set; }


        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? RequestingUserId { get; set; }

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
    public class OrgMembershipAssignNotificationModel
    {

        public string OrgName { get; set; }
        public string OrgMemberShipName { get; set; }
        public int? UserId { get; set; }
        public List<int> Receivers { get; set; }

    }

    public class OrgMembershipManualBillGeneratedNotificationModel
    {
        public string OrgName { get; set; }
        public string OrgMemberShipName { get; set; }
        public int? UserId { get; set; }
        public List<int> Receivers { get; set; }
        public DateTime BillFromDate { get; set; }
        public DateTime BillToDate { get; set; }
    }

    public class OrgMembershipBillGenerateInputModel
    {
        [StoredProcAttributes.Name("OrgMembershipRegistrationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int OrgMembershipRegistrationId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? RequestingUserId { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryID")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Size(20)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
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

    // Membership Auto Renew of members
    public class OrgMembershipGetMembersToBeAutoRenewedInputModel
    {
        [StoredProcAttributes.Name("OrgMembershipRegistrationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int OrgMembershipRegistrationId { get; set; }

        [StoredProcAttributes.Name("OrgMembershipFeeCategoryId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int OrgMembershipFeeCategoryId { get; set; }

        [StoredProcAttributes.Name("EffectiveToDate")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.DateTime)]
        public DateTime? EffectiveToDate { get; set; }

        [StoredProcAttributes.Name("AutoCancelMembership")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool? AutoCancelMembership { get; set; }

        [StoredProcAttributes.Name("MembershipTypeName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string MembershipTypeName { get; set; }

        [StoredProcAttributes.Name("CancelFrom")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.DateTime)]
        public DateTime? CancelFrom { get; set; }

    }

    public class OrgMembershipAutoRenewMembershipEndDateInputModel
    {
        [StoredProcAttributes.Name("OrgMembershipRegistrationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int OrgMembershipRegistrationId { get; set; }

        [StoredProcAttributes.Name("EffectiveToDate")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.DateTime)]
        public DateTime? EffectiveToDate { get; set; }

        [StoredProcAttributes.Name("MembershipTypeName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string MembershipTypeName { get; set; }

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

    public class PlayerOrgMembership
    {
        public int OrganizationId { get; set; }
        public string OrganizationName { get; set; }
        public string ProfilePhoto { get; set; }
        public int? OrgMembershipRegistrationId { get; set; }
        public string FeeCategoryName { get; set; }
        public decimal? MembershipFee { get; set; }
        public string MembershipTypeName { get; set; }
        public DateTime? CancelFrom { get; set; }
        public DateTime? CancelledDate { get; set; }
    }


    public class OrgMembershipPaymentSettingUpdate_SpInputModel
    {

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("EnableAutoPayment")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool? EnableAutoPayment { get; set; }

        [StoredProcAttributes.Name("EnableMultipleMembership")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool? EnableMultipleMembership { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int RequestingUserId { get; set; }
    }

    public class OrgMembershipPaymentSettingUpdateOutputModel
    {
        public string MsgType { get; set; }
        public string MsgText { get; set; }
    }

    public class OrgMembershipPaymentSettingGetOutputModel
    {
        public int OrgMembershipPaymentSettingId { get; set; }
        public int OrganizationId { get; set; }
        public bool EnableAutoPayment { get; set; }
        public bool EnableMultipleMembership { get; set; }
    }


    public class OrgMembershipPaymentSettingGet_SpInputModel
    {

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int RequestingUserId { get; set; }
    }

    public class OrgMembershipSuspend_InputModel
    {
        [StoredProcAttributes.Name("OrgMembershipRegistrationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrgMembershipRegistrationId { get; set; }

        [StoredProcAttributes.Name("IsSuspended")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsSuspended { get; set; }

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

        public class OrgMembershipBGManualInputModel
    {
        [StoredProcAttributes.Name("OrgMembershipRegistrationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int OrgMembershipRegistrationId { get; set; }

        [StoredProcAttributes.Name("FromDate")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Date)]
        public DateTime FromDate { get; set; }

        [StoredProcAttributes.Name("ToDate")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Date)]
        public DateTime ToDate { get; set; }

        [StoredProcAttributes.Name("BillAmount")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Money)]
        public decimal BillAmount { get; set; }

        [StoredProcAttributes.Name("Remarks")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string Remarks { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? RequestingUserId { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryID")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Size(20)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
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
}
