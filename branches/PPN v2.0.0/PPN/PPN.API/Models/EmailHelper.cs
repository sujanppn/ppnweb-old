using System;
using System.Configuration;
using System.Linq;
using Elmah;
using PPN.API.Helper;
using PPN.Entities.Models.Notification;
using PPN.Entities.Models.User;
using PPN.Service;
using PPN.Service.Notification;
using Repository.Pattern.UnitOfWork;

namespace PPN.API.Models
{
    public interface IEmailService
    {
        void SendRegisterEmail(Guid guid, string name, string email);
        void SendForgotPasswordLink(UserInfo user);
        bool SendEmail(string fromEmail, string toEmail, string subject, string body, string from, string cc, string bcc);

    }
    public class EmailHelper: IEmailService
    {
        private readonly IUnitOfWorkAsync _unitOfWorkAsync;
      //  private readonly IVerifyTokenService _verifyTokenService;
        private readonly IEmailAccountService _emailAccountService;
        private readonly IMessageTemplateService _messageTemplateService;
        private readonly IQueuedEmailService _queuedEmailService;

        public EmailHelper(IUnitOfWorkAsync unitOfWorkAsync,  IEmailAccountService emailAccountService,
                IMessageTemplateService messageTemplateService, IQueuedEmailService queuedEmailService)
        {
            _unitOfWorkAsync = unitOfWorkAsync;
           // _verifyTokenService = verifyTokenService;
            _emailAccountService = emailAccountService;
            _messageTemplateService = messageTemplateService;
            _queuedEmailService = queuedEmailService;

        }
        
        public void SendRegisterEmail(Guid guid, string name, string email)
        {
            var registerNewTemplate = _messageTemplateService.GetMessageTemplateByName("SignUpVerification");
            if (registerNewTemplate == null)
                return;
            var emailAccount = registerNewTemplate.EmailAccount;
            var body = registerNewTemplate.Body;
            body = body.Replace("%WEBURL%",UtilityHelpers.GetAppSettings("WebURL"));
            body = body.Replace("%FULLNAME%", name).Replace("%TokenGuid%", guid.ToString());
            var queuedEmail = new QueuedEmail
            {
                AttachmentFileName = null,
                AttachmentFilePath = null,
                Bcc = registerNewTemplate.BccEmailAddresses,
                Body = body,
                CC = null,
                CreatedOnUtc = DateTime.UtcNow,
                EmailAccountId = emailAccount.Id,
                From = emailAccount.Email,
                FromName = emailAccount.DisplayName,
                Priority = 10,
                ReplyTo = null,
                ReplyToName = null,
                SentTries = 0,
                Subject = registerNewTemplate.Subject,
                To = email,
                ToName = ""
            };
            //queuedEmail.SentOnUtc = null,
            _queuedEmailService.InsertQueuedEmail(queuedEmail, null, null, true);
            _unitOfWorkAsync.SaveChanges();
        }

        public bool SendEmail(string fromEmail, string toEmail, string subject, string body, string from, string cc, string bcc)
        {
            try
            {
                var emailAccount = _emailAccountService.Query(x => x.DisplayName == "PPN Sports").Select().FirstOrDefault();
                if (emailAccount == null)
                    emailAccount = _emailAccountService.Queryable().FirstOrDefault();
                var queuedEmail = new QueuedEmail
                {
                    AttachmentFileName = null,
                    AttachmentFilePath = null,
                    Bcc = bcc,
                    Body = body,
                    CC = cc,
                    CreatedOnUtc = DateTime.UtcNow,
                    EmailAccountId = emailAccount.Id,
                    From = fromEmail,
                    FromName = @from,
                    Priority = 10,
                    ReplyTo = null,
                    ReplyToName = null,
                    SentTries = 0,
                    Subject = subject,
                    To = toEmail,
                    ToName = ""
                };

                _queuedEmailService.InsertQueuedEmail(queuedEmail);

            _unitOfWorkAsync.SaveChanges();
            return true;
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                return false;
            }
        }
        public class SmtpDetails
        {
            public bool EnableSsl { get; set; }
            public int PortNO { get; set; }
            public string SmtpServer { get; set; }
            public string UserName { get; set; }
            public string Password { get; set; }
        }

        private static SmtpDetails GetSmtpDetails()
        {
            var objAppSettingsReader = new AppSettingsReader();
            var objSmtpDetails = new SmtpDetails();
            objSmtpDetails.EnableSsl = Convert.ToBoolean(objAppSettingsReader.GetValue("EnableSsl", typeof(string)));
            objSmtpDetails.UserName = objAppSettingsReader.GetValue("NotificationEmail", typeof(string)).ToString();
            objSmtpDetails.Password = objAppSettingsReader.GetValue("NotificationPassword", typeof(string)).ToString();
            objSmtpDetails.PortNO = Convert.ToInt32(objAppSettingsReader.GetValue("SmtpPort", typeof(string)));
            objSmtpDetails.SmtpServer = objAppSettingsReader.GetValue("SmtpServer", typeof(string)).ToString();
            return objSmtpDetails;
        }
        public void SendForgotPasswordLink(UserInfo user)
        {
            var forgotPasswordTemplate = _messageTemplateService.GetMessageTemplateByName("ForgotPassword");
            if (forgotPasswordTemplate == null)
                return;
            //var emailAccount = _emailAccountService.Query(x => x.Email == "no-reply@ppnsports.com").Select().FirstOrDefault();
            var emailAccount = forgotPasswordTemplate.EmailAccount;
            //var sb = new StringBuilder();
            var body = forgotPasswordTemplate.Body;
            body = body.Replace("%Password%", EncryptionHelper.Decrypt(user.UserPassword));
            body = body.Replace("%User%", user.FirstName);
            //string tokenGuid = _verifyTokenService.GenerateInviteToken(user.UserId, (int)CommonEnums.VerifyTokenType.InvitePlayerOrCoach);
            //body = body.Replace("%TokenGuid%", tokenGuid);
            var queuedEmail = new QueuedEmail
            {
                AttachmentFileName = null,
                AttachmentFilePath = null,
                Bcc = forgotPasswordTemplate.BccEmailAddresses,
                Body = body,
                CC = null,
                CreatedOnUtc = DateTime.UtcNow,
                EmailAccountId = emailAccount.Id,
                From = emailAccount.Email,
                FromName = emailAccount.DisplayName,
                Priority = 10,
                ReplyTo = null,
                ReplyToName = null,
                SentTries = 0,
                Subject = forgotPasswordTemplate.Subject,
                To = user.UserEmail,
                ToName = ""
            };
            //queuedEmail.SentOnUtc = null,
            _queuedEmailService.InsertQueuedEmail(queuedEmail);
            _unitOfWorkAsync.SaveChanges();
        }
    }

}