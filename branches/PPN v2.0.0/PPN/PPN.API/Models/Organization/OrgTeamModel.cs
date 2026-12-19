using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Web;
using PPN.Entities.Models.Lookups;
using PPN.Entities.Models.Sports;

namespace PPN.API.Models.Organization
{
    public class OrgTeamModel
    {
        public int OrgTeamId { get; set; }
        [Required]
        public int OrganizationId { get; set; }
        [Required]
        public int SportsId { get; set; }
        [Required]
        public int TeamTypeId { get; set; }
        [Required]
        [Display(Name = "Team Name")]
        public string TeamName { get; set; }
        public string TeamColor { get; set; }
        public int? AgeGroupId { get; set; }
        [Required]
        public int PlayLevelId { get; set; }
        [Required]
        public int DivisionId { get; set; }
        public int? GoverningId { get; set; }
        [Required]
        public string Gender { get; set; }
        public bool IsActive { get; set; }
        //[Required]
        public string TeamMail { get; set; }
       /// [Required]
        public string TeamPhone { get; set; }
        public string SportsName { get; set; }
        public string TeamTypeName { get; set; }
        public string PlayLevelName { get; set; }
        public string DivisionName { get; set; }
    }

    public class OrgTeamLookUpModel
    {
        public virtual List<SelectModel> TeamTypes { get; set; }
        public virtual List<SelectModel> SportsTypes { get; set; }
        public virtual List<SelectModel> PlayLevels { get; set; }
        public virtual List<SelectModel> Divisions { get; set; }
        public virtual List<SelectModel> AgeGroup { get; set; }
    }

}