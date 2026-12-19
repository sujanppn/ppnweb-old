using PPN.Entities.Models.Measurement;
using System;
using System.Collections.Generic;
using System.Data.Entity.ModelConfiguration;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Mapping.Measurement
{
    public class BioCategoryMap : EntityTypeConfiguration<BioCategory>
    {
        public BioCategoryMap()
        {
            // Primary Key
            this.HasKey(t => t.BioCategoryId);
            
            // Table & Column Mappings
            this.ToTable("BioCategory");
        }
    }
}
