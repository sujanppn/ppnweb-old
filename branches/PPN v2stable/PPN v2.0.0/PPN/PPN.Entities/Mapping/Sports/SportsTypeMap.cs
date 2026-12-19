using System.Data.Entity.ModelConfiguration;
using PPN.Entities.Models.Sports;

namespace PPN.Entities.Mapping.Sports
{


    public class SportsTypeMap : EntityTypeConfiguration<SportsType>
    {


        public SportsTypeMap()
        {
            // Primary Key
            this.HasKey(t => t.SportsId);
            // Table & Column Mappings
            this.ToTable("SportsType");

        }
    }
}
