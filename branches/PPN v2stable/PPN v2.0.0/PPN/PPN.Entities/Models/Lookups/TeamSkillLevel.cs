using PPN.Entities.Models.Sports;
using Repository.Pattern.Ef6;
using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations.Schema;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Models.Lookups
{
    public class TeamSkillLevel : Entity
    {
        public int TeamSkillLevelId { get; set; }
        public Nullable<int> SportsId { get; set; }
        public string TeamSkillName { get; set; }
        public int DisplayOrder { get; set; }
        public string ShortName { get; set; }
        public bool IsActive { get; set; }
        public Nullable<int> CreatedBy { get; set; }
        public Nullable<DateTime> CreatedDate { get; set; }
        public Nullable<int> UpdatedBy { get; set; }
        public Nullable<DateTime> UpdatedDate { get; set; }
        public Nullable<int> DeletedBy { get; set; }
        public DateTime? DeletedDate { get; set; }

        [ForeignKey("SportsId")]
        public virtual SportsType SportsType { get; set; }
    }
}
