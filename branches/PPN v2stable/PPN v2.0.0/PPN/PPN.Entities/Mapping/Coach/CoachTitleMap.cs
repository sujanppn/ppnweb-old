using System.Data.Entity.ModelConfiguration;
using PPN.Entities.Models.Coach;


namespace PPN.Entities.Mapping.Coach
{
    public class CoachTitleMap : EntityTypeConfiguration<CoachTitleModel>
    {
        public CoachTitleMap()
        {
            // Primary Key
            this.HasKey(t => t.CoachTitleId);
            // Table & Column Mappings
            this.ToTable("CoachTitle");

        }
    }
}
