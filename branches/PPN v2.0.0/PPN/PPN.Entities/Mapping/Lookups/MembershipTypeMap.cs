using System.Data.Entity.ModelConfiguration;
using PPN.Entities.Models.Lookups;

namespace PPN.Entities.Mapping.Lookups
{

    public class MembershipTypeMap : EntityTypeConfiguration<MembershipType>
    {
        public MembershipTypeMap()
        {
            // Primary Key
            this.HasKey(t => t.MembershipTypeId);
            this.Property(t => t.MembershipTypeName).IsRequired();
            // Table & Column Mappings
            this.ToTable("MembershipType");
         

        }
    }
}
