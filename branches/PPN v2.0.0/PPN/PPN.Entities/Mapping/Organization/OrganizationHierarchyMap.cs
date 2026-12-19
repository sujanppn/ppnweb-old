using System.Data.Entity.ModelConfiguration;
using PPN.Entities.Models.Organization;

namespace PPN.Entities.Mapping.Organization
{

    public class OrganizationManagementMap : EntityTypeConfiguration<OrganizationManagement>
    {
        public OrganizationManagementMap()
        {
            this.HasKey(t=>t.ManagementId);
            // Table & Column Mappings
            this.ToTable("OrganizationManagement");
        }
    }

    public class OrganizationManagementDetailMap : EntityTypeConfiguration<OrganizationManagementDetail>
    {
        public OrganizationManagementDetailMap()
        {
            this.HasKey(t => t.OrgManagementDetailId);
            // Table & Column Mappings
            this.ToTable("OrganizationManagementDetail");
        }
    }
}
