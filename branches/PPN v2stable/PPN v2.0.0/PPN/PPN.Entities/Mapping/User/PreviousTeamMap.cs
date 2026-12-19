using PPN.Entities.Models.User;
using System;
using System.Collections.Generic;
using System.Data.Entity.ModelConfiguration;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Mapping.User
{
    public class PreviousTeamMap : EntityTypeConfiguration<PreviousTeam>
    {
        public PreviousTeamMap()
        {
            // Primary Key
            this.HasKey(t => t.PreviousTeamId);
            this.ToTable("PreviousTeam");
            // Relationships
        }
    }
}
