using Repository.Pattern.Ef6;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Models.Coach
{
    public class CoachTitleModel : Entity
    {
        public int CoachTitleId { get; set; }
        public string CoachTitle { get; set; }
        public string ShortName { get; set; }
        public string Remarks { get; set; }
        public bool   IsActive { get; set; }
        public Nullable<DateTime> CreatedDate { get; set; }
        public Nullable<DateTime> UpdatedDate { get; set; }
        public Nullable<DateTime> DeletedDate { get; set; }

    }
}
