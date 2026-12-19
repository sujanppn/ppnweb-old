using System;
using System.ComponentModel.DataAnnotations.Schema;
using PPN.Entities.Models.Lookups;
using PPN.Entities.Models.Sports;
using Repository.Pattern.Ef6;

namespace PPN.Entities.Models.Organization
{
    public class OrgTeam : Entity
    {
        public int OrgTeamId { get; set; }
        public int OrganizationId { get; set; }
        public int SportsId { get; set; }
        public int TeamTypeId { get; set; }
        public string TeamName { get; set; }
        public string TeamColor { get; set; }
        public int? AgeGroupId { get; set; }
        public int PlayLevelId { get; set; }
        public int DivisionId { get; set; }
        public int? GoverningId { get; set; }
        public string Gender { get; set; }
        public bool IsActive { get; set; }
        public int CreatedBy { get; set; }
        public DateTime CreatedDate { get; set; }
        public int? UpdatedBy { get; set; }
        public DateTime? UpdatedDate { get; set; }
        public int? DeletedBy { get; set; }
        public DateTime? DeletedDate { get; set; }
        public string TeamMail { get; set; }
        public string TeamPhone { get; set; }

        [ForeignKey("OrganizationId")]
        public virtual OrganizationInfo Organization { get; set; }

        [ForeignKey("SportsId")]
        public virtual SportsType SportsType { get; set; }

        [ForeignKey("TeamTypeId")]
        public virtual TeamType TeamType { get; set; }

        [ForeignKey("AgeGroupId")]
        public virtual AgeGroup AgeGroup { get; set; }

        [ForeignKey("PlayLevelId")]
        public virtual PlayLevel PlayLevel { get; set; }

        [ForeignKey("DivisionId")]
        public virtual Division Division { get; set; }

        [ForeignKey("GoverningId")]
        public virtual GoverningBody GoverningBody { get; set; }

    }
}
