using PPN.Entities.Models.Partner;
using System;
using System.Collections.Generic;
using System.Data.Entity.ModelConfiguration;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Mapping.Partner
{
    public class PartnersMap : EntityTypeConfiguration<Partners>
    {
        public PartnersMap()
        {
            // Primary Key
            this.HasKey(t => t.PartnerId);
            this.ToTable("Partners");
        }
    }

    public class PartnersContactedDetailsMap : EntityTypeConfiguration<PartnersContactedDetails>
    {
        public PartnersContactedDetailsMap()
        {
            // Primary Key
            this.HasKey(t => t.Id);
            this.ToTable("PartnersContactedDetails");
        }
    }

    public class MobileAppUpdatesModelMap : EntityTypeConfiguration<MobileAppUpdatesModel>
    {
        public MobileAppUpdatesModelMap()
        {
            // Primary Key
            this.HasKey(t => t.Id);
            this.ToTable("MobileAppUpdates");
        }
    }
}
