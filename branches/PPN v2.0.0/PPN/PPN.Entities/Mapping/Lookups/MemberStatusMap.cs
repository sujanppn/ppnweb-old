using System.Data.Entity.ModelConfiguration;
using PPN.Entities.Models.Lookups;

namespace PPN.Entities.Mapping.Lookups
{
    public class MemberStatusMap : EntityTypeConfiguration<MemberStatus>
    {
        public MemberStatusMap()
        {
            // Primary Key
            this.HasKey(t => t.MemberStatusId);
            // Table & Column Mappings
            this.ToTable("MemberStatus");
            // Relationships
        }
    }
}
