using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Web;

namespace PPN.API.ViewModel
{
    public class OrgOccasion_InputViewModel
    {
        public string OccasionName { get; set; }
        public DateTime StartDate { get; set; }
        public DateTime EndDate { get; set; }
        public int OrganizationId { get; set; }
    }

    public class OrgOccasion_UpdateViewModel
    {
        public int? OrgOccasionId { get; set; }
        [Required(ErrorMessage = "Holiday name is required.")]
        public string OccasionName { get; set; }
        [Required(ErrorMessage = "Select days is required.")]
        public DateTime StartDate { get; set; }
        public DateTime? EndDate { get; set; }
        [Required(ErrorMessage = "Is holiday is required.")]
        public bool? IsHoliday { get; set; }
        public string Description { get; set; }
        public string ColorCode { get; set; }
        [Required(ErrorMessage = "Organization is required.")]
        public int OrganizationId { get; set; }
    }

    public class CopyOrgOccasion_InputViewModel
    {
        [Required(ErrorMessage = "Organization is required.")]
        public int OrganizationId { get; set; }
        [Required(ErrorMessage = "From year is required.")]
        public int FromYear { get; set; }
        [Required(ErrorMessage = "To year is required.")]
        public int ToYear { get; set; }
    }
}