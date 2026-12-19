using Repository.Pattern.Ef6;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Models.Measurement
{
    public class BioCategory:Entity
    {
        //public BioCategory()
        //{
        //    this.BioSubCategory = new HashSet<BioSubCategory>();
        //}

        public int BioCategoryId { get; set; }
        public string CategoryName { get; set; }
        public bool? IsActive { get; set; }
        public string ShortName { get; set; }
        public string BiometricImage { get; set; }
        public DateTime? CreatedDate { get; set; }
        public DateTime? UpdatedDate { get; set; }
        public DateTime? DeletedDate { get; set; }
        public int? ParentCategoryId { get; set; }
        public string LookUpName { get; set; }
        public int? DisplayOrder { get; set; }
        //public virtual ICollection<BioSubCategory> BioSubCategory { get; set; }
    }
}
