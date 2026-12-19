using System;
using System.Collections.Generic;
using System.Data.Entity.ModelConfiguration;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using PPN.Entities.Models.Lookups;

namespace PPN.Entities.Mapping.Lookups
{
   public class GoverningBodyMap : EntityTypeConfiguration<GoverningBody>
    {
        public GoverningBodyMap()
        {
            // Primary Key
            this.HasKey(t => t.GoverningId);
            // Table & Column Mappings
            this.ToTable("GoverningBody");

        }
    }
}
