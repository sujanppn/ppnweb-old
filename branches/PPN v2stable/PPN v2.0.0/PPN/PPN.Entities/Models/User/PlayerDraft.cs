using System;
using System.ComponentModel.DataAnnotations.Schema;
using PPN.Entities.Models.Lookups;
using PPN.Entities.Models.Organization;
using PPN.Entities.Models.Sports;
using Repository.Pattern.Ef6;

namespace PPN.Entities.Models.User
{
    public class PlayerDraft: Entity
    {
        public int PlayerDraftId { get; set; }
        public int? OrganizationId { get; set; }
        public int? UserId { get; set; }
        public int? SportsId { get; set; }
        public short? DraftYear { get; set; }
        public string PreferredJerseyNumber { get; set; }
        public string DraftLeague { get; set; }
        public int? DraftPositionId { get; set; }
        public string DraftTeam { get; set; }
        public string Biography { get; set; }
        public bool IsActive { get; set; }
        public int? CreatedBy { get; set; }
        public DateTime? CreatedDate { get; set; }
        public int? UpdatedBy { get; set; }
        public DateTime? UpdatedDate { get; set; }
        public int? DeletedBy { get; set; }
        public DateTime? DeletedDate { get; set; }
        [ForeignKey("UserId")]
        public virtual UserInfo UserInfo { get; set; }
        [ForeignKey("SportsId")]
        public virtual SportsType SportsType { get; set; }
        [ForeignKey("DraftPositionId")]
        public virtual Position Position { get; set; }
        [ForeignKey("OrganizationId")]
        public virtual OrganizationInfo OrganizationInfo { get; set; }
    }
}
