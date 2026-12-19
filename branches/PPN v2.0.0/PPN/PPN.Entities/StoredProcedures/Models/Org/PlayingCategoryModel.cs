using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PPN.Entities.StoredProcedures.Models.Org
{
    public class PlayingCategoryModel
    {
        public string ActionType { get; set; }
        public int PlayingCategoryId { get; set; }
        public int OrganizationId { get; set; }
        public int SportsId { get; set; }
        public int? AgeGroupId { get; set; }
        [Required]
        [Display(Name = "Team Skill Level")]
        public int? TeamSkillLevelId { get; set; }
        public string PlayingCategoryName { get; set; }
        public int MaxRosterSize { get; set; }
        public int MinRosterSize { get; set; }
        public bool IsActive { get; set; }
        [NotMapped]
        public int CreatedBy { get; set; }
        [NotMapped]
        public DateTime? CreatedDate { get; set; }
        [NotMapped]
        public int? UpdatedBy { get; set; }
        [NotMapped]
        public DateTime? UpdatedDate { get; set; }
        [NotMapped]
        public int? DeletedBy { get; set; }
        [NotMapped]
        public DateTime? DeletedDate { get; set; }
        [NotMapped]
        public int RequestingUserId { get; set; }
        [NotMapped]
        public int ReturnPrimaryID { get; set; }

        public string MsgType { get; set; }

        public string MsgText { get; set; }
    }

    public class PlayingCategoryEntModel
    {
        public int PlayingCategoryId { get; set; }
        public int OrganizationId { get; set; }
        public int? AgeGroupId { get; set; }
        public string GroupName { get; set; }
        public int TeamSkillLevelId { get; set; }
        public string TeamSkillName { get; set; }
        public string PlayingCategoryName { get; set; }
        public int MaxRosterSize { get; set; }
        public int MinRosterSize { get; set; }
        public bool UseSettingsToAll { get; set; }
        public bool IsActive { get; set; }
        public bool HasSettings { get; set; }
    }
}
