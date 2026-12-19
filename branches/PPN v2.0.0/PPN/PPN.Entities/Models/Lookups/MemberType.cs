using System;
using Repository.Pattern.Ef6;

namespace PPN.Entities.Models.Lookups
{
    public class MemberType : Entity
    {
        public Int16 MemberTypeId { get; set; }

        public int? EditionCategoryId { get; set; }        
        public string MemberTypeName { get; set; }
        public bool IsActive { get; set; }
        public int? CreatedBy { get; set; }
        public DateTime? CreatedDate { get; set; }
        public int? UpdatedBy { get; set; }
        public DateTime? UpdatedDate { get; set; }
        public int? DeletedBy { get; set; }
        public DateTime? DeletedDate { get; set; }
        public string ShortName { get; set; }
    }
}
