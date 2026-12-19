using PPN.Entities.Models.User;
using System;
using System.Collections.Generic;
using System.Data.Entity.ModelConfiguration;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Mapping.User
{
    public class BioMeasurementDetailsMap : EntityTypeConfiguration<BioMeasurementDetails>
    {
        public BioMeasurementDetailsMap()
        {
            this.HasKey(t => t.BioMeasurementDetailId);

            //this.Property(t => t.BioMeasurementId).IsOptional().HasColumnOrder(1);
            this.ToTable("BioMeasurementDetails");

        }
    }
}
