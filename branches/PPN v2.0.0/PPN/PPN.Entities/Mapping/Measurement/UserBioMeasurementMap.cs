using PPN.Entities.Models.Measurement;
using System;
using System.Collections.Generic;
using System.Data.Entity.ModelConfiguration;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Mapping.Measurement
{
    public class UserBioMeasurementMap : EntityTypeConfiguration<UserBioMeasurement>
    {
        public UserBioMeasurementMap()
        {
            // Primary Key
            this.HasKey(t => t.BioMeasurementId);

            // Table & Column Mappings
            this.ToTable("UserBioMeasurement");
        }
    }
}
