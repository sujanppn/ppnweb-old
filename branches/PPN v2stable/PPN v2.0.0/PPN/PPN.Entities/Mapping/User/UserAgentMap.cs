using PPN.Entities.Models.User;
using System;
using System.Collections.Generic;
using System.Data.Entity.ModelConfiguration;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Mapping.User
{
    public class UserAgentMap : EntityTypeConfiguration<UserAgent>
    {
        public UserAgentMap()
        {
            // Primary Key
            this.HasKey(t => t.AgentId);
            //this.Property(t => t.UserEmail).IsRequired().HasMaxLength(150);
            // Table & Column Mappings
            this.ToTable("UserAgent");

        }
    }
}
