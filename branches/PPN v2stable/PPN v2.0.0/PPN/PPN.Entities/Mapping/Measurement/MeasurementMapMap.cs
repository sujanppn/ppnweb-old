using System.Data.Entity.ModelConfiguration;
using PPN.Entities.Models.Measurement;

namespace PPN.Entities.Mapping.Measurement
{
    public class MeasurementMapMap : EntityTypeConfiguration<MeasurementMap>
    {
        public MeasurementMapMap()
        {
            // Primary Key
            //this.HasKey(t => t.MeasurementTypeId);
            //this.HasKey(t => t.MeasurementUnitId);
            this.HasKey(t => new {t.MeasurementTypeId, t.MeasurementUnitId });
            this.Property(t => t.MeasurementTypeId).IsRequired().HasColumnOrder(0);
            this.Property(t => t.MeasurementUnitId).IsRequired().HasColumnOrder(1);
            // Table & Column Mappings
            this.ToTable("MeasurementMap");


        }
    }
}
