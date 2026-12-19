using PPN.Entities.Models.Lookups;
using Repository.Pattern.Ef6;
using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations.Schema;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Models.User
{
    public class PreviousPosition: Entity
    {
        public int PreviousPositionId { get; set; }
        public int PreviousTeamId { get; set; }
        public int PositionId { get; set; }
        public bool IsActive { get; set; }
        public Nullable<int> CreatedBy { get; set; }
        public Nullable<DateTime> CreatedDate { get; set; }
        public Nullable<int> UpdatedBy { get; set; }
        public Nullable<DateTime> UpdatedDate { get; set; }
        public Nullable<int> DeletedBy { get; set; }
        public Nullable<DateTime> DeletedDate { get; set; }

        [ForeignKey("PreviousTeamId")]
        public virtual PreviousTeam PreviousTeam { get; set; }
        [ForeignKey("PositionId")]
        public virtual Position Position { get; set; }
    }
}
