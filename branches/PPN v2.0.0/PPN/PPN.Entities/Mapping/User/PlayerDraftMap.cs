using PPN.Entities.Models.User;
using System;
using System.Collections.Generic;
using System.Data.Entity.ModelConfiguration;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Mapping.User
{
    public class PlayerDraftMap : EntityTypeConfiguration<PlayerDraft>
    {
        public PlayerDraftMap()
        {
            // Primary Key
            this.HasKey(t => t.PlayerDraftId);

            // Table & Column Mappings
            this.ToTable("PlayerDraft");
        }
    }
}
