using Repository.Pattern.Ef6;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Models.Measurement
{
    public class BioSubCategory:Entity
    {
        public BioSubCategory()
        {
            this.BioMeasurementMap = new HashSet<BioMeasurementMap>();
        }

        public int SubCategoryId { get; set; }
        public Nullable<int> BioCategoryId { get; set; }
        public string SubCategoryName { get; set; }
        public string BiometricImage { get; set; }
        public Nullable<bool> IsActive { get; set; }
        public Nullable<int> CreatedBy { get; set; }
        public Nullable<System.DateTime> CreatedDate { get; set; }
        public Nullable<int> UpdatedBy { get; set; }
        public Nullable<System.DateTime> UpdatedDate { get; set; }
        public Nullable<int> DeletedBy { get; set; }
        public Nullable<System.DateTime> DeletedDate { get; set; }

        public virtual BioCategory BioCategory { get; set; }
        public virtual ICollection<BioMeasurementMap> BioMeasurementMap { get; set; }
    }
}
