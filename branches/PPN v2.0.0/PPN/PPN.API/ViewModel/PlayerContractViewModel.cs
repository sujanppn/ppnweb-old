using System;
using System.ComponentModel.DataAnnotations;

namespace PPN.API.ViewModel
{
    public class PlayerContractUpdateViewModel
    {
        public int OrgPlayerContractStatusId { get; set; }
        [Required]
        [Display(Name = "Organization")]
        public int? OrganizationId { get; set; }
        
        [Required]
        [Display(Name = "User")]
        public int UserId { get; set; }
        [Required]
        [Range(1, Int32.MaxValue, ErrorMessage = "Please Select Contract Status")]
        [Display(Name = "Contract Status")]
        public int? ContractStatusId { get; set; }
        [Required]
        [Display(Name = "Effective From-Date")]
        public DateTime? EffectiveDate { get; set; }
        [Required]
        [Display(Name = "Effective To-Date")]
        public DateTime? EffectiveToDate { get; set; }

        [Required]
        [Display(Name = "Renewal Date")]
        public DateTime? RenewalDate { get; set; }

        [MaxLength(2048)]
        public string Note { get; set; }
        [Required]
        [Display(Name = "Contract Price")]
        public decimal? ContractPrice { get; set; }
        [Required]
        [Range(1, Int32.MaxValue, ErrorMessage = "Please Select Contract Type")]
        [Display(Name = "Contract Type")]
        public int? OrgContractTypeId { get; set; }
        public bool IsMonthlyPayment { get; set; }
        public decimal? PaidAmount { get; set; }
        [Display(Name = "Contract Signed Date")]
        public DateTime? ContractSignedDate { get; set; }
        public bool? SendContract { get; set; }
        [MaxLength(2048)]
        [Display(Name = "Contract Doc Note")]
        public string ContractDocNote { get; set; }
        public bool IsMembershipContract { get; set; }
    }

    public class PlayerContractDocUpdateViewModel
    {
        public string ActionType { get; set; }
        public int OrgPlayerContractDocId { get; set; }
        public int OrgPlayerContractStatusId { get; set; }
        public string ContractFile { get; set; }
        public string ContractDocCode { get; set; }
        public string Notes { get; set; }
        public int RequestingUserId { get; set; }
    }

    public class ContractDocUploadViewModel
    {
        public int ContractId { get; set; }
        public string Notes { get; set; }
    }

    
}
