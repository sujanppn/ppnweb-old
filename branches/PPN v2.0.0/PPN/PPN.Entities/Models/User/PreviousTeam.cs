using PPN.Entities.Models.Lookups;
using PPN.Entities.Models.Sports;
using Repository.Pattern.Ef6;
using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations.Schema;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Models.User
{
    public partial class PreviousTeam: Entity
    {
        public int PreviousTeamId { get; set; }
        public Nullable<int> UserId { get; set; }
        public string PrevOrganizationName { get; set; }
        public Nullable<int> PrevSportsId { get; set; }
        public Nullable<int> AgeLevelId { get; set; }
        public Nullable<int> TeamSkillLevelId { get; set; }
        public string PrevTeamName { get; set; }
        public string PrevCoachName { get; set; }
        public string CoachPhoneNumber { get; set; }
        //public Nullable<int> PrevPositionId { get; set; }
        public Nullable<int> VisibilityMode { get; set; }
        public bool IsActive { get; set; }
        public Nullable<int> CreatedBy { get; set; }
        public Nullable<DateTime> CreatedDate { get; set; }
        public Nullable<int> UpdatedBy { get; set; }
        public Nullable<DateTime> UpdatedDate { get; set; }
        public Nullable<int> DeletedBy { get; set; }
        public Nullable<DateTime> DeletedDate { get; set; }

        [ForeignKey("AgeLevelId")]
        public virtual AgeGroup AgeGroup { get; set; }
        [ForeignKey("TeamSkillLevelId")]
        public virtual TeamSkillLevel TeamSkillLevel { get; set; }
        //[ForeignKey("PrevPositionId")]
        //public virtual Position Position { get; set; }
        [ForeignKey("UserId")]
        public virtual UserInfo UserInfo { get; set; }
        [ForeignKey("PrevSportsId")]
        public virtual SportsType SportsType { get; set; }
        [ForeignKey("CreatedBy")]
        public virtual UserInfo CreatedByUserInfo { get; set; }
        [ForeignKey("UpdatedBy")]
        public virtual UserInfo UpdatedByUserInfo { get; set; }
        [ForeignKey("DeletedBy")]
        public virtual UserInfo DeletedByUserInfo { get; set; }
    }
}
