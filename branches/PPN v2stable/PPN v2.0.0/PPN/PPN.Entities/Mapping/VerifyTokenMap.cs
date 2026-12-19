using PPN.Entities.Models;
using System;
using System.Collections.Generic;
using System.Data.Entity.ModelConfiguration;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Mapping
{
    public class VerifyTokenMap : EntityTypeConfiguration<VerifyToken>
    {
        public VerifyTokenMap()
        {
            // Primary Key
            this.HasKey(t => t.TokenId);
            // Table & Column Mappings
            this.ToTable("VerifyToken");

        }
    }
}
