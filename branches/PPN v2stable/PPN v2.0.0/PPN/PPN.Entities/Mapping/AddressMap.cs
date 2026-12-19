using System.Data.Entity.ModelConfiguration;
using PPN.Entities.Models;

namespace PPN.Entities.Mapping
{

    public class AddressMap : EntityTypeConfiguration<Address>
    {
        public AddressMap()
        {
            // Primary Key
            this.HasKey(t => t.AddressId);
            // Table & Column Mappings
            this.ToTable("Address");
            // Relationships
            this.HasRequired(t => t.Country).WithMany(t => t.Address).HasForeignKey(d => d.CountryId);
          //  this.HasOptional(t => t.StateProvince).WithMany(t => t.Address).HasForeignKey(d => d.StateId);

        }
    }
}
