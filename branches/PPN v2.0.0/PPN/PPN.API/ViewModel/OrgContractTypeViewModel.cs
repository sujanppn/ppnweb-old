using System.ComponentModel.DataAnnotations;

namespace PPN.API.ViewModel
{
    public class OrgContractTypeViewModel
    {
        public int ContractTypeId { get; set; }
        [Required]
        [Display(Name = "Organization")]
        public int? OrgId { get; set; }
        public decimal Cost { get; set; }
        public bool IsActive { get; set; }
        [Required]
        [Display(Name = "Contract Name")]
        public string ContractName { get; set; }
        //[Display(Name = "ContractFile")]
        //public string ContractFile { get; set; }

    }
}