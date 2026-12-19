using PPN.Entities.Models.Lookups;
using System;
using System.Collections.Generic;
using System.Data.Entity.ModelConfiguration;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Mapping.Lookups
{
    public class HitterTypeMap : EntityTypeConfiguration<HitterType>
    {
        public HitterTypeMap()
        {
            // Primary Key
            this.HasKey(t => t.HitterTypeId);

            // Table & Column Mappings
            this.ToTable("HitterType");

        }
    }
}
