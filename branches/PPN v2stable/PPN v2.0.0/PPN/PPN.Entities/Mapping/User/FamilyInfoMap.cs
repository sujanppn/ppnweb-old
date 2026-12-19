using System.Data.Entity.ModelConfiguration;
using PPN.Entities.Models.User;

namespace PPN.Entities.Mapping.User
{
    public class FamilyInfoMap : EntityTypeConfiguration<FamilyInfo>
    {
        public FamilyInfoMap()
        {
            // Primary Key
            this.HasKey(t => t.FamilyInfoId);
            //this.Property(t => t.UserEmail).IsRequired().HasMaxLength(150);
            // Table & Column Mappings
            this.ToTable("FamilyInfo");

        }
    }
}
