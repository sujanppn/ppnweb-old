using System.Data.Entity.ModelConfiguration;
using PPN.Entities.Models.User;

namespace PPN.Entities.Mapping.User
{
    public class UserInfoMap : EntityTypeConfiguration<UserInfo>
    {
        public UserInfoMap()
        {
            // Primary Key
            this.HasKey(t => t.UserId);
         
            this.Property(t => t.UserEmail).IsRequired().HasMaxLength(150);
            // Table & Column Mappings
            this.ToTable("UserInfo");

        }
    }
}
