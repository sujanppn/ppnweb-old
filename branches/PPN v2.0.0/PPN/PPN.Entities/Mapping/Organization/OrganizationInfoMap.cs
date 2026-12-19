using System.Data.Entity.ModelConfiguration;
using PPN.Entities.Models.Organization;

namespace PPN.Entities.Mapping.Organization
{
  
    public class OrganizationInfoMap : EntityTypeConfiguration<OrganizationInfo>
    {
        public OrganizationInfoMap()
        {
            // Primary Key
            this.HasKey(t => t.OrganizationId);
            this.Property(t => t.OrganizationName).IsRequired();
            // Table & Column Mappings
            this.ToTable("OrganizationInfo");

        }
    }
}
