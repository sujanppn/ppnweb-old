using System.Data.Entity.ModelConfiguration;
using PPN.Entities.Models.Lookups;

namespace PPN.Entities.Mapping.Lookups
{
   
    public class EditionCategoryMap : EntityTypeConfiguration<EditionCategory>
    {
        public EditionCategoryMap()
        {
            // Primary Key
            this.HasKey(t => t.EditionCategoryId);
            // Table & Column Mappings
            this.ToTable("EditionCategory");

        }
    }
}
