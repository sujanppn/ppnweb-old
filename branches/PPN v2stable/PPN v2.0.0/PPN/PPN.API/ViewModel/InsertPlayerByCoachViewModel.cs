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
        public string FirstName { get; set; }
        [Required]
        public string LastName { get; set; }
        [Required]
        public string PlayerEmail { get; set; }
        public int? HeightFeet { get; set; }
        public int? HeightInch { get; set; }
        public decimal? Weight { get; set; }
        public int? WeightUnitId { get; set; }
        public string ParentEmail1 { get; set; }
        public string ParentEmail2 { get; set; }
        public string PhoneNumber { get; set; }
        [Required]
        [Display(Name="Date of Birth")]
        public DateTime? DateofBirth { get; set; }
        public string Gender { get; set; }
        public bool SendNotify { get; set; }
        public Int16? Graduation { get; set; }
    }

   

}