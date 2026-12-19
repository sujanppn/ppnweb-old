using PPN.Entities.Models.User;
using System;
using System.Collections.Generic;
using System.Data.Entity.ModelConfiguration;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Mapping.User
{

    public class GuardianMap : EntityTypeConfiguration<Guardian>
    {
        public GuardianMap()
        {
            // Primary Key
            this.HasKey(t => t.GuardianId);
            //this.Property(t => t.UserEmail).IsRequired().HasMaxLength(150);
            // Table & Column Mappings
            this.Property(t => t.GuardianName).IsRequired();
            this.HasRequired<UserInfo>(x => x.UserInfo).WithMany(s => s.Guardian);
            this.ToTable("Guardian");

        }
    }
}
