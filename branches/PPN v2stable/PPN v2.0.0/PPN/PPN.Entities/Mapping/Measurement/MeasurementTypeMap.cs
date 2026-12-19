using System.Data.Entity.ModelConfiguration;
using PPN.Entities.Models.Measurement;

namespace PPN.Entities.Mapping.Measurement
{

    public class MeasurementTypeMap : EntityTypeConfiguration<MeasurementType>
    {
        public MeasurementTypeMap()
        {
            // Primary Key
            this.HasKey(t => t.TypeId);
            // Table & Column Mappings
            this.ToTable("MeasurementType");


        }
    }
}
