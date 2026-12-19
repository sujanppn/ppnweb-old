using ExpressiveAnnotations.Attributes;
using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Web;

namespace PPN.API.ViewModel
{
    public class InsertPlayerByCoachViewModel
    {
        [Required]
        public int? OrganizationId { get; set; }
        public int? SeasonId { get; set; }

        public int? OrgGroupId { get; set; }
        [Required]
        public int? UserStatusId { get; set; }
        [Required]
        [Display(Name = "First Name")]
        public string FirstName { get; set; }

        [Required]
        [Display(Name = "Username")]
        [StringLength(30, ErrorMessage = "The {0} must be {2} to {1} characters long.", MinimumLength = 3)]
        [RegularExpression("[A-Za-z0-9]*", ErrorMessage = "Username must be alphanumeric text and must not contain any space or special characters")]
        public string UserName { get; set; }

        [Required]
        [Display(Name = "Last Name")]
        public string LastName { get; set; }

        [Required]
        [Display(Name = "Email")]
        [DataType(DataType.EmailAddress)]
        [EmailAddress]
        public string PlayerEmail { get; set; }

        public int? HeightFeet { get; set; }
        public int? HeightInch { get; set; }
        public decimal? Weight { get; set; }
        public int? WeightUnitId { get; set; }
        public string ParentEmail1 { get; set; }
        public string ParentEmail2 { get; set; }
        [Display(Name = "Phone Number")]
        [Required(ErrorMessage = "Phone Number is Required")]
        public string PhoneNumber { get; set; }
        [Required]
        [Display(Name="Date of Birth")]
        public DateTime? DateofBirth { get; set; }
        public string Gender { get; set; }
        public bool SendNotify { get; set; }
        public Int16? Graduation { get; set; }
        public bool? DontSendEmail { get; set; }
    }

   

}