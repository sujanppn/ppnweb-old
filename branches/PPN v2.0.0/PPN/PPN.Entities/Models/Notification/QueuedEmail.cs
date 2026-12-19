using Repository.Pattern.Ef6;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Models.Notification
{
    public class QueuedEmail:Entity
    {
        public int Id { get; set; }
        public int Priority { get; set; }
        public string From { get; set; }
        public string FromName { get; set; }
        public string To { get; set; }
        public string ToName { get; set; }
        public string ReplyTo { get; set; }
        public string ReplyToName { get; set; }
        public string CC { get; set; }
        public string Bcc { get; set; }
        public string Subject { get; set; }
        public string Body { get; set; }
        public string AttachmentFilePath { get; set; }
        public string AttachmentFileName { get; set; }
        public DateTime CreatedOnUtc { get; set; }
        public int SentTries { get; set; }
        public Nullable<DateTime> SentOnUtc { get; set; }
        public int EmailAccountId { get; set; }
        public int? OrganizationId { get; set; }
        public int? CreatedBy { get; set; }
        public virtual EmailAccount EmailAccount { get; set; }
        public int? TotalRecipients { get; set; }
    }
}
