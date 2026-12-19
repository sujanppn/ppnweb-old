using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using System.Web;

namespace PPN.API.ViewModel.SalesAgent
{

    public class SalesAgentCommissionSummaryParamViewModel
    {
        [Required]
        public DateTime? StartDate { get; set; }
        [Required]
        public DateTime? EndDate { get; set; }
    }

    public class SalesAgentCommissionPaymentHistoryParamViewModel
    {
        [Required]
        public int? OrgId { get; set; }
        [Required]
        public int? SalesAgentId { get; set; }
        public int? Year { get; set; }

    }
    public class CommissionTypeInputViewModelJson
    {
        public int Id { get; set; }
       public string Value { get; set; }
       public string CommissionPercent { get; set; }
       public string LookupName { get; set; }

    }

    public class CommissionTypeInputViewModel
    {
        public int Id { get; set; }
        [NotMapped]
        public bool Checked { get; set; }
        public decimal? CommissionPercent { get; set; }
        public string Value { get; set; }
    }
    public class SalesAgentAddViewModel
    {
        //Comma separated user ids
        public string UserIds { get; set; }

    }

    public class OrgSalesAgentUpdateModelViewModel
    {
        public int? OrgSalesAgentId { get; set; }
        public int SalesAgentId { get; set; }
        [Display(Name = "Organization")]
        [Required]
        public int OrganizationId { get; set; }
       
        public int? UserId { get; set; }

        [Display(Name = "Effective From")]
        public DateTime? EffectiveDate { get; set; }

        [Display(Name = "Effective To")]
        public DateTime? EffectiveToDate { get; set; }
        public string UserFullName { get; set; }
        public string OrganizationName { get; set; }
        public List<CommissionTypeInputViewModel> Commissions { get; set; }


    }

    public class SalesAgentPaymentHistoryViewModel
    {
        public int SalesAgentId { get; set; }
        public int OrganizationId { get; set; }
        public int Year { get; set; }
        public int? PageSize { get; set; }
        public int? PageNumber { get; set; }
        public bool? ShowAll { get; set; }
    }

    public class SalesAgentPaymentViewModel
    {
        public int PaymentId { get; set; }
        public int SalesAgentId { get; set; }
        [Display(Name = "Organization")]
        public int OrganizationId { get; set; }

        [Display(Name = "Amount")]
        public decimal Amount { get; set; }

        [Display(Name = "File Name")]
        public string FileName { get; set; }

        [Display(Name = "File Code")]
        public string FileCode { get; set; }

        [Display(Name = "Paid Date")]
        public DateTime? PaidDate { get; set; }
        public HttpPostedFileBase File { get; set; }

        [Display(Name = "Payment Type")]
        public string PaymentType { get; set; }

        [Display(Name = "Txn No.")]
        public string TransactionNo { get; set; }

        [Display(Name = "Bank Name")]
        public string BankName { get; set; }

        [Display(Name = "Account Name")]
        public string AccountName { get; set; }

        [Display(Name = "Branch Address")]
        public string BankBranchAddress { get; set; }

        [Display(Name = "Account No.")]
        public string AccountNumber { get; set; }
    }

    public class SalesAgentGetViewModel
    {
        [Display(Name = "Search Text")]
        public string SearchText { get; set; }
        public int? PageNumber { get; set; }
        public int? PageSize { get; set; }
        public int? ShowAll { get; set; }
    }

    public class OrgSalesAgentGetViewModel
    {
       
        [Required]
        public int? SalesAgentId { get; set; }
        public int? PageNumber { get; set; }
        public int? PageSize { get; set; }
        public int? ShowAll { get; set; }
        public int? OrganizationId { get; set; }
    }



}