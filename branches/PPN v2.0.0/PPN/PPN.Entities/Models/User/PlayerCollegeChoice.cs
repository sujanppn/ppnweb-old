using Repository.Pattern.Ef6;
using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations.Schema;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Models.User
{
    public class PlayerCollegeChoice:Entity
    {
        public int CollegeChoiceId { get; set; }
        public Nullable<int> UserId { get; set; }
        public string TopCollegeName { get; set; }
        public string MajorSubject { get; set; }
        public Nullable<decimal> FinancialAid { get; set; }
        public int CollegePriority { get; set; }
        public Nullable<int> VisibilityMode { get; set; }
        public bool IsActive { get; set; }
        public Nullable<int> CreatedBy { get; set; }
        public Nullable<DateTime> CreatedDate { get; set; }
        public Nullable<int> UpdatedBy { get; set; }
        public Nullable<DateTime> UpdatedDate { get; set; }
        public Nullable<int> DeletedBy { get; set; }
        public Nullable<DateTime> DeletedDate { get; set; }
        [ForeignKey("UserId")]
        public virtual UserInfo UserInfo { get; set; }
        [ForeignKey("CreatedBy")]
        public virtual UserInfo CreatedByUserInfo { get; set; }
        [ForeignKey("UpdatedBy")]
        public virtual UserInfo UpdatedByUserInfo { get; set; }
        [ForeignKey("DeletedBy")]
        public virtual UserInfo DeletedByUserInfo { get; set; }
    }
}
