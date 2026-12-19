using System.Data.Entity.ModelConfiguration;
using PPN.Entities.Models.Lookups;

namespace PPN.Entities.Mapping.Lookups
{
  
    public class CountryMap : EntityTypeConfiguration<Country>
    {
        public CountryMap()
        {
            // Primary Key
            this.HasKey(t => t.CountryId);
            this.Property(t => t.CountryName).IsRequired().HasMaxLength(250);
            // Table & Column Mappings
            this.ToTable("Country");          

        }
    }
}
