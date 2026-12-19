using PPN.Entities.Models.User;
using System;
using System.Collections.Generic;
using System.Data.Entity.ModelConfiguration;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Mapping.User
{
    public class PlayerHitterTypeMap : EntityTypeConfiguration<PlayerHitterType>
    {
        public PlayerHitterTypeMap()
        {
            // Primary Key
            this.HasKey(t => t.PlayerHitterId);

            // Table & Column Mappings
            this.ToTable("PlayerHitterType");
        }
    }
}
