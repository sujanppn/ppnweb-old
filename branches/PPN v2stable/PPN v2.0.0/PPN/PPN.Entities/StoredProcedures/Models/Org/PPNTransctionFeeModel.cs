using System;
using System.ComponentModel.DataAnnotations;
using System.Data;
using CodeFirstStoredProcs;

namespace PPN.Entities.StoredProcedures.Models.Org
{
    public class PPNTransctionFeeModel
    {
        public int? PPNTranOrgCommissionId { get; set; }
        public int? PPNTransactionFeeId { get; set; }
        public decimal? UptoCost { get; set; }
        public decimal? TransactionFee { get; set; }
        public int? OrganizationId { get; set; }
        public string OrganizationName { get; set; }
        public decimal? OrgCommissionPercent { get; set; }

    }


    public class PPNTranOrgCommissionUpdateInput
    {

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("PPNTransactionFeeId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PPNTransactionFeeId { get; set; }

        [StoredProcAttributes.Name("PPNTranOrgCommissionId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PPNTranOrgCommissionId { get; set; }

        [StoredProcAttributes.Name("OrgCommissionPercent")]
        [StoredProcAttributes.ParameterType(SqlDbType.Money)]
        public decimal? OrgCommissionPercent { get; set; }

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
        [StoredProcAttributes.Size(100)]
        public string MsgText { get; set; }
    }


    public class PPNTransactionFee_UpdateInput
    {
        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("PPNTransactionFeeId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PPNTransactionFeeId { get; set; }

        [StoredProcAttributes.Name("UpToCost")]
        [StoredProcAttributes.ParameterType(SqlDbType.Money)]
        public decimal? UpToCost { get; set; }

        [StoredProcAttributes.Name("TransactionFee")]
        [StoredProcAttributes.ParameterType(SqlDbType.Money)]
        public decimal? TransactionFee { get; set; }


        [StoredProcAttributes.Name("OrgCommissionPercent")]
        [StoredProcAttributes.ParameterType(SqlDbType.Money)]
        public decimal? OrgCommissionPercent { get; set; }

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
        [StoredProcAttributes.Size(100)]
        public string MsgText { get; set; }

    }


    public class EventAmountCollectedModel
    {
        public Int64 EventMetaId { get; set; }
        public string EventTitle { get; set; }
        public string Location { get; set; }
        public decimal? FeeAmount { get; set; }
        public decimal? AmountCollected { get; set; }
    }

    #region OrgPayment

    public partial class OrgPaymentUpdateInput
    {
        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("OrgPaymentId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int OrgPaymentId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("Amount")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Money)]
        public decimal Amount { get; set; }

        [StoredProcAttributes.Name("ReferenceFile")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ReferenceFile { get; set; }

        [StoredProcAttributes.Name("ReferenceFileCode")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ReferenceFileCode { get; set; }

        [StoredProcAttributes.Name("CreatedDate")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.DateTime)]
        public DateTime? CreatedDate { get; set; }

        [StoredProcAttributes.Name("CreatedBy")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? CreatedBy { get; set; }

        [StoredProcAttributes.Name("PaidBy")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? PaidBy { get; set; }

        [StoredProcAttributes.Name("PaidDate")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.DateTime)]
        public DateTime? PaidDate { get; set; }

        [StoredProcAttributes.Name("ApprovedBy")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? ApprovedBy { get; set; }

        [StoredProcAttributes.Name("ApprovedDate")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.DateTime)]
        public DateTime? ApprovedDate { get; set; }

        [StoredProcAttributes.Name("PaymentType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string PaymentType { get; set; }

        [StoredProcAttributes.Name("TransactionNo")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string TransactionNo { get; set; }

        [StoredProcAttributes.Name("BankName")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string BankName { get; set; }

        [StoredProcAttributes.Name("AccountName")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string AccountName { get; set; }

        [StoredProcAttributes.Name("BankBranchAddress")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string BankBranchAddress { get; set; }

        [StoredProcAttributes.Name("AccountNumber")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string AccountNumber { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryID")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
        public string ReturnPrimaryID { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(100)]
        public string MsgText { get; set; }

        [StoredProcAttributes.Name("EventPaymentIds")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string EventPaymentIds { get; set; }

          [StoredProcAttributes.Name("OrgMembershipPaymentIds")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string OrgMembershipPaymentIds { get; set; }


        

    }

    public class OrgPaymentFromPPNModel
    {

        public int OrgPaymentId { get; set; }
        public string OrganizationName { get; set; }
        public decimal Amount { get; set; }
        public int OrganizationId { get; set; }
        [Display(Name = "File")]
        public string ReferenceFile { get; set; }
        public string ReferenceFileCode { get; set; }
        public string PaidDateString { get; set; }
        public DateTime? PaidDate { get; set; }
        public DateTime? CreatedDate { get; set; }
        public string PaymentType { get; set; }

        [Display(Name = "Payment Type")]
        public string PaymentTypeName { get; set; }
        [Display(Name = "Transaction")]
        public string TransactionNo { get; set; }
        [Display(Name = "Bank")]
        public string BankName { get; set; }
        public string AccountName { get; set; }
        [Display(Name = "Branch")]
        public string BankBranchAddress { get; set; }
        public string AccountNumber { get; set; }
    }


    public class OrgPaymentPPNToOrgModel
    {
        public int OrgPaymentId { get; set; }
        public Int64 EventMetaId { get; set; }

        [Display(Name = "Paid Date")]
        public DateTime PaidDate { get; set; }

        [Display(Name = "Event")]
        public string EventTitle { get; set; }
        public int UserId { get; set; }
        public string Category { get; set; }
        public string ProfileImage { get; set; }
        [Display(Name = "Name")]
        public string PlayerName { get; set; }
        public string CardType { get; set; }
        public string PaymentMethodSystemName { get; set; }
        public string PaymentMethodDisplayName { get; set; }
        public decimal EventFee { get; set; }
        public decimal DiscountAmount { get; set; }

        [Display(Name = "Total Paid Amount")]
        public decimal TotalPaidAmt { get; set; }
        public decimal RefundedAmount { get; set; }
        public decimal TransactionFee { get; set; }
        public decimal CreditCardFee { get; set; }
        public decimal OrgCommission { get; set; }


        [Display(Name = "Amount")]
        public decimal Payable { get; set; }
        public Guid PaymentGUID { get; set; }
        public decimal MaxRefundAmount { get; set; }
        public int? EventPaymentId { get; set; }
        public bool IsGroupPayment { get; set; }
    }

    public partial class OrgPaymentDetailList_GetInput
    {
        [StoredProcAttributes.Name("OrgPaymentId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? OrgPaymentId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? RequestingUserId { get; set; }


        [StoredProcAttributes.Name("RootURL")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string RootURL { get; set; }

        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PageNumber { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PageSize { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool ShowAll { get; set; }

    }

    public partial class OrgPaymentAmount_GetInput
    {
        [StoredProcAttributes.Name("OrgPaymentId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? OrgPaymentId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? RequestingUserId { get; set; }

        [StoredProcAttributes.Name("StartDate")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.DateTime)]
        public DateTime? StartDate { get; set; }

        [StoredProcAttributes.Name("EndDate")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.DateTime)]
        public DateTime? EndDate { get; set; }

        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PageNumber { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PageSize { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool ShowAll { get; set; }

    }

    #endregion

}
