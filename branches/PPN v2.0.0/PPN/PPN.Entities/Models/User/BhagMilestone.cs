using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using Repository.Pattern.Ef6;

namespace PPN.Entities.Models.User
{
    public class BhagMilestone : Entity
    {
        public int BhagMilestoneId { get; set; }
        public string BhagMilestoneName { get; set; }
        public int BhagId { get; set; }
        public Int16 CompletionYearTarget { get; set; }
        public string Status { get; set; }
        public int DisplayOrder { get; set; }
        public DateTime CreatedDate { get; set; }
        public int CreatedBy { get; set; }
        public DateTime? UpdatedDate { get; set; }
        public DateTime? DeletedDate { get; set; }

    }
}
