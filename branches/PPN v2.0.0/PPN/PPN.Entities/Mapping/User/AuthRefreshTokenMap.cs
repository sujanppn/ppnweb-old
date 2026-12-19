using PPN.Entities.Models.User;
using System;
using System.Collections.Generic;
using System.Data.Entity.ModelConfiguration;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Mapping.User
{
    public class AuthRefreshTokenMap : EntityTypeConfiguration<AuthRefreshToken>
    {
        public AuthRefreshTokenMap()
        {
            // Primary Key
            this.HasKey(t => t.AuthRefreshTokenId);

            // Table & Column Mappings
            this.ToTable("AuthRefreshToken");
        }
    }

    public class MobileDeviceMap : EntityTypeConfiguration<MobileDevice>
    {
        public MobileDeviceMap()
        {
            // Primary Key
            this.HasKey(t => t.MobileDeviceId);

            // Table & Column Mappings
            this.ToTable("MobileDevice");
        }
    }
}
