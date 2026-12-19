using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations.Schema;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using Repository.Pattern.Ef6;
using PPN.Entities.Models.Lookups;

namespace PPN.Entities.Models.Organization
{
    public class OrgInvitation : Entity
    {
        public int OrgInvitationId { get; set; }
        public Guid InvitationGuid { get; set; }
        public int OrganizationId { get; set; }
        public int? SeasonTeamId { get; set; }
        public string InviteeEmail { get; set; }
        public string InviteeName { get; set; }
        public DateTime InviteDate { get; set; }
        public DateTime ValidTill { get; set; }
        public DateTime? JoinDate { get; set; }
        public string InviteStatus { get; set; } //-- 'P' PENDING, 'A' ACCEPTED, 'C' CANCELLED
        //public string MemberType { get; set; }// -- 'PL' PLAYER, 'CO' COACH, 'TM' TEAM MANAGER, 'SP' SPONSOR
     //   public Int16 MemberTypeId { get; set; }
        public string JoinType { get; set; }// -- 'PL' PLAYER, 'CO' COACH, 'TM' TEAM MANAGER, 'SP' SPONSOR
        public string RegFeePaidBy { get; set; }//-- 'S' SELF, 'O' ORGANIZATION
      //  public int? CoachRoleId { get; set; }//from coach role table
        public bool IsActive { get; set; }
        public int CreatedBy { get; set; }
        public DateTime CreatedDate { get; set; }
        public int? UpdatedBy { get; set; }
        public DateTime? UpdatedDate { get; set; }
        public int? DeletedBy { get; set; }
        public DateTime? DeletedDate { get; set; }
        [NotMapped]
        [ForeignKey("SeasonTeamId")]
        public virtual OrgSeasonTeam OrgSeasonTeam { get; set; }
        //[ForeignKey("MemberTypeId")]
        //public virtual MemberType MemberType { get; set; }
        [ForeignKey("OrganizationId")]
        public virtual OrganizationInfo OrganizationInfo { get; set; }


    }
}
