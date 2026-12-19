using PPN.Entities.Models.User;
using System;
using System.Collections.Generic;
using System.Data.Entity.ModelConfiguration;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Mapping.User
{
    public class PlayerCollegeChoiceMap : EntityTypeConfiguration<PlayerCollegeChoice>
    {
        public PlayerCollegeChoiceMap()
        {
            // Primary Key
            this.HasKey(t => t.CollegeChoiceId);
            // Table & Column Mappings
            this.ToTable("PlayerCollegeChoice");

        }
    }
}
