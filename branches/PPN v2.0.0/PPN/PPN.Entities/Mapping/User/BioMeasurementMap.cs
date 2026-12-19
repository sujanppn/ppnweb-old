using System.Data.Entity.ModelConfiguration;

namespace PPN.Entities.Mapping.User
{
   
    public class BioMeasurementMap : EntityTypeConfiguration<BioMeasurement>
    {
        public BioMeasurementMap()
        {
            // Primary Key
            HasKey(t => t.BioMeasurementId);
            //this.Property(t => t.UserEmail).IsRequired().HasMaxLength(150);
            // Table & Column Mappings
            ToTable("BioMeasurement");

        }
    }
}
