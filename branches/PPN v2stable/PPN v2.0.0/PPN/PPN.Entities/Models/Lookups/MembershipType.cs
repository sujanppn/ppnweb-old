using System;
using Repository.Pattern.Ef6;

namespace PPN.Entities.Models.Lookups
{
    public class MembershipType : Entity
    {
        public Int16 MembershipTypeId { get; set; }
        public string MembershipTypeName { get; set; }
        public bool IsActive { get; set; }
        public DateTime? CreatedDate { get; set; }
        public DateTime? UpdatedDate { get; set; }
        public DateTime? DeletedDate { get; set; }
    }
}
