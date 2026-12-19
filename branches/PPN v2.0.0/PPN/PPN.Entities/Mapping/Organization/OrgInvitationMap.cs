using System.Data.Entity.ModelConfiguration;
using PPN.Entities.Models.Organization;

namespace PPN.Entities.Mapping.Organization
{
    public class OrgInvitationMap : EntityTypeConfiguration<OrgInvitation>
    {
        public OrgInvitationMap()
        {
            HasKey(t => new { t.OrgInvitationId });
            // Table & Column Mappings
            ToTable("OrgInvitation");

        }
    }
}
