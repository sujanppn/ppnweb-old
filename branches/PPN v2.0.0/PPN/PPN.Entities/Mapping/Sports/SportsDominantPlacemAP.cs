using PPN.Entities.Models.Sports;
using System;
using System.Collections.Generic;
using System.Data.Entity.ModelConfiguration;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Mapping.Sports
{
    public class SportsDominantPlaceMap : EntityTypeConfiguration<SportsDominantPlace>
    {
        public SportsDominantPlaceMap()
        {
            // Primary Key
            this.HasKey(t => t.DominantPlaceId);
            // Table & Column Mappings
            this.ToTable("SportsDominantPlace");

        }
    }
}
