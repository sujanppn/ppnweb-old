using Repository.Pattern.Ef6;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Models.Notification
{
    public class Notification : Entity
    {
        public int NotificationId { get; set; }
        public Nullable<int> MessageFrom { get; set; }
        public string FromType { get; set; }
        public string ShortMessage { get; set; }
        public string MessageDetail { get; set; }
        public string MessageDetailMobile { get; set; }
        public string MessageCategory { get; set; }
        public string URL { get; set; }
        public Nullable<int> MessageTo { get; set; }
        public string ToType { get; set; }
        public Nullable<DateTime> EmailOn { get; set; }
        public Nullable<DateTime> ValidFrom { get; set; }
        public Nullable<DateTime> ValidTo { get; set; }
        public string Module { get; set; }
        public string Action { get; set; }
        public DateTime CreatedDate { get; set; }
    }
}