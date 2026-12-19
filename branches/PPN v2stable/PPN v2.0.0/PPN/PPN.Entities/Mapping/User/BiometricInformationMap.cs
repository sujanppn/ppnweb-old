using PPN.Entities.Models.User;
using System;
using System.Collections.Generic;
using System.Data.Entity.ModelConfiguration;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Mapping.User
{

    public class BiometricInformationMap : EntityTypeConfiguration<BiometricInformation>
    {
        public BiometricInformationMap()
        {
            // Primary Key
            this.HasKey(t => t.BiometricInfoId);
            //this.Property(t => t.UserEmail).IsRequired().HasMaxLength(150);
            // Table & Column Mappings
            this.ToTable("BiometricInformation");

        }
    }
}
