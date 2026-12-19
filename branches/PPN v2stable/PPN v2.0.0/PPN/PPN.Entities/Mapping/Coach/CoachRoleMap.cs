using System.Data.Entity.ModelConfiguration;
using PPN.Entities.Models.Coach;

namespace PPN.Entities.Mapping.Coach
{

    public class CoachRoleMap : EntityTypeConfiguration<CoachRole>
    {
        public CoachRoleMap()
        {
            // Primary Key
            this.HasKey(t => t.CoachRoleId);
            // Table & Column Mappings
            this.ToTable("CoachRole");

        }
    }
}
