using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using PPN.Entities.StoredProcedures.Models.Lookup;

namespace PPN.API.Models.Organization
{
    public class RecruitingCoachModel
    {
        public int RecruitingCoachId { get; set; }
        [Required(ErrorMessage = "Coach Name is required.")]
        public string CoachName { get; set; }
        [Required]
        public int? OrganizationId { get; set; }
        public string Address { get; set; }

        public string PhoneNo { get; set; }
        [Required(ErrorMessage = "The Email Address is required.")]
        [EmailAddress(ErrorMessage = "Invalid Email Address.")]
        public string Email { get; set; }
        public string Institute { get; set; }
        public int? DesignationId { get; set; }
        public string DesignationName { get; set; }
        public int? SportsId { get; set; }
        public string SportsName { get; set; }
        public string Notes { get; set; }
    }

    public class RecruitingCoachModel_Pagination
    {
        public List<RecruitingCoachModel> RecruitingCoachList { get; set; }
        public Pagination Pagination { get; set; }
    }
}