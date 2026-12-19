using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Web.Configuration;
using Newtonsoft.Json.Linq;
using PPN.API.Helper;
using PPN.Entities.StoredProcedures.Models;
using PPN.Entities.StoredProcedures.Models.EmailScheduler;
using PPN.Entities.StoredProcedures.Models.License;
using PPN.Service.Common;
using PPN.Service.License;
using PPN.Service.Notification;

namespace PPN.API.ViewModelService.Notification
{
    public interface ILicenseNotificationViewModelService
    {
        void OrgLicenseBillReadyNotify(OrgLicenseBillDetailResponseModel data);
        void OrgLicenseBillDueNotify(OrgLicenseBillDetailResponseModel data);
        void OrgLicensePaymentSuccessNotification(PaymentCommonEmailAndPushNotificationModel notificationModel);
        void OrgLicenseBillPaymentFailedNotify(OrgLicenseBillDetailResponseModel data);
        void OrgLicenseCancelNotify(OrgLicenseCancelResponseModel data);
        void OrgLicenseToBeDowngradeNotify(OrgLicenseToBeDowngradeModel notificationModel);
        void OrgLicenseDowngradedNotify(OrgLicenseToBeDowngradeModel model);
    }
    public class LicenseNotificationViewModelService : ILicenseNotificationViewModelService
    {
        private readonly IQueuedEmailSpService _queuedEmailService;
        private readonly INotificationTemplateService _notificationTemplateService;
        private readonly IPushNotificationSender _pushNotificationSender;
        private readonly ICommonSystemAndJobService _commonSystemAndJobService;
        private readonly INotificationViewService _notificationViewService;
        private readonly ILicenseService _licenseService;
        public LicenseNotificationViewModelService(IQueuedEmailSpService queuedEmailSpService, INotificationTemplateService notificationTemplateService,
            IPushNotificationSender pushNotificationSender, ICommonSystemAndJobService commonSystemAndJobService, INotificationViewService notificationViewService, ILicenseService licenseService)
        {
            _queuedEmailService = queuedEmailSpService;
            _notificationTemplateService = notificationTemplateService;
            _pushNotificationSender = pushNotificationSender;
            _commonSystemAndJobService = commonSystemAndJobService;
            _notificationViewService = notificationViewService;
            _licenseService = licenseService;
        }
        public void OrgLicenseBillDueNotify(OrgLicenseBillDetailResponseModel model)
        {
            var template = _commonSystemAndJobService.GetMessageTemplateByName("OrgLicenseBillDueNotify", model.OrgLicenseBillDetail.OrganizationId);
            if (template != null)
            {
                string templateBody = CommonHelper.RenderPartial("~/Views/EmailTemplates/OrgLicense/BillDueNotify.cshtml", model);
                template.Subject = template.Subject.Replace("%OrgName%", model.OrgLicenseBillDetail.OrganizationName);
                var emailToSend = new QueuedEmail_UpdateInput()
                {
                    ActionType = "ADD",
                    Priority = 20,
                    OrganizationId = model.OrgLicenseBillDetail.OrganizationId,
                    CreatedOnUtc = DateTime.UtcNow,
                    SentOnUtc = DateTime.UtcNow,
                    Subject = template.Subject,
                    Body = templateBody,
                    EmailAccountId = template.EmailAccountId,
                    From = template.Email,
                    FromName = template.EmailAccountName,
                    Bcc = "",
                    CC = "",
                    To = model.OrgLicenseBillDetail.OrgEmail,
                    ToName = model.OrgLicenseBillDetail.FullName
                };
                _queuedEmailService.UpdateQueuedEmail(ref emailToSend);

            }
            const string code = "ORGLIC004";
            var customData = new JObject(){{"Module", "OrgLicenseBill"},
                        {"Action", string.Empty}};
            var notification = _notificationTemplateService.GetNotificationTemplateByCode(code);
            // convert list of admin user id to array.
            if (notification != null)
            {
                if (!string.IsNullOrEmpty(notification.Text))
                {
                    var sbSelfText = new StringBuilder();
                    sbSelfText.Append(notification.Text);
                    sbSelfText.Replace("%Amount%", CommonHelper.GetUsdAmount(model.OrgLicenseBillDetail.TotalAmount));
                    sbSelfText.Replace("%OrgName%", model.OrgLicenseBillDetail.OrganizationName);
                    sbSelfText.Replace("%InvoiceNumber%", model.OrgLicenseBillDetail.BillId.ToString());
                    notification.Title = notification.Title.Replace("%OrgName%", model.OrgLicenseBillDetail.OrganizationName);
                    notification.TextMobile = notification.TextMobile.Replace("%OrgName%", model.OrgLicenseBillDetail.OrganizationName);
                    notification.TextMobile = notification.TextMobile.Replace("%Amount%", CommonHelper.GetUsdAmount(model.OrgLicenseBillDetail.TotalAmount));
                    notification.TextMobile = notification.TextMobile.Replace("%InvoiceNumber%", model.OrgLicenseBillDetail.BillId.ToString());

                    _notificationViewService.PushNotification(model.OrgLicenseBillDetail.OrgOwnerId, null, new int[] { model.OrgLicenseBillDetail.OrgOwnerId }, notification.Title, notification.Title, sbSelfText.ToString(), DateTime.UtcNow, "O", "P", "");
                    _pushNotificationSender.SendNotificationToDevice(new int[] { model.OrgLicenseBillDetail.OrgOwnerId }, notification.TextMobile, customData);

                }
            }
        }
        public void OrgLicenseBillPaymentFailedNotify(OrgLicenseBillDetailResponseModel model)
        {
            var template = _commonSystemAndJobService.GetMessageTemplateByName("OrgLicenseBillPaymentFailed", model.OrgLicenseBillDetail.OrganizationId);
            if (template != null)
            {
                string templateBody = CommonHelper.RenderPartial("~/Views/EmailTemplates/OrgLicense/PaymentFailure.cshtml", model);
                template.Subject = template.Subject.Replace("%OrgName%", model.OrgLicenseBillDetail.OrganizationName);
                var emailToSend = new QueuedEmail_UpdateInput()
                {
                    ActionType = "ADD",
                    Priority = 20,
                    OrganizationId = model.OrgLicenseBillDetail.OrganizationId,
                    CreatedOnUtc = DateTime.UtcNow,
                    SentOnUtc = DateTime.UtcNow,
                    Subject = template.Subject,
                    Body = templateBody,
                    EmailAccountId = template.EmailAccountId,
                    From = template.Email,
                    FromName = template.EmailAccountName,
                    Bcc = CommonHelper.PpnAdminBcc(),
                    CC = model.OrgLicenseBillDetail.UserEmail,
                    To = model.OrgLicenseBillDetail.OrgEmail,
                    ToName = model.OrgLicenseBillDetail.FullName
                };
                _queuedEmailService.UpdateQueuedEmail(ref emailToSend);

            }
            const string code = "ORGLIC003";
            var customData = new JObject(){{"Module", "OrgLicenseBill"},
                        {"Action", string.Empty}};
            var notification = _notificationTemplateService.GetNotificationTemplateByCode(code);
            // convert list of admin user id to array.
            if (notification != null)
            {
                if (!string.IsNullOrEmpty(notification.Text))
                {
                    var sbSelfText = new StringBuilder();
                    sbSelfText.Append(notification.Text);
                    sbSelfText.Replace("%Amount%", CommonHelper.GetUsdAmount(model.OrgLicenseBillDetail.TotalAmount));
                    sbSelfText.Replace("%OrgName%", model.OrgLicenseBillDetail.OrganizationName);
                    sbSelfText.Replace("%InvoiceNumber%", model.OrgLicenseBillDetail.BillId.ToString());
                    notification.Title = notification.Title.Replace("%OrgName%", model.OrgLicenseBillDetail.OrganizationName);
                    notification.TextMobile = notification.TextMobile.Replace("%OrgName%", model.OrgLicenseBillDetail.OrganizationName);
                    notification.TextMobile = notification.TextMobile.Replace("%Amount%", CommonHelper.GetUsdAmount(model.OrgLicenseBillDetail.TotalAmount));
                    notification.TextMobile = notification.TextMobile.Replace("%InvoiceNumber%", model.OrgLicenseBillDetail.BillId.ToString());

                    _notificationViewService.PushNotification(model.OrgLicenseBillDetail.OrgOwnerId, null, new int[] { model.OrgLicenseBillDetail.OrgOwnerId }, notification.Title, notification.Title, sbSelfText.ToString(), DateTime.UtcNow, "O", "P", "");
                    _pushNotificationSender.SendNotificationToDevice(new int[] { model.OrgLicenseBillDetail.OrgOwnerId }, notification.TextMobile, customData);

                }
            }
        }
        public void OrgLicenseBillReadyNotify(OrgLicenseBillDetailResponseModel model)
        {
            //ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(model)));
            var template = _commonSystemAndJobService.GetMessageTemplateByName("OrgLicenseBillReadyNotify");
            if (template != null)
            {
                string templateBody = CommonHelper.RenderPartial("~/Views/EmailTemplates/OrgLicense/BillReady.cshtml", model);
                template.Subject = template.Subject.Replace("%OrgName%", model.OrgLicenseBillDetail.OrganizationName);
                var emailToSend = new QueuedEmail_UpdateInput()
                {
                    ActionType = "ADD",
                    Priority = 20,
                    OrganizationId = model.OrgLicenseBillDetail.OrganizationId,
                    CreatedOnUtc = DateTime.UtcNow,
                    SentOnUtc = DateTime.UtcNow,
                    Subject = template.Subject,
                    Body = templateBody,
                    EmailAccountId = template.EmailAccountId,
                    From = template.Email,
                    FromName = template.EmailAccountName,
                    Bcc = "",
                    CC = "",
                    To = model.OrgLicenseBillDetail.UserEmail,
                    ToName = model.OrgLicenseBillDetail.FullName
                };
                _queuedEmailService.UpdateQueuedEmail(ref emailToSend);

            }
            const string code = "ORGLIC001";
            var customData = new JObject(){{"Module", "OrgLicenseBill"},
                        {"Action", string.Empty}};
            var notification = _notificationTemplateService.GetNotificationTemplateByCode(code);
            // convert list of admin user id to array.
            if (notification != null)
            {
                if (!string.IsNullOrEmpty(notification.Text))
                {
                    var sbSelfText = new StringBuilder();
                    sbSelfText.Append(notification.Text);
                    sbSelfText.Replace("%BILLAMOUNT%", CommonHelper.GetUsdAmount(model.OrgLicenseBillDetail.TotalAmount));
                    sbSelfText.Replace("%OrgName%", model.OrgLicenseBillDetail.OrganizationName);
                    notification.Title = notification.Title.Replace("%OrgName%", model.OrgLicenseBillDetail.OrganizationName);
                    notification.TextMobile = notification.TextMobile.Replace("%OrgName%", model.OrgLicenseBillDetail.OrganizationName);
                    notification.TextMobile = notification.TextMobile.Replace("%BILLAMOUNT%", CommonHelper.GetUsdAmount(model.OrgLicenseBillDetail.TotalAmount));

                    _notificationViewService.PushNotification(model.OrgLicenseBillDetail.OrgOwnerId, null, new int[] { model.OrgLicenseBillDetail.OrgOwnerId }, notification.Title, notification.Title, sbSelfText.ToString(), DateTime.UtcNow, "O", "P", "");
                    _pushNotificationSender.SendNotificationToDevice(new int[] { model.OrgLicenseBillDetail.OrgOwnerId }, notification.TextMobile, customData);
                }
            }
        }
        public void OrgLicenseCancelNotify(OrgLicenseCancelResponseModel model)
        {
            var template = _commonSystemAndJobService.GetMessageTemplateByName("OrgLicenseCancel");
            if (template != null)
            {
                string templateBody = CommonHelper.RenderPartial("~/Views/EmailTemplates/OrgLicense/Cancel.cshtml", model);
                var emailToSend = new QueuedEmail_UpdateInput()
                {
                    ActionType = "ADD",
                    Priority = 20,
                    CreatedOnUtc = DateTime.UtcNow,
                    SentOnUtc = DateTime.UtcNow,
                    Subject = template.Subject,
                    Body = templateBody.ToString(),
                    EmailAccountId = template.EmailAccountId,
                    From = template.Email,
                    FromName = template.EmailAccountName,
                    Bcc = CommonHelper.PpnAdminBcc(),
                    CC = "",
                    To = model.UserEmail,
                    ToName = model.Username
                };
                var bcc = WebConfigurationManager.AppSettings["PaymentEmailBCC"];
                if (!String.IsNullOrEmpty(bcc))
                {
                    emailToSend.Bcc = bcc;
                }
                _queuedEmailService.UpdateQueuedEmail(ref emailToSend);
            }

            
            var customData = new JObject() { { "Module", "OrgLicense" }, { "Action", string.Empty } };
            var useridArray = new int[] { model.UserId };

            if (model.InactivatedDate != null)
            {
                const string code = "ORGLIC005";
                var mobileTemplate = _notificationTemplateService.GetNotificationTemplateByCode(code);
                if (mobileTemplate != null)
                {
                    var sbMain = new StringBuilder();
                    sbMain.Append(mobileTemplate.Text);
                    sbMain.Replace("%ORGNAME%", model.OrganizationName);
                    sbMain.Replace("%DATE%",  model.InactivatedDate.Value.ToShortDateString());
                    _notificationViewService.PushNotification(model.UserId, null, useridArray, mobileTemplate.Title, mobileTemplate.Title, sbMain.ToString(), DateTime.UtcNow, "C", "C", null);
                    _pushNotificationSender.SendNotificationToDevice(useridArray, CommonHelper.RemoveTags(sbMain), customData);
                }
            }
            else {
                const string code = "ORGLIC008";
                var mobileTemplate = _notificationTemplateService.GetNotificationTemplateByCode(code);
                if (mobileTemplate != null)
                {
                    var sbMain = new StringBuilder();
                    sbMain.Append(mobileTemplate.Text);
                    sbMain.Replace("%ORGNAME%", model.OrganizationName);
                    sbMain.Replace("%DATE%", DateTime.UtcNow.ToShortDateString());
                    _notificationViewService.PushNotification(model.UserId, null, useridArray, mobileTemplate.Title, mobileTemplate.Title, sbMain.ToString(), DateTime.UtcNow, "C", "C", null);
                    _pushNotificationSender.SendNotificationToDevice(useridArray, CommonHelper.RemoveTags(sbMain), customData);
                }
            }
        }

