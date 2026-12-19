using System.Data.Entity.ModelConfiguration;
using PPN.Entities.Models.User;

namespace PPN.Entities.Mapping.User
{
   
    public class UserDocMap : EntityTypeConfiguration<UserDoc>
    {
        public UserDocMap()
        {
            // Primary Key
            this.HasKey(t => t.UserDocId);
            //this.Property(t => t.UserEmail).IsRequired().HasMaxLength(150);
            // Table & Column Mappings
            this.ToTable("UserDoc");

        }
    }
}
