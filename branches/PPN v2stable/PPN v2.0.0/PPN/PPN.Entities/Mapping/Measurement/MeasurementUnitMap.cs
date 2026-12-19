using System.Data.Entity.ModelConfiguration;
using PPN.Entities.Models.Measurement;

namespace PPN.Entities.Mapping.Measurement
{

    public class MeasurementUnitMap : EntityTypeConfiguration<MeasurementUnit>
    {
        public MeasurementUnitMap()
        {
            // Primary Key
            this.HasKey(t => t.MeasurementId);
            // Table & Column Mappings
            this.ToTable("MeasurementUnit");


        }
    }
    
}
