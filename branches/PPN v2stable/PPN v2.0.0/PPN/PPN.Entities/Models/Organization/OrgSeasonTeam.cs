using System;
using System.ComponentModel.DataAnnotations.Schema;
using Repository.Pattern.Ef6;

namespace PPN.Entities.Models.Organization
{
    public class OrgSeasonTeam : Entity
    {
        public int SeasonTeamId { get; set; }
        public string SeasonYear { get; set; }
        public int SeasonId { get; set; }
        public int OrgTeamId { get; set; }
        public string TeamCode { get; set; }
        public string TeamMail { get; set; }
        public string TeamPhone { get; set; }
        public string TeamColor{ get; set; }
        public bool AllowCreateRoster { get; set; }
        public DateTime RosterCreateDate { get; set; }
        public string RosterPhoto { get; set; }
        public bool IsActive { get; set; }
        public int CreatedBy { get; set; }
        public DateTime CreatedDate { get; set; }
        public int UpdatedBy { get; set; }
        public DateTime UpdatedDate { get; set; }
        public int DeletedBy { get; set; }
        public DateTime DeletedDate { get; set; }
        public string TeamName { get; set; }

        [ForeignKey("SeasonId")]
        public virtual OrgSeason Season { get; set; }
        [ForeignKey("OrgTeamId")]
        public virtual OrgTeam Team { get; set; }
    }
}