        public void OrgLicenseDowngradedNotify(OrgLicenseToBeDowngradeModel model)
        {
            var template = _commonSystemAndJobService.GetMessageTemplateByName("OrgLicenseDowngraded");
            if (template != null)
            {
                string templateBody = CommonHelper.RenderPartial("~/Views/EmailTemplates/OrgLicense/Downgraded.cshtml", model);
                var emailToSend = new QueuedEmail_UpdateInput()
                {
                    ActionType = "ADD",
                    Priority = 20,
                    OrganizationId = model.OrganizationId,
                    CreatedOnUtc = DateTime.UtcNow,
                    SentOnUtc = DateTime.UtcNow,
                    Subject = template.Subject,
                    Body = templateBody.ToString(),
                    EmailAccountId = template.EmailAccountId,
                    From = template.Email,
                    FromName = template.EmailAccountName,
                    Bcc = CommonHelper.PpnAdminBcc(),
                    CC = "",
                    To = model.OrganizationEmail,
                    ToName = model.OrganizationName
                };
                var bcc = WebConfigurationManager.AppSettings["PaymentEmailBCC"];
                if (!String.IsNullOrEmpty(bcc))
                {
                    emailToSend.Bcc = bcc;
                }
                _queuedEmailService.UpdateQueuedEmail(ref emailToSend);

            }
            const string code = "ORGLIC007";
            var customData = new JObject() { { "Module", "OrgLicense" }, { "Action", string.Empty } };
            var mobileTemplate = _notificationTemplateService.GetNotificationTemplateByCode(code);

            var useridArray = new int[] { model.OrgOwnerUserId };

            if (mobileTemplate != null)
            {
                string inActivatingDate = model.InActivatedDate.HasValue ? model.InActivatedDate.Value.ToShortDateString() : model.BillToDate.ToShortDateString();
                var sbMain = new StringBuilder();
                sbMain.Append(mobileTemplate.Text);
                sbMain.Replace("%ORGNAME%", model.OrganizationName);
                sbMain.Replace("%DATE%", inActivatingDate);
                sbMain.Replace("%AMOUNT%", CommonHelper.GetUsdAmount(model.TotalAmount));
                _notificationViewService.PushNotification(model.OrgOwnerUserId, null, useridArray, mobileTemplate.Title, mobileTemplate.Title, sbMain.ToString(), DateTime.UtcNow, "C", "C", null);
                var sbMobileText = new StringBuilder();
                sbMobileText.Append(mobileTemplate.TextMobile);
                sbMobileText.Replace("%ORGNAME%", model.OrganizationName);
                sbMobileText.Replace("%AMOUNT%", CommonHelper.GetUsdAmount(model.TotalAmount));
                sbMain.Replace("%DATE%", inActivatingDate);
                _pushNotificationSender.SendNotificationToDevice(useridArray, CommonHelper.RemoveTags(sbMain), customData);
            }
        }

