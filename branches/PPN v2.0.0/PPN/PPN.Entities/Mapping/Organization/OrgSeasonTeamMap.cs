using System;
using System.Data.Entity.ModelConfiguration;
using PPN.Entities.Models.Organization;
using Repository.Pattern.Ef6;

namespace PPN.Entities.Mapping.Organization
{

    public class OrgSeasonTeamMap : EntityTypeConfiguration<OrgSeasonTeam>
    {
        public OrgSeasonTeamMap()
        {

            this.HasKey(t => new { t.SeasonYear, t.SeasonId, t.OrgTeamId });
            this.Property(t => t.SeasonYear).IsRequired().HasColumnOrder(0);
            this.Property(t => t.SeasonId).IsRequired().HasColumnOrder(1);
            this.Property(t => t.OrgTeamId).IsRequired().HasColumnOrder(2);
            // this.HasKey(t => t.OrgTeamId);
            // Table & Column Mappings
            this.ToTable("OrgSeasonTeam");

        }
    }

}
