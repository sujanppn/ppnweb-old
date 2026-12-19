using System.Data.Entity.ModelConfiguration;
using PPN.Entities.Models.Lookups;

namespace PPN.Entities.Mapping.Lookups
{
   
    public class RelationMap : EntityTypeConfiguration<Relation>
    {
        public RelationMap()
        {
            // Primary Key
            this.HasKey(t => t.RelationId);
            // Table & Column Mappings
            this.ToTable("Relation");

        }
    }
}