        public void OrgLicensePaymentSuccessNotification(PaymentCommonEmailAndPushNotificationModel model)
        {
            if (model.AdminNotification == true && model.OrgId.HasValue)
            {
                model.Admin = _commonSystemAndJobService.GetOrgAdmins(model.OrgId.Value);
            }
           // var parms = ((IDictionary<string, object>)model.Parms);
            //var orgMembershipName = CommonHelper.GetDictionaryValue(parms, "OrgLicenseName").ToString();
            //Email Notification 
            var template = _commonSystemAndJobService.GetMessageTemplateByName("OrgLicensePaymentConfirmation");
            if (template != null)
            {
                string templateBody = CommonHelper.RenderPartial("~/Views/EmailTemplates/OrgLicense/Success.cshtml", model);
                var emailToSend = new QueuedEmail_UpdateInput()
                {
                    ActionType = "ADD",
                    Priority = 20,
                    OrganizationId = model.OrgId,
                    CreatedOnUtc = DateTime.UtcNow,
                   // SentOnUtc = DateTime.UtcNow,
                    Subject = template.Subject,
                    Body = templateBody.ToString(),
                    EmailAccountId = template.EmailAccountId,
                    From = template.Email,
                    FromName = template.EmailAccountName,
                    Bcc = CommonHelper.PpnAdminBcc(),
                    CC = "",
                    To = model.Email,
                    ToName = model.FullName
                };
                var bcc = WebConfigurationManager.AppSettings["PaymentEmailBCC"];
                if (!String.IsNullOrEmpty(bcc))
                {
                    emailToSend.Bcc = bcc;
                }
                _queuedEmailService.UpdateQueuedEmail(ref emailToSend);

            }
            const string code = "ORGLIC002";
            var customData = new JObject() { { "Module", "OrgLicense" }, { "Action", string.Empty } };
            var mobileTemplate = _notificationTemplateService.GetNotificationTemplateByCode(code);
            var fullName = model.FullName;
            var date = model.PaidDate;
            var amount = model.PaidAmount;
            var useridArray = new int[] { model.UserId };

            if (mobileTemplate != null)
            {
                if (model.Admin.Any())
                {
                    var sbMain = new StringBuilder();
                    sbMain.Append(mobileTemplate.Text);
                    sbMain.Replace("%USERNAME%", fullName);
                    sbMain.Replace("%ORGNAME%", model.OrganizationName);

                   // %OrgName%
                    sbMain.Replace("%DATE%", date);
                    sbMain.Replace("%PAIDAMOUNT%", amount);
                    _notificationViewService.PushNotification(model.UserId, null, model.Admin.Select(x => x.AdminUserId).ToArray(), mobileTemplate.Title, mobileTemplate.Title, sbMain.ToString(), DateTime.UtcNow, "C", "C", null);
                    var sbMobileText = new StringBuilder();
                    sbMobileText.Append(mobileTemplate.TextMobile);
                    sbMobileText.Replace("%USERNAME%", fullName);
                    sbMobileText.Replace("%ORGNAME%", model.OrganizationName);
                    sbMobileText.Replace("%PAIDAMOUNT%", amount);
                    sbMain.Replace("%DATE%", date);
                    _pushNotificationSender.SendNotificationToDevice(model.Admin.Select(x => x.AdminUserId).ToArray(), CommonHelper.RemoveTags(sbMain), customData);
                }
                if (!string.IsNullOrEmpty(mobileTemplate.SelfText) && model.UserId > 0)
                {
                    var sbSelfText = new StringBuilder();
                    sbSelfText.Append(mobileTemplate.SelfText);
                    sbSelfText.Replace("%DATE%", date);
                    sbSelfText.Replace("%ORGNAME%", model.OrganizationName);
                    sbSelfText.Replace("%PAIDAMOUNT%", amount);
                    _notificationViewService.PushNotification(model.UserId, null, new int[] { model.UserId }, mobileTemplate.Title, mobileTemplate.Title, sbSelfText.ToString(), DateTime.UtcNow, "O", "P", "");
                    _pushNotificationSender.SendNotificationToDevice(useridArray, CommonHelper.RemoveTags(sbSelfText), customData);
                }
            }
        }
        public void OrgLicenseToBeDowngradeNotify(OrgLicenseToBeDowngradeModel model)
        {
            //Email Notification 
            var template = _commonSystemAndJobService.GetMessageTemplateByName("OrgLicenseToBeDowngrade");
            if (template != null)
            {
                string templateBody = CommonHelper.RenderPartial("~/Views/EmailTemplates/OrgLicense/ToBeDowngrade.cshtml", model);
                var emailToSend = new QueuedEmail_UpdateInput()
                {
                    ActionType = "ADD",
                    Priority = 20,
                    OrganizationId = model.OrganizationId,
                    CreatedOnUtc = DateTime.UtcNow,
                    SentOnUtc = DateTime.UtcNow,
                    Subject = template.Subject,
                    Body = templateBody.ToString(),
                    EmailAccountId = template.EmailAccountId,
                    From = template.Email,
                    FromName = template.EmailAccountName,
                    Bcc = CommonHelper.PpnAdminBcc(),
                    CC = "",
                    To = model.OrganizationEmail,
                    ToName = model.OrganizationName
                };
                var bcc = WebConfigurationManager.AppSettings["PaymentEmailBCC"];
                if (!String.IsNullOrEmpty(bcc))
                {
                    emailToSend.Bcc = bcc;
                }
                _queuedEmailService.UpdateQueuedEmail(ref emailToSend);

            }
            const string code = "ORGLIC006";
            var customData = new JObject() { { "Module", "OrgLicense" }, { "Action", string.Empty } };
            var mobileTemplate = _notificationTemplateService.GetNotificationTemplateByCode(code);

            var useridArray = new int[] { model.OrgOwnerUserId };

            if (mobileTemplate != null)
            {
                string inActivatingDate = model.InActivatedDate.HasValue ? model.InActivatedDate.Value.ToShortDateString() : model.BillToDate.ToShortDateString();
                var sbMain = new StringBuilder();
                sbMain.Append(mobileTemplate.Text);
                sbMain.Replace("%ORGNAME%", model.OrganizationName);
                sbMain.Replace("%DATE%", inActivatingDate);
                sbMain.Replace("%AMOUNT%", CommonHelper.GetUsdAmount(model.TotalAmount));
                _notificationViewService.PushNotification(model.OrgOwnerUserId, null, useridArray, mobileTemplate.Title, mobileTemplate.Title, sbMain.ToString(), DateTime.UtcNow, "C", "C", null);
                var sbMobileText = new StringBuilder();
                sbMobileText.Append(mobileTemplate.TextMobile);
                sbMobileText.Replace("%ORGNAME%", model.OrganizationName);
                sbMobileText.Replace("%AMOUNT%", CommonHelper.GetUsdAmount(model.TotalAmount));
                sbMain.Replace("%DATE%", inActivatingDate);
                _pushNotificationSender.SendNotificationToDevice(useridArray, CommonHelper.RemoveTags(sbMain), customData);
            }
        }
    }
}