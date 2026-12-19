using System.ComponentModel;
using System.ComponentModel.DataAnnotations.Schema;
using Repository.Pattern.Ef6;

namespace PPN.Entities.Models.Notification
{
    public class MessageTemplateSpModel
    {
        public int Id { get; set; }
        public string Name { get; set; }
        public string BccEmailAddresses { get; set; }
        public string Subject { get; set; }
        public string Body { get; set; }
        public bool IsActive { get; set; }
        public string DisplayName { get; set; }
        public int EmailAccountId { get; set; }
        public string Email { get; set; }
        public string EmailAccountName { get; set; }
    }
    public class MessageTemplate : Entity
    {
        public int Id { get; set; }
        public string Name { get; set; }
        public string BccEmailAddresses { get; set; }
        public string Subject { get; set; }
        public string Body { get; set; }
        public bool IsActive { get; set; }
        [DisplayName("Email Account")]
        public int EmailAccountId { get; set; }
        public string EmailAccountName { get { return EmailAccount.DisplayName; } }

        [ForeignKey("EmailAccountId")]
        public virtual EmailAccount EmailAccount { get; set; }
    }

    /*public class MessageTemplateModel
    {
        public int Id { get; set; }
        public string Name { get; set; }
        public string BccEmailAddresses { get; set; }
        public string Subject { get; set; }
        public string Body { get; set; }
        public bool IsActive { get; set; }
        [DisplayName("Email Account")]
        public int EmailAccountId { get; set; }
        public string Email { get; set; }
        public string DisplayName { get; set; }
        public string Host { get; set; }
        public int Port { get; set; }
        public string Username { get; set; }
        public string Password { get; set; }
        public bool EnableSsl { get; set; }
        public bool UseDefaultCredentials { get; set; }
        
    }*/

}
