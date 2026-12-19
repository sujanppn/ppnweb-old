using System.Data.Entity.ModelConfiguration;
using PPN.Entities.Models.Organization;

namespace PPN.Entities.Mapping.Organization
{
    public class OrganizationCoachMap : EntityTypeConfiguration<OrganizationCoach>
    {
        public OrganizationCoachMap()
        {
            // Primary Key
            HasKey(t => t.CoachId);
            // Table & Column Mappings
            ToTable("OrganizationCoach");

        }
    }
}
