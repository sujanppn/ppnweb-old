using System.Data.Entity.ModelConfiguration;
using PPN.Entities.Models.Organization;

namespace PPN.Entities.Mapping.Organization
{
    public class OrgEmailAccountMap : EntityTypeConfiguration<OrgEmailAccount>
    {
        public OrgEmailAccountMap()
        {
            // Primary Key
            HasKey(t => t.OrgEmailAccountId);
            // Table & Column Mappings
            ToTable("OrgEmailAccount");

        }
    }
}
