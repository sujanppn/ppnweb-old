using Newtonsoft.Json.Linq;
using PPN.API.Helper;
using PPN.Entities;
using PPN.Entities.StoredProcedures.Models.Contract;
using PPN.Entities.StoredProcedures.Models.EmailScheduler;
using PPN.Service.Common;
using PPN.Service.Notification;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Web;

namespace PPN.API.ViewModelService.Notification
{
    /*
    public interface IOrganizationContractNotificationViewModelService
    {
        void ContractUpdatedNotification(ContractUpdatedNotificationModel notification);
        void ContractAcknowledgedNotification(ContractAcknowledgedNotificationModel notification);
    }

    public class OrganizationContractNotificationViewModelService : IOrganizationContractNotificationViewModelService
    {
        private readonly IQueuedEmailSpService _queuedEmailService;
        private readonly INotificationTemplateService _notificationTemplateService;
        private readonly ICommonSystemAndJobService _commonSystemAndJobService;
        private readonly INotificationViewService _notificationViewService;
        private readonly IPushNotificationSender _pushNotificationSender;


        public OrganizationContractNotificationViewModelService(IQueuedEmailSpService queuedEmailSpService, INotificationTemplateService notificationTemplateService,
            ICommonSystemAndJobService commonSystemAndJobService, INotificationViewService notificationViewService, IPushNotificationSender pushNotificationSender)
        {
            _notificationTemplateService = notificationTemplateService;
            _queuedEmailService = queuedEmailSpService;
            _commonSystemAndJobService = commonSystemAndJobService;
            _notificationViewService = notificationViewService;
            _pushNotificationSender = pushNotificationSender;

        }
        public void ContractUpdatedNotification(ContractUpdatedNotificationModel notification)
        {
            //Email Notification 
            var template = _commonSystemAndJobService.GetMessageTemplateByName("OrgContractUpdated");  
            if (template != null)
            {
                string templateBody = CommonHelper.RenderPartial("~/Views/EmailTemplates/OrgContract/OrgContractUpdated.cshtml", notification);
                template.Subject = template.Subject.Replace("%ORGNAME%", notification.OrgName);
                var emailToSend = new QueuedEmail_UpdateInput()
                {
                    ActionType = "ADD",
                    Priority = 20,
                    OrganizationId = notification.OrgId,
                    CreatedOnUtc = DateTime.UtcNow,
                    SentOnUtc = DateTime.UtcNow,
                    Subject = template.Subject,
                    Body = templateBody,
                    EmailAccountId = template.EmailAccountId,
                    From = template.Email,
                    FromName = template.EmailAccountName,
                    Bcc = "",
                    CC = "",
                    To = notification.PlayerEmail,
                    ToName = notification.PlayerName
                };

                if (!string.IsNullOrEmpty(notification.OrgName))
                {
                    emailToSend.FromName = notification.OrgName;
                }

                _queuedEmailService.UpdateQueuedEmail(ref emailToSend);
            }

            string code = "CON001";
            var reservationNotification = _notificationTemplateService.GetNotificationTemplateByCode(code);
            if (reservationNotification != null)
            {
                var sbTitle = new StringBuilder();
                sbTitle.Append(reservationNotification.Title);

                var sbMain = new StringBuilder();
                sbMain.Append(reservationNotification.Text);
                sbMain.Replace("%ORGNAME%", notification.OrgName);
                _notificationViewService.PushNotification(notification.UserId, null, notification.Receivers.ToArray(), sbTitle.ToString(), sbTitle.ToString(), sbMain.ToString(), DateTime.UtcNow, "O", "P", "");
                var sbMobileText = new StringBuilder();
                sbMobileText.Append(reservationNotification.TextMobile);
                sbMobileText.Replace("%ORGNAME%", notification.OrgName);
                var customData = new JObject(){
                        {"Module", "OrgContractUpdated"},
                        {"Action", string.Empty}
                    };
                _pushNotificationSender.SendNotificationToDevice(notification.Receivers.ToArray(), sbMobileText.ToString(), customData);
            }
        }

        public void ContractAcknowledgedNotification(ContractAcknowledgedNotificationModel notification)
        {
            var admin = _commonSystemAndJobService.GetOrgAdmins(notification.OrganizationId);
            var template = _commonSystemAndJobService.GetMessageTemplateByName("OrgContractAcknowledged");
            if (template != null && admin.Any())
            {
                string templateBody = CommonHelper.RenderPartial("~/Views/EmailTemplates/OrgContract/OrgContractAcknowledged.cshtml", notification);
                template.Subject = template.Subject.Replace("%ORGNAME%", notification.OrganizationName);
                var toemail = "";
                if (admin.Any(x => x.IsOwner == true))
                {
                    toemail = admin.FirstOrDefault(x => x.IsOwner == true).Email;
                }
                var emailToSend = new QueuedEmail_UpdateInput()
                {
                    ActionType = "ADD",
                    Priority = 20,
                    OrganizationId = notification.OrganizationId,
                    CreatedOnUtc = DateTime.UtcNow,
                    SentOnUtc = DateTime.UtcNow,
                    Subject = template.Subject,
                    Body = templateBody,
                    EmailAccountId = template.EmailAccountId,
                    From = template.Email,
                    FromName = template.EmailAccountName,
                    Bcc = "",
                    CC = string.Join(";", admin.Where(x => x.IsOwner != true).Select(a => a.Email.ToString())),
                    To = toemail,
                    ToName = ""
                };
                _queuedEmailService.UpdateQueuedEmail(ref emailToSend);

            }
            string code = "CON002";
            var customData = new JObject(){
                        {"Module", "OrgContractAcknowledged"},
                        {"Action", string.Empty}
                    };
            var mobileTemplate = _notificationTemplateService.GetNotificationTemplateByCode(code);
            
            var fullName = notification.UserFullName;

            var orgName = notification.OrganizationName;

            if (mobileTemplate != null)
            {
                if (admin.Any())
                {
                    var sbMain = new StringBuilder();
                    sbMain.Append(mobileTemplate.Text);
                    sbMain.Replace("%USERNAME%", fullName);
                    sbMain.Replace("%ORGNAME%", orgName);

                    _notificationViewService.PushNotification(notification.UserId, null, admin.Select(x => x.AdminUserId).ToArray(), mobileTemplate.Title, mobileTemplate.Title, sbMain.ToString(), DateTime.UtcNow, "C", "C", null);
                    var sbMobileText = new StringBuilder();
                    sbMobileText.Append(mobileTemplate.TextMobile);
                    sbMobileText.Replace("%USERNAME%", fullName);
                    sbMobileText.Replace("%ORGNAME%", orgName);
                    _pushNotificationSender.SendNotificationToDevice(admin.Select(x => x.AdminUserId).ToArray(), CommonHelper.RemoveTags(sbMain), customData);
                }
            }
        }

    }

   */
}