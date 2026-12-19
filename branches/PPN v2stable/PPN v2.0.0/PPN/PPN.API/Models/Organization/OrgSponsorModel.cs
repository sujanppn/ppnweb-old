using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Web;

namespace PPN.API.Models.Organization
{
    public class OrgSponsorModel
    {
        //   [Required]
        //[RegularExpression("^[0-9]{5}$", ErrorMessage = "Invalid format. Zip should be a 5 digit number.")]
        //[Display(Name = "Zip")]

        public int SponsorId { get; set; }
        [Required]
        public int OrganizationId { get; set; }
        public int SeasonTeamId { get; set; }
        public string SeasonTeamName { get; set; }
        [Display(Name = "Sponsor Name")]
        [Required(ErrorMessage = "Sponsor Name is required.")]
        public string SponsorName { get; set; }
        [Display(Name = "Address")]
        [Required(ErrorMessage = "Address is required.")]
        public string SponsorAddress { get; set; }
        [Required(ErrorMessage = "Email is required.")]
        [EmailAddress]
        public string Email { get; set; }
        public string PhoneNumber { get; set; }
        public string ContactPerson { get; set; }
        public decimal? Amount { get; set; }

    }
}