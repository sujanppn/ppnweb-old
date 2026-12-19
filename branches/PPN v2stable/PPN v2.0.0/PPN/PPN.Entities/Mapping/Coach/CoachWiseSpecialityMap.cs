using PPN.Entities.Models.Coach;
using System;
using System.Collections.Generic;
using System.Data.Entity.ModelConfiguration;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Mapping.Coach
{
    public class CoachWiseSpecialityMap : EntityTypeConfiguration<CoachWiseSpeciality>
    {
        public CoachWiseSpecialityMap()
        {
            // Primary Key
            this.HasKey(t => t.CoachSpecialityId);

            // Table & Column Mappings
            this.ToTable("CoachWiseSpeciality");

        }
    }
}
