using System.Data.Entity.ModelConfiguration;
using PPN.Entities.Models.Help;

namespace PPN.Entities.Mapping.Help
{
    public class HelpMap : EntityTypeConfiguration<HelpContent>
    {
        public HelpMap()
        {
            // Primary Key
            HasKey(t => t.Id);

            // Table & Column Mappings
            ToTable("Help");

        }
    }
}
