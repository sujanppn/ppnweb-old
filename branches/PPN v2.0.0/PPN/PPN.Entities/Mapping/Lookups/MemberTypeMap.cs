using System.Data.Entity.ModelConfiguration;
using PPN.Entities.Models.Lookups;

namespace PPN.Entities.Mapping.Lookups
{
    

    public class MemberTypeMap : EntityTypeConfiguration<MemberType>
    {


        public MemberTypeMap()
        {
            // Primary Key
            this.HasKey(t => t.MemberTypeId);
            this.Property(t => t.MemberTypeName).IsRequired();
            // Table & Column Mappings
            this.ToTable("MemberType");

        }
    }
}
