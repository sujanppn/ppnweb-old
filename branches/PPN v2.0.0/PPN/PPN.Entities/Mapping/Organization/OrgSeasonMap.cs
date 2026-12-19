using System.Data.Entity.ModelConfiguration;
using PPN.Entities.Models.Organization;

namespace PPN.Entities.Mapping.Organization
{
    public class OrgSeasonMap : EntityTypeConfiguration<OrgSeason>
    {
        public OrgSeasonMap()
        {
            this.HasKey(t => t.SeasonId);
            // Table & Column Mappings
            this.ToTable("OrgSeason");
        }
    }
}
