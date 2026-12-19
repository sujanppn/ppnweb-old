using System;
using Repository.Pattern.Ef6;

namespace PPN.Entities.Models.Lookups
{
    public class MemberStatus:Entity
    {
        public int MemberStatusId { get; set; }
        public string StatusName { get; set; }
        public bool IsActive { get; set; }
        public int? CreatedBy { get; set; }
        public DateTime? CreatedDate { get; set; }
        public int? UpdatedBy { get; set; }
        public DateTime? UpdatedDate { get; set; }
        public int? DeletedBy { get; set; }
        public DateTime? DeletedDate { get; set; }
    }
}
