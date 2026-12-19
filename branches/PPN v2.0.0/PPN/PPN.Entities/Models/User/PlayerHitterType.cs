using PPN.Entities.Models.Lookups;
using PPN.Entities.Models.Organization;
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
    public class PlayerHitterType: Entity
    {
        public int PlayerHitterId { get; set; }
        public Nullable<int> OrganizationId { get; set; }
        public Nullable<int> UserId { get; set; }
        public Nullable<int> OrgTeamId { get; set; }
        public Nullable<int> SportsId { get; set; }
        public Nullable<int> HitterTypeId { get; set; }
        public bool IsActive { get; set; }
        public Nullable<int> DisplayOrder { get; set; }
        public Nullable<int> CreatedBy { get; set; }
        public Nullable<DateTime> CreatedDate { get; set; }
        public Nullable<int> UpdatedBy { get; set; }
        public Nullable<DateTime> UpdatedDate { get; set; }
        public Nullable<int> DeletedBy { get; set; }
        public Nullable<DateTime> DeletedDate { get; set; }
        [ForeignKey("UserId")]
        public virtual UserInfo UserInfo { get; set; }
        [ForeignKey("SportsId")]
        public virtual SportsType SportsType { get; set; }
        [ForeignKey("OrganizationId")]
        public virtual OrganizationInfo OrganizationInfo { get; set; }
        [ForeignKey("HitterTypeId")]
        public virtual HitterType HitterType { get; set; }
    }
}
