using PPN.Entities.Models.User;
using System;
using System.Collections.Generic;
using System.Data.Entity.ModelConfiguration;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Mapping.User
{
    public class CoachSportsInfoMap : EntityTypeConfiguration<CoachSportsInfo>
    {
        public CoachSportsInfoMap()
        {
            // Primary Key
            this.HasKey(t => t.CoachSportsInfoId);

            // Table & Column Mappings
            this.ToTable("CoachSportsInfo");

        }
    }
}
