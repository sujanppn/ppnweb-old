using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations.Schema;
using System.Data;
using System.Text;
using CodeFirstStoredProcs;

namespace PPN.Entities.StoredProcedures.Models.EmailScheduler
{

    /// <summary>
    /// Get input param
    /// </summary>
    public partial class QueuedEmail_GetInput
    {
        [StoredProcAttributes.Name("Id")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int Id { get; set; }

        [StoredProcAttributes.Name("SentTries")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int SentTries { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int PageSize { get; set; }

    }

    /// <summary>
    /// update input param
    /// </summary>
    public partial class QueuedEmail_UpdateInput
    {
       
        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("Id")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int Id { get; set; }

        [StoredProcAttributes.Name("Priority")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int Priority { get; set; }

        [StoredProcAttributes.Name("From")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string From { get; set; }

        [StoredProcAttributes.Name("FromName")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string FromName { get; set; }

        [StoredProcAttributes.Name("To")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string To { get; set; }

        [StoredProcAttributes.Name("ToName")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ToName { get; set; }

        [StoredProcAttributes.Name("ReplyTo")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ReplyTo { get; set; }

        [StoredProcAttributes.Name("ReplyToName")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ReplyToName { get; set; }

        [StoredProcAttributes.Name("CC")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string CC { get; set; }

        [StoredProcAttributes.Name("Bcc")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string Bcc { get; set; }

        [StoredProcAttributes.Name("Subject")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string Subject { get; set; }

        [StoredProcAttributes.Name("Body")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string Body { get; set; }

        [StoredProcAttributes.Name("CreatedOnUtc")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.DateTime)]
        public DateTime? CreatedOnUtc { get; set; }

        [StoredProcAttributes.Name("TotalRecipients")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? TotalRecipients { get; set; }

        [StoredProcAttributes.Name("SentTries")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int SentTries { get; set; }

        [StoredProcAttributes.Name("SentOnUtc")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.DateTime)]
        public DateTime? SentOnUtc { get; set; }

        [StoredProcAttributes.Name("EmailAccountId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? EmailAccountId { get; set; }
        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        //[StoredProcAttributes.Name("CreatedBy")]
        //[StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        //public int? CreatedBy { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryID")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
        public string ReturnPrimaryID { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(200)]
        public string MsgText { get; set; }

    }

    /// <summary>
    /// Model After Get Operation
    /// </summary>

    public partial class QueuedEmailModel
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
         public string CreatedOnUtc { get; set; }
        public int SentTries { get; set; }
        public string SentOnUtc { get; set; }
        public int EmailAccountId { get; set; }
        public string Email { get; set; }
        public string DisplayName { get; set; }
        public string Host { get; set; }
        public int Port { get; set; }
        public string Username { get; set; }
        public string Password { get; set; }
        public bool EnableSsl { get; set; }
        public bool UseDefaultCredentials { get; set; }
        public TotalEmailSentTodayModel totalMailsSentToday { get; set; }
    }

    public class TotalEmailSentTodayModel
    {
        public int TotalSendFromEmail1 { get; set; }
        public int TotalSendFromEmail2 { get; set; }
    }


  
}
