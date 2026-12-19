using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace PPN.API.ViewModel
{
    public class BhagMilestoneViewModel
    {
        public int BhagMilestoneId { get; set; }
        public string BhagMilestoneName { get; set; }
        public int BhagId { get; set; }
        public Int16 CompletionYearTarget { get; set; }
        public string Status { get; set; }
        public DateTime CreatedDate { get; set; }
        public int CreatedBy { get; set; }
        public DateTime? UpdatedDate { get; set; }
        public DateTime? DeletedDate { get; set; }
        public int? UserId { get; set; }
        public int DisplayOrder { get; set; }
        public bool IsDeleted { get; set; }

        public int? RequestingUserId { get; set; }

        public List<BhagMilestoneViewModel> BhagMilestoneViewModelList { get; set; }
    }
}