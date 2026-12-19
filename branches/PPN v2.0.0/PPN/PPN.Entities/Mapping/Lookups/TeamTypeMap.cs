using System;
using System.Collections.Generic;
using System.Data.Entity.ModelConfiguration;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using PPN.Entities.Models.Lookups;

namespace PPN.Entities.Mapping.Lookups
{
    public class TeamTypeMap : EntityTypeConfiguration<TeamType>
    {
        public TeamTypeMap()
        {
            // Primary Key
            this.HasKey(t => t.TeamTypeId);
            // Table & Column Mappings
            this.ToTable("TeamType");
        }
    }
}
