using PPN.Entities.Models.User;
using Repository.Pattern.Ef6;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Models.Measurement
{
    public class BioMeasurementMap:Entity
    {
        public int SubCategoryId { get; set; }
        public int MeasurementUnitId { get; set; }
        public Nullable<bool> IsActive { get; set; }
        public Nullable<int> CreatedBy { get; set; }
        public Nullable<System.DateTime> CreatedDate { get; set; }
        public Nullable<int> UpdatedBy { get; set; }
        public Nullable<System.DateTime> UpdatedDate { get; set; }
        public Nullable<int> DeletedBy { get; set; }
        public Nullable<System.DateTime> DeletedDate { get; set; }

       // public virtual BioSubCategory BioSubCategory { get; set; }
        public virtual MeasurementUnit MeasurementUnit { get; set; }
        public virtual UserInfo UserInfo { get; set; }
    }
}
