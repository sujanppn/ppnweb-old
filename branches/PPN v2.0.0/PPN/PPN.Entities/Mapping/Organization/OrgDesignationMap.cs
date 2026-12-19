using System.Data.Entity.ModelConfiguration;
using PPN.Entities.Models.Organization;

namespace PPN.Entities.Mapping.Organization
{

    public class OrgDesignationMap : EntityTypeConfiguration<OrgDesignation>
    {
        public OrgDesignationMap()
        {
            // Primary Key
            HasKey(t => t.DesignationId);
            // Table & Column Mappings
            ToTable("OrgDesignation");

        }
    }
}
