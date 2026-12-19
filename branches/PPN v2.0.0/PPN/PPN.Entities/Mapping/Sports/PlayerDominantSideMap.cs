using PPN.Entities.Models.Sports;
using System;
using System.Collections.Generic;
using System.Data.Entity.ModelConfiguration;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Mapping.Sports
{
    public class PlayerDominantSideMap : EntityTypeConfiguration<PlayerDominantSide>
    {
        public PlayerDominantSideMap()
        {
            // Primary Key
            this.HasKey(t => t.DominantSideId);
            // Table & Column Mappings
            this.ToTable("PlayerDominantSide");

        }
    }
}
