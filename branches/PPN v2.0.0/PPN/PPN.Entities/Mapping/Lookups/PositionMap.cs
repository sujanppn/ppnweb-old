using System.Data.Entity.ModelConfiguration;
using PPN.Entities.Models.Lookups;

namespace PPN.Entities.Mapping.Lookups
{
   
    public class PositionMap : EntityTypeConfiguration<Position>
    {


        public PositionMap()
        {
            // Primary Key
            this.HasKey(t => t.PositionId);
            this.Property(t => t.PositionName).IsRequired();
            // Table & Column Mappings
            this.ToTable("Position");

        }
    }
}
