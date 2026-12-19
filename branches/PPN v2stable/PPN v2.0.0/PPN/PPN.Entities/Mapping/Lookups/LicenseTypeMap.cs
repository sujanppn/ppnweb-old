using System.Data.Entity.ModelConfiguration;
using PPN.Entities.Models.Lookups;

namespace PPN.Entities.Mapping.Lookups
{
  
    public class LicenseTypeMap : EntityTypeConfiguration<LicenseType>
    {


        public LicenseTypeMap()
        {
            // Primary Key
            this.HasKey(t => t.LicenseTypeId);
           // Table & Column Mappings
            this.ToTable("LicenseType");

        }
    }
}
