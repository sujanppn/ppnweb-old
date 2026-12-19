using System;
using Repository.Pattern.Ef6;

namespace PPN.Entities.Models.Measurement
{
    public class MeasurementType : Entity
    {
        public int TypeId { get; set; }
        public string MeasurementName { get; set; }
        public string LookupName { get; set; }
        public string ShortName { get; set; }
        public int DisplayOrder { get; set; }
        public bool IsActive { get; set; }
        public Nullable<int> CreatedBy { get; set; }
        public Nullable<DateTime> CreatedDate { get; set; }
        public Nullable<int> UpdatedBy { get; set; }
        public Nullable<DateTime> UpdatedDate { get; set; }
        public Nullable<int> DeletedBy { get; set; }
        public Nullable<DateTime> DeletedDate { get; set; }

        
    }
}

