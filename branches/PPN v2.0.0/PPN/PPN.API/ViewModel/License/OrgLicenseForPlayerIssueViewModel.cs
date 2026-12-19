using ExpressiveAnnotations.Attributes;
using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Xml.Serialization;

namespace PPN.API.ViewModel.License
{
    [XmlType(TypeName = "Users")]
    public class OrgLicenseForPlayerBulkUsers
    {
        public int? UserId { get; set; }
        public string Remarks { get; set; }
        public int? OrgLicenseForPlayerId { get; set; }
    }

    public class OrgLicenseForPlayerViewModel
    {
        public List<OrgLicenseForPlayerBulkUsers> Users { get; set; }
        public int? OrgLicenseId { get; set; }
        public DateTime? EffectiveFromDate { get; set; }
        public DateTime? EffectiveToDate { get; set; }
        public string ActionType { get; set; }

    }

    public class PlayerLicenseForOrgViewModel
    {
        [Required]
        public int? PlayerLicenseId { get; set; }
        public string Remarks { get; set; }
        [Required]
        public int? OrganizationId { get; set; }
    }
    public class OrgLicenseForPlayerIssueViewModel
    {
        [Required]
        [Display(Name = "OrgLicenseId")]
        public int? OrgLicenseId { get; set; }

        [Required]
        [Display(Name = "UserId")]
        public int? UserId { get; set; }

        [Required]
        [Display(Name = "Effective From Date")]
        public DateTime? EffectiveFromDate { get; set; }
        public string Remarks { get; set; }

    }
    public class OrgLicenseForPlayerTerminateViewModel
    {
        [Required]
        public int? OrgLicenseForPlayerId { get; set; }
        [Required]
        [Display(Name = "Effective To Date")]
        public DateTime? EffectiveToDate { get; set; }
        public string Remarks { get; set; }

    }


    public class PlayerLicenseRenewViewModel
    {
        [Required]
        public int? PlayerLicenseId { get; set; }
        public decimal? LicensePrice { get; set; }
        [Required]
        [Display(Name = "Effective From Date")]
        public DateTime? EffectiveFromDate { get; set; }

        [Display(Name = "Effective To Date")]
        public DateTime? EffectiveToDate { get; set; }
        public string Remarks { get; set; }
        public bool? IsUsedAsTrial { get; set; }
        public DateTime? PaidDate { get; set; }
        [Required]
        public int? TotalPeriodInMonth { get; set; }
        public bool? GenerateBill { get; set; }
        public string BillRemarks { get; set; }

        
    }

    //public class PlayerLicenseAddViewModel
    //{
    //    public decimal? LicensePrice { get; set; }
    //    [Required]
    //    [Display(Name = "Effective From Date")]
    //    public DateTime? EffectiveFromDate { get; set; }

    //    [Display(Name = "Effective To Date")]
    //    public DateTime? EffectiveToDate { get; set; }
    //    public string Remarks { get; set; }
    //    public bool? IsUsedAsTrial { get; set; }
    //    public DateTime? PaidDate { get; set; }
    //    [Required]
    //    public int? TotalPeriodInMonth { get; set; }
    //    public string PlayerLicenseName { get; set; }

    //    public int? UserId { get; set; }
    //    [Required]
    //    public int? LicenseTypeId { get; set; }
    //    public int? LicenseSubTypeId { get; set; }


    //}

    public class PlayerLicenseAddViewModel {
        public int PlayerLicenseId { get; set; }
        public int LicenseTypeId { get; set; }
        public string LicenseTypeName { get; set; }
        public string PaymentFrequency { get; set; }
        public int? ForOrganizationId { get; set; }
        public bool? IsTrial { get; set; }
        public decimal LicenseAmount { get; set; }

        public int? CardId { get; set; }
        [RequiredIf(@" CardId == null || CardId == 0", ErrorMessage = "Billing Address is required.")]
        public int? BillingAddressId { get; set; }
        public string CardType { get; set; }

        [RequiredIf(@"CardId == null || CardId == 0", ErrorMessage = "Card holder's name is required.")]
        public string CardHolderName { get; set; }

        [RequiredIf(@"CardId == null || CardId == 0", ErrorMessage = "Card number is required.")]
        public string CardNumber { get; set; }

        [RequiredIf(@"CardId == null || CardId == 0", ErrorMessage = "CardCvv2 is required.")]
        public string CardCvv2 { get; set; }

        [RequiredIf(@"CardId == null || CardId == 0", ErrorMessage = "Card expiration month is required.")]
        public string CardExpirationMonth { get; set; }

        [RequiredIf(@"CardId == null || CardId == 0", ErrorMessage = "Card expiration year is required.")]
        public string CardExpirationYear { get; set; }
    }

    /// <summary>
    /// Assign License to Player by 
    /// a coach having enterprise license.
    /// </summary>
    public class AssignLicenseToPlayerViewModel {
        public int? PlayerLicenseId { get; set; }
        public int OrganizationId { get; set; }
 
        public string UserIdCsv { get; set; }
    }

    public class LinkLicenseToOrganizationViewModel {
        public int PlayerLicenseId { get; set; }
        public int OrganizationId { get; set; }
    }


    public class PlyerHaveLicenseGetViewModel
    {
        public int OrganizationId { get; set; }
        public int PageNumber { get; set; }
        public int PageSize { get; set; }
        public bool ShowAll { get; set; }

    }

}