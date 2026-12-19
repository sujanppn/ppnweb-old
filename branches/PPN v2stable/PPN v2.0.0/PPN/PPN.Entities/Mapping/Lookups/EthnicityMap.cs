using System.Data.Entity.ModelConfiguration;
using PPN.Entities.Models.Lookups;

namespace PPN.Entities.Mapping.Lookups
{
 
    public class EthnicityMap : EntityTypeConfiguration<Ethnicity>
    {
        public EthnicityMap()
        {
            // Primary Key
            this.HasKey(t => t.EthnicityId);
            this.Property(t => t.EthnicityName).IsRequired();
            // Table & Column Mappings
            this.ToTable("Ethnicity");

        }
    }
}
