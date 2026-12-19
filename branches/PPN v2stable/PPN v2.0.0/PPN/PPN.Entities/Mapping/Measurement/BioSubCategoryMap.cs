using PPN.Entities.Models.Measurement;
using System;
using System.Collections.Generic;
using System.Data.Entity.ModelConfiguration;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Mapping.Measurement
{
    public class BioSubCategoryMap : EntityTypeConfiguration<BioSubCategory>
    {
        public BioSubCategoryMap()
        {
            // Primary Key
            this.HasKey(t => t.SubCategoryId);

            // Table & Column Mappings
            this.ToTable("BioSubCategory");
        }
    }
}
