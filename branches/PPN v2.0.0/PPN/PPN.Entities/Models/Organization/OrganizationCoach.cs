using PPN.Entities.Models.Coach;
using PPN.Entities.Models.Lookups;
using PPN.Entities.Models.Sports;
using PPN.Entities.Models.User;
using Repository.Pattern.Ef6;
using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations.Schema;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Models.Organization
{
    public class OrganizationCoach: Entity
    {
        public int CoachId { get; set; }
        public Nullable<int> UserId { get; set; }
        public Nullable<int> OrganizationId { get; set; }
        public Nullable<int> SportsId { get; set; }
        public Nullable<short> AvailableId { get; set; }
        public Nullable<int> CoachRoleId { get; set; }
        public Nullable<int> ReportTo { get; set; }
        //public string CoachType { get; set; }
        public Nullable<int> ContractStatusId { get; set; }
        public Nullable<int> MemberStatusId { get; set; }
        public Nullable<DateTime> JoinDate { get; set; }
        public string JoinStatus { get; set; }
        public string LastStatus { get; set; }
        public Nullable<DateTime> ReleaseDate { get; set; }
        public Nullable<int> ReferredBy { get; set; }
        public Nullable<DateTime> LastRosterDate { get; set; }
        public bool IsActive { get; set; }
        public Nullable<int> CreatedBy { get; set; }
        public Nullable<DateTime> CreatedDate { get; set; }
        public Nullable<int> UpdatedBy { get; set; }
        public Nullable<DateTime> UpdatedDate { get; set; }
        public Nullable<int> DeletedBy { get; set; }
        public Nullable<DateTime> DeletedDate { get; set; }
        public int CoachTitleId { get; set; }
        public int MemberTypeId { get; set; }

        [ForeignKey("UserId")]
        public virtual UserInfo UserInfo { get; set; }
        [ForeignKey("AvailableId")]
        public virtual AvailableState AvailableState { get; set; }
        //public virtual ICollection<CoachForPlayLevel> CoachForPlayLevel { get; set; }
        [ForeignKey("CoachRoleId")]
        public virtual CoachRole CoachRole { get; set; }
        //public virtual ICollection<CoachWiseSpeciality> CoachWiseSpeciality { get; set; }
        //public virtual ContractStatus ContractStatus { get; set; }
        [ForeignKey("MemberStatusId")]
        public virtual MemberStatus MemberStatus { get; set; }
        [ForeignKey("OrganizationId")]
        public virtual OrganizationInfo OrganizationInfo { get; set; }
        [ForeignKey("SportsId")]
        public virtual SportsType SportsType { get; set; }
    }
}
