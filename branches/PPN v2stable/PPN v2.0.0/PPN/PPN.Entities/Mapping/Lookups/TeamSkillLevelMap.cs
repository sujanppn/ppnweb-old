using PPN.Entities.Models.Lookups;
using System;
using System.Collections.Generic;
using System.Data.Entity.ModelConfiguration;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Mapping.Lookups
{
    public class TeamSkillLevelMap : EntityTypeConfiguration<TeamSkillLevel>
    {
        public TeamSkillLevelMap()
        {
            // Primary Key
            this.HasKey(t => t.TeamSkillLevelId);

            // Table & Column Mappings
            this.ToTable("TeamSkillLevel");

        }
    }
}
