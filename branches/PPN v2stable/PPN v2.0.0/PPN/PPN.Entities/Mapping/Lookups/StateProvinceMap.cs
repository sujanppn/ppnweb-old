using System.Data.Entity.ModelConfiguration;
using PPN.Entities.Models.Lookups;

namespace PPN.Entities.Mapping.Lookups
{
   
    public class StateProvinceMap : EntityTypeConfiguration<StateProvince>
    {
        public StateProvinceMap()
        {
            // Primary Key
            this.HasKey(t => t.StateId);
            this.Property(t => t.StateName).IsRequired();
            // Table & Column Mappings
            this.ToTable("StateProvince");    

        }
    }
}
