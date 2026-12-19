using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Data.Entity.ModelConfiguration;
using PPN.Entities.Models.User;

namespace PPN.Entities.Mapping.User
{
    public class PlayerImportMap : EntityTypeConfiguration<PlayerImport>
    {
        public PlayerImportMap()
        {
            // Primary Key
            this.HasKey(t => new { t.SerialNumber, t.ImportNumber });

            // Table & Column Mappings
            this.ToTable("PlayerImport");
        }
    }
}
