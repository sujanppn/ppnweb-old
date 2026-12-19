using System;
using System.ComponentModel;
using System.Web.Mvc;

namespace PPN.API.Models.Messages
{

    public partial class QueuedEmailModel
    {
        [DisplayName("Id")]
        public int Id { get; set; }
        [DisplayName("Priority")]
        public int Priority { get; set; }
        [DisplayName("From")]
        [AllowHtml]
        public string From { get; set; }
        [DisplayName("From Name")]
        [AllowHtml]
        public string FromName { get; set; }
        [DisplayName("To")]
        [AllowHtml]
        public string To { get; set; }
        [DisplayName("To Name")]
        [AllowHtml]
        public string ToName { get; set; }
        [DisplayName("Reply To")]
        [AllowHtml]
        public string ReplyTo { get; set; }
        [DisplayName("Reply To Name")]

        [AllowHtml]
        public string ReplyToName { get; set; }
        [DisplayName("CC")]

        [AllowHtml]
        public string CC { get; set; }
        [DisplayName("Bcc")]
        [AllowHtml]
        public string Bcc { get; set; }
        [DisplayName("Subject")]
        [AllowHtml]
        public string Subject { get; set; }
        
        [DisplayName("Body")]
        [AllowHtml]
        public string Body { get; set; }

        [DisplayName("Created On")]
        public DateTime CreatedOn { get; set; }

        [DisplayName("Sent Tries")]
        public int SentTries { get; set; }

        [DisplayName("Sent On")]
        public DateTime? SentOn { get; set; }
        [DisplayName("EmailAccountName")]

        [AllowHtml]
        public string EmailAccountName { get; set; }
    }
}