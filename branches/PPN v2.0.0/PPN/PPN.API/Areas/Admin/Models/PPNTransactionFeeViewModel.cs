using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Web;

namespace PPN.API.Areas.Admin.Models
{

    public class PPNTranOrgCommissionUpdateViewModel
    {

        [Required]
        public int? OrganizationId { get; set; }
        public int? PPNTransactionFeeId { get; set; }
        public int? PPNTranOrgCommissionId { get; set; }
        [Required]
        public decimal? OrgCommissionPercent { get; set; }
    }

    public class PPNTransactionFeeViewModel
    {
        public int? PPNTransactionFeeId { get; set; }
        [Required]
        public decimal? UpToCost { get; set; }
        [Required]
        public decimal? TransactionFee { get; set; }
        public decimal? OrgCommissionPercent { get; set; }
    }

    public class PPNtoOrgPaymentViewModel
    {
        public int OrgPaymentAmountId { get; set; }
        public int OrganizationId { get; set; }

        //[Range(0.1, Double.MaxValue, ErrorMessage = "Amount must be greater than 0")]
        public decimal Amount { get; set; }
        public string FileName { get; set; }
        public string FileCode { get; set; }
        public DateTime? PaidDate { get; set; }
        public HttpPostedFileBase File { get; set; }
        public string PaymentType { get; set; }
        public string TransactionNo { get; set; }
        public string BankName { get; set; }
        public string AccountName { get; set; }
        public string BankBranchAddress { get; set; }
        public string AccountNumber { get; set; }
        public string EventPaymentIds { get; set; }
        public string OrgMembershipPaymentIds { get; set; }
    }

    public class SettlementViewModel {
        public int SettlementId { get; set; }
        [Display(Name ="Organization")]
        public int OrganizationId { get; set; }

        [Display(Name ="Amount")]
        public decimal Amount { get; set; }

        [Display(Name ="File Name")]
        public string FileName { get; set; }

        [Display(Name ="File Code")]
        public string FileCode { get; set; }

        [Display(Name ="Paid Date")]
        public DateTime? PaidDate { get; set; }
        public HttpPostedFileBase File { get; set; }

        [Display(Name ="Payment Type")]
        public string PaymentType { get; set; }

        [Display(Name ="Txn No.")]
        public string TransactionNo { get; set; }

        [Display(Name ="Bank Name")]
        public string BankName { get; set; }

        [Display(Name ="Account Name")]
        public string AccountName { get; set; }

        [Display(Name ="Branch Address")]
        public string BankBranchAddress { get; set; }

        [Display(Name ="Account No.")]
        public string AccountNumber { get; set; }

        public string ReservationPaymentIds { get; set; }
    }
}