using Newtonsoft.Json.Linq;
using PPN.API.Helper;
using PPN.Entities.StoredProcedures.Models;
using PPN.Entities.StoredProcedures.Models.EmailScheduler;
using PPN.Service.Common;
using PPN.Service.Notification;
using PPN.Service.Scheduler;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Web;

namespace PPN.API.ViewModelService.Notification
{
    public interface IEventNotificationViewModelService
    {
        void GetDetailForEventRefundNotification(EventRefundNotificationModel model);
    }

    public class EventNotificationViewModelService : IEventNotificationViewModelService
    {
        private readonly IQueuedEmailSpService _queuedEmailService;
        private readonly INotificationTemplateService _notificationTemplateService;
        private readonly IPushNotificationSender _pushNotificationSender;
        private readonly ICommonSystemAndJobService _commonSystemAndJobService;
        private readonly INotificationViewService _notificationViewService;
        private readonly ITaskService _taskService;

        public EventNotificationViewModelService(IQueuedEmailSpService queuedEmailSpService,
            INotificationTemplateService notificationTemplateService,
            IPushNotificationSender pushNotificationSender,
            ICommonSystemAndJobService commonSystemAndJobService,
            INotificationViewService notificationViewService,
            ITaskService taskService)
        {
            _queuedEmailService = queuedEmailSpService;
            _notificationTemplateService = notificationTemplateService;
            _pushNotificationSender = pushNotificationSender;
            _commonSystemAndJobService = commonSystemAndJobService;
            _notificationViewService = notificationViewService;
            _taskService = taskService;
        }

        public void GetDetailForEventRefundNotification(EventRefundNotificationModel model)
        {

            if (model.AdminNotification == true && model.OrgId.HasValue)
            {
                model.Admin = _taskService.GetOrgAdmins(model.OrgId.Value);
            }

            var template = _commonSystemAndJobService.GetMessageTemplateByName("EventRefundNotify");
            if (template != null)
            {
                string templateBodyUser = CommonHelper.RenderPartial("~/Views/EmailTemplates/EventMeta/RefundNotifyUser.cshtml", model);
                template.Subject = template.Subject.Replace("%AMOUNT%", CommonHelper.GetUsdAmount(model.RefundAmount));
                var emailToUser = new QueuedEmail_UpdateInput()
                {
                    ActionType = "ADD",
                    Priority = 20,
                    OrganizationId = model.OrgId.Value,
                    CreatedOnUtc = DateTime.UtcNow,
                    SentOnUtc = DateTime.UtcNow,
                    Subject = template.Subject,
                    Body = templateBodyUser,
                    EmailAccountId = template.EmailAccountId,
                    From = template.Email,
                    FromName = template.EmailAccountName,
                    Bcc = CommonHelper.PpnAdminBcc(),
                    CC = "",
                    To = model.RefundedToUserEmail,
                    ToName = model.RefundedToUsername
                };
                _queuedEmailService.UpdateQueuedEmail(ref emailToUser);

                string templateBodyAdmin = CommonHelper.RenderPartial("~/Views/EmailTemplates/EventMeta/RefundNotifyAdmin.cshtml", model);
                template.Subject = template.Subject.Replace("%AMOUNT%", CommonHelper.GetUsdAmount(model.RefundAmount));
                var emailToAdmin = new QueuedEmail_UpdateInput()
                {
                    ActionType = "ADD",
                    Priority = 20,
                    OrganizationId = model.OrgId.Value,
                    CreatedOnUtc = DateTime.UtcNow,
                    SentOnUtc = DateTime.UtcNow,
                    Subject = template.Subject,
                    Body = templateBodyAdmin,
                    EmailAccountId = template.EmailAccountId,
                    From = template.Email,
                    FromName = template.EmailAccountName,
                    Bcc = CommonHelper.PpnAdminBcc(),
                    CC = "",
                    To = model.RefundedByUserEmail,
                    ToName = model.RefundedByUsername
                };
                _queuedEmailService.UpdateQueuedEmail(ref emailToAdmin);
            }
            const string code = "EVNT001";
            var customData = new JObject(){{"Module", "EventMeta"},
                        {"Action", string.Empty}};
            var notification = _notificationTemplateService.GetNotificationTemplateByCode(code);
            // convert list of admin user id to array.
            if (notification != null)
            {
                notification.Title = notification.Title.Replace("%AMOUNT%", CommonHelper.GetUsdAmount(model.RefundAmount));

                if (model.Admin != null)
                {
                    if (model.Admin.Any())
                    {
                        var sbMain = new StringBuilder();
                        sbMain.Append(notification.SelfText);

                        sbMain.Replace("%AMOUNT%", CommonHelper.GetUsdAmount(model.RefundAmount));
                        sbMain.Replace("%USERNAME%", model.RefundedToUsername);
                        sbMain.Replace("%EVENT%", model.EventTitle);
                        sbMain.Replace("%REFUNDEDDATE%", model.RefundedDate.ToShortDateString());
                        sbMain.Replace("%EVENTDATE%", model.EventDate.ToShortDateString());

                        _notificationViewService.PushNotification(model.RefundedByUserId.Value, null, model.Admin.Select(x => x.AdminUserId).ToArray(), notification.Title, notification.Title, sbMain.ToString(), DateTime.UtcNow, "O", "P", "");
                        _pushNotificationSender.SendNotificationToDevice(model.Admin.Select(x => x.AdminUserId).ToArray(), CommonHelper.RemoveTags(sbMain), customData);
                    }
                }
                if (!string.IsNullOrEmpty(notification.Text) && model.RefundedToUserId > 0)
                {
                    var sbSelfText = new StringBuilder();
                    sbSelfText.Append(notification.Text);
                    sbSelfText.Replace("%AMOUNT%", CommonHelper.GetUsdAmount(model.RefundAmount));
                    sbSelfText.Replace("%ORGNAME%", model.OrganizationName);
                    sbSelfText.Replace("%EVENT%", model.EventTitle);
                    sbSelfText.Replace("%REFUNDEDDATE%", model.RefundedDate.ToShortDateString());
                    sbSelfText.Replace("%EVENTDATE%", model.EventDate.ToShortDateString());

                    _notificationViewService.PushNotification(model.RefundedToUserId.Value, null, new int[] { model.RefundedToUserId.Value }, notification.Title, notification.Title, sbSelfText.ToString(), DateTime.UtcNow, "O", "P", "");

                    var sbMobileText = new StringBuilder();
                    sbMobileText.Append(notification.TextMobile);
                    sbMobileText.Replace("%AMOUNT%", CommonHelper.GetUsdAmount(model.RefundAmount))
                        .Replace("%ORGNAME%", model.OrganizationName)
                        .Replace("%EVENT%", model.EventTitle);
                    _pushNotificationSender.SendNotificationToDevice(new int[] { model.RefundedToUserId.Value }, CommonHelper.RemoveTags(sbMobileText), customData);

                }
            }
        }
    }
}