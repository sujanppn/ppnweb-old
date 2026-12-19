using PPN.Entities.Models.User;
using System;
using System.Collections.Generic;
using System.Data.Entity.ModelConfiguration;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Mapping.User
{
    public class UserUnavailableNoteMap : EntityTypeConfiguration<UserUnavailableNote>
    {
        public UserUnavailableNoteMap()
        {
            // Primary Key
            this.HasKey(t => t.UserUnavailableId);
            this.Property(t => t.UserId).IsRequired();
            this.Property(t => t.AvailableId).IsRequired();
            // Table & Column Mappings
            this.ToTable("UserUnavailableNote");
        }
    }
}
