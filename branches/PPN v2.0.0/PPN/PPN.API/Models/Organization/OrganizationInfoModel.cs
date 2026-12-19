using System.ComponentModel.DataAnnotations;

namespace PPN.API.Models.Organization
{
    public class OrganizationInfoModel
    {
        public string ProfilePhoto { get; set; }
        [Required]
        [Display(Name = "Organization Name")]
        public string OrganizationName { get; set; }
        [Display(Name = "PPN Domain Name")]
        public string PPNDomain { get; set; }
        [Required]
        [EmailAddress]
        [Display(Name = "Email Address")]
        public string EmailAddress { get; set; }
        public string TaxID { get; set; }

        [Required]
        [Display(Name = "Sport Type")]
        public int? SportsId { get; set; }
        
        [Display(Name = "Street Number")]
        public string StreetNumber { get; set; }
        [Required]
        [Display(Name = "Street Adderss")]
        public string StreetAdderss { get; set; }

        [Required(ErrorMessage = "Zip is required.")]
        //[StringLength(5, ErrorMessage = "Zip cannot be longer than 5 characters.")]
        //[RegularExpression(@"^\d{5}(?:[-\s]\d{4})?$", ErrorMessage = "Invalid Zip")]
        public string Zip { get; set; }
        [Required]
        public string City { get; set; }
        public int? StateId { get; set; }
        [Required]
        public int? CountryId { get; set; }
        public string PhoneNumber { get; set; }

        public int OrganizationId { get; set; }
        public string PrimaryColor { get; set; }
        public string SecondaryColor { get; set; }
        [Display(Name = "Organization Type")]
        [Required(ErrorMessage = "Organization Type Required")]
        public int? OrganizationTypeId { get; set; }
        public string Website { get; set; }
        public string GoverningOrganization { get; set; }
        public string League { get; set; }
        public string TimeZone { get; set; }
        public int? ParentId { get; set; }
        public string BrandImage { get; set; }
        [StringLength(2000)]
        [Display(Name = "Introduction")]
        public string OrgIntroduction { get; set; }

        [StringLength(500)]
        [Display(Name = "Organization Footer")]
        public string OrgFooter { get; set; }

        public bool? IsSubOrganization { get; set; }


    }

    public class OrgCoachesParamModel
    {
        [Display(Name = "Organization")]
        [Required(ErrorMessage = "Invalid Organization")]
        public int? Id { get; set; }
        public bool ShowTerminatedCoaches { get; set; }
        public string SearchText { get; set; }
        public string Field { get; set; }
        public string Direction { get; set; }
        public int? Page { get; set; }
        public int? PageSize { get; set; }
    }

    public class CoachOrgTeamsParamModel
    {
        [Display(Name = "Organization")]
        [Required(ErrorMessage = "Invalid Organization")]
        public int? Id { get; set; }
        public int? CoachId { get; set; }
        public string Field { get; set; }
        public string Direction { get; set; }
        public int? Page { get; set; }
        public int? PageSize { get; set; }
    }

    public class PlayerTrackerParamModel
    {
        public int? OrganizationId { get; set; }
        public int? SeasonId { get; set; }
        public int? SeasonTeamId { get; set; }
        public string SearchText { get; set; }
        public string PlayerName { get; set; }
        public string Field { get; set; }
        public string Dir { get; set; }
        public int? Page { get; set; }
        public int? PageSize { get; set; }
        public bool? IsOrgMemberOnly { get; set; }
    
    }

    public class PlayerTrackerEligibilityParamModel
    {
        public int? OrganizationId { get; set; }
        public int? SeasonId { get; set; }
        public int? SeasonTeamId { get; set; }
        public string PlayerName { get; set; }
        public string Field { get; set; }
        public string Dir { get; set; }
        public int? Page { get; set; }
        public int? PageSize { get; set; }
    }
}