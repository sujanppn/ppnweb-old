using PPN.Entities.Models.User;
using Repository.Pattern.Ef6;
using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations.Schema;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Models.Lookups
{
    public class AvailableState: Entity
    {
        public short AvailableId { get; set; }
        public string AvailState { get; set; }
        public string LookupName { get; set; }
        public bool IsActive { get; set; }
        public bool? DisplayToUser { get; set; }
        public Nullable<int> CreatedBy { get; set; }
        public Nullable<DateTime> CreatedDate { get; set; }
        public Nullable<int> UpdatedBy { get; set; }
        public Nullable<DateTime> UpdatedDate { get; set; }
        public Nullable<int> DeletedBy { get; set; }
        public Nullable<DateTime> DeletedDate { get; set; }
        [ForeignKey("CreatedBy")]
        public virtual UserInfo CreatedByUserInfo { get; set; }
        [ForeignKey("UpdatedBy")]
        public virtual UserInfo UpdatedByUserInfo { get; set; }
        [ForeignKey("DeletedBy")]
        public virtual UserInfo DeletedByUserInfo { get; set; }
    }
}
