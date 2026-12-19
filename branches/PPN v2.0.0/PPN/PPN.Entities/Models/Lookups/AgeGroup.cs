using System;
using Repository.Pattern.Ef6;

namespace PPN.Entities.Models.Lookups
{
    public class AgeGroup:Entity
    {
        public int GroupId { get; set; }
        public string GroupName { get; set; }
        public string ShortName { get; set; }
        public int DisplayOrder { get; set; }
        public bool IsActive { get; set; }
        public int? SportsId { get; set; }
        public Nullable<int> CreatedBy { get; set; }
        public Nullable<DateTime> CreatedDate { get; set; }
        public Nullable<int> UpdatedBy { get; set; }
        public Nullable<DateTime> UpdatedDate { get; set; }
        public Nullable<int> DeletedBy { get; set; }
        public DateTime ? DeletedDate { get; set; }
    }
}
