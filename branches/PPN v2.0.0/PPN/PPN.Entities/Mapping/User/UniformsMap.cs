using PPN.Entities.Models.User;
using System;
using System.Collections.Generic;
using System.Data.Entity.ModelConfiguration;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Mapping.User
{
    public class UniformsMap : EntityTypeConfiguration<Uniforms>
    {
        public UniformsMap()
        {
            // Primary Key
            this.HasKey(t => t.UniformId);
            this.ToTable("Uniforms");
        }
    }

}
