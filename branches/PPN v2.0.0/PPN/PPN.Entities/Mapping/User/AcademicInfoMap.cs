using PPN.Entities.Models.User;
using System;
using System.Collections.Generic;
using System.Data.Entity.ModelConfiguration;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Mapping.User
{
   
    public class AcademicInfoMap : EntityTypeConfiguration<AcademicInfo>
    {
        public AcademicInfoMap()
        {
            // Primary Key
            this.HasKey(t => t.AcademicInfoId);
            //this.Property(t => t.UserEmail).IsRequired().HasMaxLength(150);
            // Table & Column Mappings
            this.ToTable("AcademicInfo");

        }
    }
}
