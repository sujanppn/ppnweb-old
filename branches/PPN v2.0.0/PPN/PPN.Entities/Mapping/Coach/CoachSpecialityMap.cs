using System.Data.Entity.ModelConfiguration;
using PPN.Entities.Models.Coach;

namespace PPN.Entities.Mapping.Coach
{
    public class CoachSpecialityMap : EntityTypeConfiguration<CoachSpeciality>
    {
        public CoachSpecialityMap()
        {
            // Primary Key
            HasKey(t => t.SpecialityId);

            // Table & Column Mappings
            ToTable("CoachSpeciality");

        }
    }
}
