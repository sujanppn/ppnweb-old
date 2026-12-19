using CodeFirstStoredProcs;
using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Data;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using Newtonsoft.Json;
using PPN.Entities.StoredProcedures.Models.Lookup;

namespace PPN.Entities.StoredProcedures.Models.SalesAgent
{
    #region Old Code

    public class SalesAgentDeleteModel
    {
        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int UserId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]

        public int RequestingUserId { get; set; }
        [StoredProcAttributes.Name("IsDelete")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool IsDelete { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Size(10)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Size(10)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        public string MsgText { get; set; }

    }
    public class SalesAgentGetInputModel: PaginationInputModel
    {

        [StoredProcAttributes.Name("SearchText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string SearchText { get; set; }

       

    }

    public class SalesAgentPagination : PaginationModel
    {
        public List<SalesAgentModel> SalesAgents { get; set; }
    }

   

    public class SalesAgentModel
    {
        public int SalesAgentId { get; set; }
        public int UserId { get; set; }
        [Display(Name = "Agent Name")]
        public string FullName { get; set; }
        public string UserEmail { get; set; }
        public string PhoneNumber { get; set; }
    }
    //public class SalesAgentDetailModel
    //{
    //    public int SalesAgentId { get; set; }
    //    [Display(Name = "Organization")]
    //    public int OrganizationId { get; set; }

    //    public int UserId { get; set; }

    //    [Display(Name = "Agent Name")]
    //    public string AgentName { get; set; }

    //    [Display(Name = "Commission (%)")]
    //    public decimal CommissionPercent { get; set; }

    //    [Display(Name = "Effective From")]
    //    public DateTime? EffectiveFrom { get; set; }

    //    [Display(Name = "Effective To")]
    //    public DateTime? EffectiveTo { get; set; }

    //    public string SelectedPackageIds { get; set; }
    //}
    public class PPNPackageModel
    {
        public int PackageId { get; set; }
        public string PackageName { get; set; }
    }
    public class SalesAgentPackageGetModel
    {
        //public SalesAgentPackageGetModel()
        //{
        //    SalesAgent = new SalesAgentDetailModel();
        //    PPNPackageList = new List<PPNPackageModel>();
        //}

        //public SalesAgentDetailModel SalesAgent { get; set; }

        //public List<PPNPackageModel> PPNPackageList { get; set; }
    }
   /* public class SalesAgentUpdateModel
    {
        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public int? UserId { get; set; }

        [StoredProcAttributes.Name("SalesAgentId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int SalesAgentId { get; set; }

        [StoredProcAttributes.Name("CommissionPercent")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal CommissionPercent { get; set; }

        [StoredProcAttributes.Name("EffectiveDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? EffectiveFrom { get; set; }

        [StoredProcAttributes.Name("EffectiveToDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? EffectiveTo { get; set; }

        [StoredProcAttributes.Name("PPNPackageIds")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string SelectedPackageIds { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryId")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Size(25)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        public string ReturnPrimaryId { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Size(10)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Size(10)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        public string MsgText { get; set; }
    }*/

    public class SalesAgentPaymentHistoryModel
    {
        public int SalesAgentId { get; set; }
        public int OrganizationId { get; set; }
        public int RequestingUserId { get; set; }
        public int Year { get; set; }
        public int PageSize { get; set; }
        public int PageNumber { get; set; }
        public bool ShowAll { get; set; }
    }
    public class SalesAgentPaymentDetailModel
    {
        public int MonthNumber { get; set; }
        [Display(Name = "Month")]
        public string MonthFullName { get; set; }
        [Display(Name = "Transaction")]
        public decimal? TransactionFee { get; set; }
        [Display(Name = "License")]
        public decimal? PPNLicense { get; set; }
       
        [Display(Name = "Paid Amount")]
        public decimal? PaidAmount { get; set; }
    }
    public class SalesAgentPaymentModel
    {

        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("OrgSalesAgentPaymentId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrgSalesAgentPaymentId { get; set; }

        [StoredProcAttributes.Name("OrgSalesAgentId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrgSalesAgentId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("Amount")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal Amount { get; set; }

        [StoredProcAttributes.Name("ReferenceFile")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ReferenceFile { get; set; }

        [StoredProcAttributes.Name("ReferenceFileCode")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ReferenceFileCode { get; set; }

        [StoredProcAttributes.Name("CreatedDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime CreatedDate { get; set; }

        [StoredProcAttributes.Name("CreatedBy")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int CreatedBy { get; set; }

        [StoredProcAttributes.Name("PaidBy")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PaidBy { get; set; }

        [StoredProcAttributes.Name("PaidDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime PaidDate { get; set; }

        [StoredProcAttributes.Name("ApprovedBy")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? ApprovedBy { get; set; }

        [StoredProcAttributes.Name("ApprovedDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? ApprovedDate { get; set; }

        [StoredProcAttributes.Name("PaymentType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string PaymentType { get; set; }

        [StoredProcAttributes.Name("PaymentStatusId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PaymentStatusId { get; set; }

        [StoredProcAttributes.Name("TransactionNo")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string TransactionNo { get; set; }

        [StoredProcAttributes.Name("BankName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string BankName { get; set; }

        [StoredProcAttributes.Name("AccountName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string AccountName { get; set; }

        [StoredProcAttributes.Name("BankBranchAddress")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string BankBranchAddress { get; set; }

        [StoredProcAttributes.Name("AccountNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string AccountNumber { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryID")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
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

    public class AgentCommissionSearchModel
    {
        public int AgentId { get; set; }
        public DateTime? StartDate { get; set; }
        public DateTime? EndDate { get; set; }
    }

    public class AgentCommissionTransactionSummaryWithListModel
    {
        public DateTime? StartDate { get; set; }
        public DateTime? EndDate { get; set; }
        public string AgentName { get; set; }
        public IEnumerable<SalesAgentTransactionSummaryModel> AgentCommissionTransactionSummaryModelList { get; set; }
    }

    public class AgentCommissionSummaryModel
    {
        public int SalesAgentId { get; set; }
        public int UserId { get; set; }
        public int OrganizationId { get; set; }
        [Display(Name = "Organization Name")]
        public string OrganizationName { get; set; }
        [Display(Name = "Event Fee")]
        public decimal EventFee { get; set; }
        [Display(Name = "Transaction Fee")]
        public decimal TransactionFee { get; set; }
        [Display(Name = "Credit Card Fee")]
        public decimal CreditCardFee { get; set; }
        [Display(Name = "Discount Amount")]
        public decimal DiscountAmount { get; set; }
        [Display(Name = "Checkout Price")]
        public decimal CheckoutPrice { get; set; }
        [Display(Name = "Refunded Amount")]
        public decimal RefundedAmount { get; set; }
        [Display(Name = "Last Paid On")]
        public DateTime LastPaidOn { get; set; }
        [Display(Name = "Commission (%)")]
        public decimal CommissionPercent { get; set; }
        [Display(Name = "Commission Amount")]
        public decimal CommissionAmount { get; set; }
    }


    public class SalesAgentTransactionSummaryModel
    {
        public int OrgSalesAgentId { get; set; }
        public int SalesAgentId { get; set; }
        public int UserId { get; set; }
        public int OrganizationId { get; set; }
        public string OrganizationName { get; set; }
        public decimal CommissionPercent { get; set; }
        public decimal? LicenseCommissionPercent { get; set; }
        public decimal? TxnCommissionPercent { get; set; }
        public DateTime? EffectiveDate { get; set; }
        public DateTime? EffectiveToDate { get; set; }
        public decimal TransactionFee { get; set; }
        public decimal EventFee { get; set; }
        public decimal CreditCardFee { get; set; }
        public decimal DiscountAmount { get; set; }
        public decimal PPNLicense { get; set; }
        public decimal Commission { get; set; }
    }


    public class AgentCommisionModel
    {
        [Display(Name = "Organization Name")]
        public string OrganizationName { get; set; }

        [Display(Name = "Event Title")]
        public string EventTitle { get; set; }

        [Display(Name = "Payment Method")]
        public string PaymentMethodSystemName { get; set; }

        [Display(Name = "Event Fee")]
        public decimal EventFee { get; set; }

        [Display(Name = "Transaction Fee")]
        public decimal TransactionFee { get; set; }

        [Display(Name = "Credit Card Fee")]
        public decimal CreditCardFee { get; set; }

        [Display(Name = "Discount Amount")]
        public decimal DiscountAmount { get; set; }

        [Display(Name = "Checkout Price")]
        public decimal CheckoutPrice { get; set; }

        [Display(Name = "Refunded Amount")]
        public decimal RefundedAmount { get; set; }

        [Display(Name = "Payment Status")]
        public string PaymentStatusName { get; set; }

        [Display(Name = "Paid Date")]
        public DateTime PaidDate { get; set; }

        [Display(Name = "Paid By")]
        public string PaidBy { get; set; }
    }
    #endregion


    public class SalesAgentAddModel
    {
        [StoredProcAttributes.Name("UserIds")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string UserIds { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Size(10)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Size(500)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        public string MsgText { get; set; }
    }

    #region V2 (After demo on 21st Sept, 2017, the commission module has been changed.)
    public class OrgSalesAgentUpdateModel
    {
        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("SalesAgentId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int SalesAgentId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("OrgSalesAgentId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrgSalesAgentId { get; set; }

        [StoredProcAttributes.Name("EffectiveDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? EffectiveDate { get; set; }

        [StoredProcAttributes.Name("EffectiveToDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? EffectiveToDate { get; set; }


        [StoredProcAttributes.Name("CommissionXml")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CommissionXml { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryId")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Size(25)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        public string ReturnPrimaryId { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Size(10)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Size(500)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        public string MsgText { get; set; }
    }
    public class CommissionTypeModel
    {
        public int Id { get; set; }
        public string Value { get; set; }
    }
    public class SalesAgentDetailModel
    {
        public int SalesAgentId { get; set; }
        [Display(Name = "Organization")]
        public int OrganizationId { get; set; }
        public int UserId { get; set; }

        [Display(Name = "Agent Name")]
        public string AgentName { get; set; }

        [Display(Name = "Effective From")]
        public DateTime? EffectiveFrom { get; set; }

        [Display(Name = "Effective To")]
        public DateTime? EffectiveTo { get; set; }
        public string OrganizationName { get; set; }

        private object _salesAgentCommissionDtl;
        public object SalesAgentCommissionDtl
        {
            get { return _salesAgentCommissionDtl == null ? null : JsonConvert.DeserializeObject(_salesAgentCommissionDtl.ToString()); }
            set { _salesAgentCommissionDtl = value; }
        }
        [Display(Name = "Commission(%)")]
        public string SalesAgentCommissionStr { get; set; }

    }
    public class SalesAgentCommissionTypeGetModel
    {
        public SalesAgentCommissionTypeGetModel()
        {
            SalesAgent = new SalesAgentDetailModel();
            CommissionTypeList = new List<CommissionTypeModel>();
        }

        public SalesAgentDetailModel SalesAgent { get; set; }
        public List<CommissionTypeModel> CommissionTypeList { get; set; }
    }

    public class OrgSalesAgentWithPackages : OrgSalesAgentModel
    {

        public string SalesAgentCommissionStr { get; set; }

        private object _pPNPackageJson;
        public object PPNPackageJson
        {
            get { return _pPNPackageJson == null ? null : JsonConvert.DeserializeObject(_pPNPackageJson.ToString()); }
            set { _pPNPackageJson = value; }
        }
    }
    public class OrgSalesAgentModel
    {
        public int UserId { get; set; }
        public int SalesAgentId { get; set; }
        public int OrgSalesAgentId { get; set; }
        public string UserFullName { get; set; }
        public int OrganizationId { get; set; }
        public string OrganizationName { get; set; }
        public DateTime? EffectiveDate { get; set; }
        public DateTime? EffectiveToDate { get; set; }
       
       
    }
    public class OrgSalesAgentGetInputModel: PaginationInputModel
    {

        [StoredProcAttributes.Name("OrgSalesAgentId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrgSalesAgentId { get; set; }

        [StoredProcAttributes.Name("SalesAgentId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int SalesAgentId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int UserId { get; set; }
        
    }
    public class OrgSalesAgentPagination : PaginationModel
    {
        public List<OrgSalesAgentWithPackages> SalesAgents { get; set; }
    }
    public class OrgSalesAgentCommissionPackage
    {
        public int CommissionTypeId { get; set; }
        public string CommissionType { get; set; }
        public string CommissionTypeLookupName { get; set; }
        public decimal CommissionPercent { get; set; }
    }

    public class OrgSalesAgentDetailModel: OrgSalesAgentModel
    {
        public List<OrgSalesAgentCommissionPackage> Packages { get; set; }
    }


    #endregion
}
