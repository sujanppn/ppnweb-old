using System;
using Repository.Pattern.Ef6;

namespace PPN.Entities.Models.Lookups
{
    public class LicenseType:Entity
    {
        public int LicenseTypeId { get; set; }
        public int EditionCategoryId { get; set; }
        public string LicenseTypeName { get; set; }
        public string LookupName { get; set; }
        public string LicenseDescription { get; set; }
        public string CssClass { get; set; }
        public bool IsFree { get; set; }
        public bool IsActive { get; set; }
        public Nullable<DateTime> CreatedDate { get; set; }
        public Nullable<DateTime> UpdatedDate { get; set; }
    }
}
