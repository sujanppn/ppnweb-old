using System.Data.Entity.ModelConfiguration;
using PPN.Entities.Models.Organization;

namespace PPN.Entities.Mapping.Organization
{

    public class OrgTeamMap : EntityTypeConfiguration<OrgTeam>
    {
        public OrgTeamMap()
        {
            this.HasKey(t => t.OrgTeamId);
            // Table & Column Mappings
            this.ToTable("OrgTeam");

        }
    }
}
