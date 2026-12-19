using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Web.Configuration;
using Newtonsoft.Json.Linq;
using PPN.API.Helper;
using PPN.Entities.StoredProcedures.Models;
using PPN.Entities.StoredProcedures.Models.EmailScheduler;
using PPN.Entities.StoredProcedures.Models.Org;
using PPN.Service.Common;
using PPN.Service.Notification;

namespace PPN.API.ViewModelService.Notification
{
    public interface IOrgMembershipNotificationViewModelService
    {
        void OrgMembershipBillReadyNotify(OrgMembershipBillDetailModel model);
        void OrgMembershipBillPaymentFailedNotify(OrgMembershipBillDetailModel model);
        void OrgMembershipBillDueNotify(OrgMembershipBillDetailModel model);
        void OrgMembershipAssignNotification(OrgMembershipAssignNotificationModel notification);
        void OrgMembershipPaymentSuccessNotification(PaymentCommonEmailAndPushNotificationModel model);
        void OrgMembershipCashCheckPaymentSuccessNotification(OrgMembershipBillDetailModel model);
        void OrgMemberShipCancel(OrgMembershipDetailModel model);
        void OrgMembershipCashCheckPaymentByCoachSuccessNotification(OrgMembershipBillDetailModel model);

        void OrgMembershipBillUpdateNotification(OrgMembershipBillDetailModel model,int requestingUserId);
        void OrgMembershipBillGeneratedNotification(OrgMembershipManualBillGeneratedNotificationModel notification);
    }
    public class OrgMembershipNotificationViewModelService : IOrgMembershipNotificationViewModelService
    {
        private readonly IQueuedEmailSpService _queuedEmailService;
        private readonly INotificationTemplateService _notificationTemplateService;
        private readonly IPushNotificationSender _pushNotificationSender;
        private readonly ICommonSystemAndJobService _commonSystemAndJobService;
        private readonly INotificationViewService _notificationViewService;
        public OrgMembershipNotificationViewModelService(IQueuedEmailSpService queuedEmailSpService, INotificationTemplateService notificationTemplateService,
            IPushNotificationSender pushNotificationSender, ICommonSystemAndJobService commonSystemAndJobService, INotificationViewService notificationViewService)
        {
            _queuedEmailService = queuedEmailSpService;
            _notificationTemplateService = notificationTemplateService;
            _pushNotificationSender = pushNotificationSender;
            _commonSystemAndJobService = commonSystemAndJobService;
            _notificationViewService = notificationViewService;
        }
        public void OrgMembershipBillReadyNotify(OrgMembershipBillDetailModel model)
        {

            var template = _commonSystemAndJobService.GetMessageTemplateByName("OrgMembershipBillReadyNotify", model.OrganizationId);
            if (template != null)
            {
                string templateBody = CommonHelper.RenderPartial("~/Views/EmailTemplates/OrgMembership/OrgMembershipBillReady.cshtml", model);
                template.Subject = template.Subject.Replace("%OrgName%", model.OrganizationName);
                var emailToSend = new QueuedEmail_UpdateInput()
                {
                    ActionType = "ADD",
                    Priority = 20,
                    OrganizationId = model.OrganizationId,
                    CreatedOnUtc = DateTime.UtcNow,
                    SentOnUtc = DateTime.UtcNow,
                    Subject = template.Subject,
                    Body = templateBody,
                    EmailAccountId = template.EmailAccountId,
                    From = template.Email,
                    FromName = template.EmailAccountName,
                    Bcc = "",
                    CC = "",
                    To = model.PlayerEmail,
                    ToName = model.PlayerName
                };
                _queuedEmailService.UpdateQueuedEmail(ref emailToSend);

            }
            const string code = "ORGMEM004";
            var customData = new JObject(){{"Module", "OrgMembershipBill"},
                        {"Action", string.Empty}};
            var notification = _notificationTemplateService.GetNotificationTemplateByCode(code);
            // convert list of admin user id to array.
            if (notification != null)
            {
                if (!string.IsNullOrEmpty(notification.Text))
                {
                    var sbSelfText = new StringBuilder();
                    sbSelfText.Append(notification.Text);
                    sbSelfText.Replace("%Amount%", CommonHelper.GetUsdAmount(model.BillTotalAmt));
                    sbSelfText.Replace("%OrgName%", model.OrganizationName);
                    notification.Title = notification.Title.Replace("%OrgName%", model.OrganizationName);
                    notification.TextMobile = notification.TextMobile.Replace("%OrgName%", model.OrganizationName);
                    notification.TextMobile = notification.TextMobile.Replace("%Amount%", CommonHelper.GetUsdAmount(model.BillTotalAmt));

                    _notificationViewService.PushNotification(model.UserId, null, new int[] { model.UserId }, notification.Title, notification.Title, sbSelfText.ToString(), DateTime.UtcNow, "O", "P", "");
                    _pushNotificationSender.SendNotificationToDevice(new int[] { model.UserId }, notification.TextMobile, customData);

                }
            }

        }

        public void OrgMembershipBillPaymentFailedNotify(OrgMembershipBillDetailModel model)
        {
            var template = _commonSystemAndJobService.GetMessageTemplateByName("OrgMembershipBillPaymentFailed", model.OrganizationId);
            if (template != null)
            {
                string templateBody = CommonHelper.RenderPartial("~/Views/EmailTemplates/OrgMembership/OrgMembershipPaymentFailure.cshtml", model);
                template.Subject = template.Subject.Replace("%OrgName%", model.OrganizationName);
                var emailToSend = new QueuedEmail_UpdateInput()
                {
                    ActionType = "ADD",
                    Priority = 20,
                    OrganizationId = model.OrganizationId,
                    CreatedOnUtc = DateTime.UtcNow,
                    SentOnUtc = DateTime.UtcNow,
                    Subject = template.Subject,
                    Body = templateBody,
                    EmailAccountId = template.EmailAccountId,
                    From = template.Email,
                    FromName = template.EmailAccountName,
                    Bcc = "",
                    CC = "",
                    To = model.PlayerEmail,
                    ToName = model.PlayerName
                };
                _queuedEmailService.UpdateQueuedEmail(ref emailToSend);

            }
            const string code = "ORGMEM006";
            var customData = new JObject(){{"Module", "OrgMembershipBill"},
                        {"Action", string.Empty}};
            var notification = _notificationTemplateService.GetNotificationTemplateByCode(code);
            // convert list of admin user id to array.
            if (notification != null)
            {
                if (!string.IsNullOrEmpty(notification.Text))
                {
                    var sbSelfText = new StringBuilder();
                    sbSelfText.Append(notification.Text);
                    sbSelfText.Replace("%Amount%", CommonHelper.GetUsdAmount(model.BillTotalAmt));
                    sbSelfText.Replace("%OrgName%", model.OrganizationName);
                    sbSelfText.Replace("%InvoiceNumber%", model.OrgMembershipBillId.ToString());
                    notification.Title = notification.Title.Replace("%OrgName%", model.OrganizationName);
                    notification.TextMobile = notification.TextMobile.Replace("%OrgName%", model.OrganizationName);
                    notification.TextMobile = notification.TextMobile.Replace("%Amount%", CommonHelper.GetUsdAmount(model.BillTotalAmt));
                    notification.TextMobile = notification.TextMobile.Replace("%InvoiceNumber%", model.OrgMembershipBillId.ToString());

                    _notificationViewService.PushNotification(model.UserId, null, new int[] { model.UserId }, notification.Title, notification.Title, sbSelfText.ToString(), DateTime.UtcNow, "O", "P", "");
                    _pushNotificationSender.SendNotificationToDevice(new int[] { model.UserId }, notification.TextMobile, customData);

                }
            }
        }

        public void OrgMembershipBillDueNotify(OrgMembershipBillDetailModel model)
        {
            var template = _commonSystemAndJobService.GetMessageTemplateByName("OrgMembershipBillDueNotify", model.OrganizationId);
            if (template != null)
            {
                string templateBody = CommonHelper.RenderPartial("~/Views/EmailTemplates/OrgMembership/OrgMembershipBillDueNotify.cshtml", model);
                template.Subject = template.Subject.Replace("%OrgName%", model.OrganizationName);
                var emailToSend = new QueuedEmail_UpdateInput()
                {
                    ActionType = "ADD",
                    Priority = 20,
                    OrganizationId = model.OrganizationId,
                    CreatedOnUtc = DateTime.UtcNow,
                    SentOnUtc = DateTime.UtcNow,
                    Subject = template.Subject,
                    Body = templateBody,
                    EmailAccountId = template.EmailAccountId,
                    From = template.Email,
                    FromName = template.EmailAccountName,
                    Bcc = "",
                    CC = "",
                    To = model.PlayerEmail,
                    ToName = model.PlayerName
                };
                _queuedEmailService.UpdateQueuedEmail(ref emailToSend);

            }
            const string code = "ORGMEM005";
            var customData = new JObject(){{"Module", "OrgMembershipBill"},
                        {"Action", string.Empty}};
            var notification = _notificationTemplateService.GetNotificationTemplateByCode(code);
            // convert list of admin user id to array.
            if (notification != null)
            {
                if (!string.IsNullOrEmpty(notification.Text))
                {
                    var sbSelfText = new StringBuilder();
                    sbSelfText.Append(notification.Text);
                    sbSelfText.Replace("%Amount%", CommonHelper.GetUsdAmount(model.BillTotalAmt));
                    sbSelfText.Replace("%OrgName%", model.OrganizationName);
                    sbSelfText.Replace("%InvoiceNumber%", model.OrgMembershipBillId.ToString());
                    notification.Title = notification.Title.Replace("%OrgName%", model.OrganizationName);
                    notification.TextMobile = notification.TextMobile.Replace("%OrgName%", model.OrganizationName);
                    notification.TextMobile = notification.TextMobile.Replace("%Amount%", CommonHelper.GetUsdAmount(model.BillTotalAmt));
                    notification.TextMobile = notification.TextMobile.Replace("%InvoiceNumber%", model.OrgMembershipBillId.ToString());

                    _notificationViewService.PushNotification(model.UserId, null, new int[] { model.UserId }, notification.Title, notification.Title, sbSelfText.ToString(), DateTime.UtcNow, "O", "P", "");
                    _pushNotificationSender.SendNotificationToDevice(new int[] { model.UserId }, notification.TextMobile, customData);

                }
            }
        }

        public void OrgMembershipAssignNotification(OrgMembershipAssignNotificationModel notification)
        {
            const string code = "ORGMEM001";
            var reservationNotification = _notificationTemplateService.GetNotificationTemplateByCode(code);
            if (reservationNotification != null)
            {
                var sbTitle = new StringBuilder();
                sbTitle.Append(reservationNotification.Title);
                sbTitle.Replace("%OrgName%", notification.OrgName);
                sbTitle.Replace("%OrgMemberShipName%", notification.OrgMemberShipName);

                var sbMain = new StringBuilder();
                sbMain.Append(reservationNotification.Text);
                sbMain.Replace("%OrgName%", notification.OrgName);
                sbMain.Replace("%OrgMemberShipName%", notification.OrgMemberShipName);
                _notificationViewService.PushNotification(notification.UserId ?? 0, null, notification.Receivers.ToArray(), sbTitle.ToString(), sbTitle.ToString(), sbMain.ToString(), DateTime.UtcNow, "O", "P", "");
                var sbMobileText = new StringBuilder();
                sbMobileText.Append(reservationNotification.TextMobile);
                sbMobileText.Replace("%OrgName%", notification.OrgName);
                sbMobileText.Replace("%OrgMemberShipName%", notification.OrgMemberShipName);
                var customData = new JObject(){
                        {"Module", "OrgMembership"},
                        {"Action", string.Empty}
                    };
                _pushNotificationSender.SendNotificationToDevice(notification.Receivers.ToArray(), sbMobileText.ToString(), customData);
            }
        }

        public void OrgMembershipBillGeneratedNotification(OrgMembershipManualBillGeneratedNotificationModel notification)
        {
            const string code = "ORGMEM008";
            var reservationNotification = _notificationTemplateService.GetNotificationTemplateByCode(code);
            if (reservationNotification != null)
            {
                var sbTitle = new StringBuilder();
               sbTitle.Append(reservationNotification.Title);
               // sbTitle.Replace("%OrgName%", notification.OrgName);
              // sbTitle.Replace("%OrgMemberShipName%", notification.OrgMemberShipName);

                var sbMain = new StringBuilder();
                sbMain.Append(reservationNotification.Text);
               // sbMain.Replace("%OrgName%", notification.OrgName);
                sbMain.Replace("%ORGMEMBERSHIPNAME%", notification.OrgMemberShipName);
                sbMain.Replace("%BILLFROMDATE%", notification.BillFromDate.ToShortDateString());
                sbMain.Replace("%BILLTODATE%", notification.BillToDate.ToShortDateString());
                _notificationViewService.PushNotification(notification.UserId ?? 0, null, notification.Receivers.ToArray(), sbTitle.ToString(), sbTitle.ToString(), sbMain.ToString(), DateTime.UtcNow, "O", "P", "");
                var sbMobileText = new StringBuilder();
                sbMobileText.Append(reservationNotification.TextMobile);
                //sbMobileText.Replace("%OrgName%", notification.OrgName);
                sbMobileText.Replace("%ORGMEMBERSHIPNAME%", notification.OrgMemberShipName);
                sbMobileText.Replace("%BILLFROMDATE%", notification.BillFromDate.ToShortDateString());
                sbMobileText.Replace("%BILLTODATE%", notification.BillFromDate.ToShortDateString());
                var customData = new JObject(){
                        {"Module", "OrgMembership"},
                        {"Action", string.Empty}
                    };
                _pushNotificationSender.SendNotificationToDevice(notification.Receivers.ToArray(), sbMobileText.ToString(), customData);
            }
        }

        public void OrgMembershipPaymentSuccessNotification(PaymentCommonEmailAndPushNotificationModel model)
        {
            if (model.AdminNotification == true && model.OrgId.HasValue)
            {
                model.Admin = _commonSystemAndJobService.GetOrgAdmins(model.OrgId.Value);
            }
            var parms = ((IDictionary<string, object>)model.Parms);
            var orgMembershipName = CommonHelper.GetDictionaryValue(parms, "OrgMembershipName").ToString();
            //Email Notification 
            var template = _commonSystemAndJobService.GetMessageTemplateByName("OrgMembershipPaymentSuccess");
            if (template != null)
            {
                // replace placeholders in email template
                var emailSubject = template.Subject;
                var sbMessage = new StringBuilder();
                sbMessage.Append(template.Body);
                sbMessage.Replace("%FULLNAME%", model.FullName);
                sbMessage.Replace("%MASKEDCREDITCARDNUMBER%", model.MaskedCreditCardNumber);
                sbMessage.Replace("%CARDTYPE%", model.CardType);
                sbMessage.Replace("%PAIDAMOUNT%", model.PaidAmount);
                sbMessage.Replace("%PAIDDATE%", model.PaidDate.ToString());
                sbMessage.Replace("%CONFIRMATIONNUMBER%", Convert.ToString(model.ConfirmationCode));
                sbMessage.Replace("%TOTALAMOUNT%", string.Format("$ {0}", model.TotalAmount));
                sbMessage.Replace("%TITLE%", model.Title);
                sbMessage.Replace("%OrgMembershipDetail%", orgMembershipName);

                var orgAddress = "";
                if (model.OrgId != null && model.OrgId > 0)
                {
                    orgAddress = _commonSystemAndJobService.GetOrganizationAddressTemplate(model.OrgId);
                }
                sbMessage.Replace("%ORGADDRESSTEMPLATE%", orgAddress);
                var pPnAddressTemplate = _commonSystemAndJobService.GetMessageTemplateByName("PPNAddressTemplate");
                if (pPnAddressTemplate != null)
                {
                    sbMessage.Replace("%PPNAddressTemplate%", pPnAddressTemplate.Body);
                }
                var emailToSend = new QueuedEmail_UpdateInput()
                {
                    ActionType = "ADD",
                    Priority = 20,
                    OrganizationId = model.OrgId,
                    CreatedOnUtc = DateTime.UtcNow,
                    SentOnUtc = DateTime.UtcNow,
                    Subject = emailSubject,
                    Body = sbMessage.ToString(),
                    EmailAccountId = template.EmailAccountId,
                    From = template.Email,
                    FromName = template.EmailAccountName,
                    Bcc = "",
                    CC = "",
                    To = model.Email,
                    ToName = model.FullName
                };

                if (!string.IsNullOrEmpty(model.OrganizationName))
                {
                    emailToSend.FromName = model.OrganizationName;
                }
                var bcc = WebConfigurationManager.AppSettings["PaymentEmailBCC"];
                if (!String.IsNullOrEmpty(bcc))
                {
                    emailToSend.Bcc = bcc;
                }
                _queuedEmailService.UpdateQueuedEmail(ref emailToSend);

            }
            const string code = "ORGMEM002";
            var customData = new JObject() { { "Module", "OrgMembership" }, { "Action", string.Empty } };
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
                    sbMain.Replace("%MEMBERSHIPNAME%", orgMembershipName);
                    sbMain.Replace("%DATE%", date);
                    sbMain.Replace("%AMOUNT%", amount);
                    _notificationViewService.PushNotification(model.UserId, null, model.Admin.Select(x => x.AdminUserId).ToArray(), mobileTemplate.Title, mobileTemplate.Title, sbMain.ToString(), DateTime.UtcNow, "C", "C", null);
                    var sbMobileText = new StringBuilder();
                    sbMobileText.Append(mobileTemplate.TextMobile);
                    sbMobileText.Replace("%USERNAME%", fullName);
                    sbMobileText.Replace("%AMOUNT%", amount);
                    sbMobileText.Replace("%MEMBERSHIPNAME%", orgMembershipName);
                    sbMain.Replace("%DATE%", date);
                    _pushNotificationSender.SendNotificationToDevice(model.Admin.Select(x => x.AdminUserId).ToArray(), CommonHelper.RemoveTags(sbMain), customData);
                }
                if (!string.IsNullOrEmpty(mobileTemplate.SelfText) && model.UserId > 0)
                {
                    var sbSelfText = new StringBuilder();
                    sbSelfText.Append(mobileTemplate.SelfText);
                    sbSelfText.Replace("%MEMBERSHIPNAME%", orgMembershipName);
                    sbSelfText.Replace("%DATE%", date);
                    sbSelfText.Replace("%AMOUNT%", amount);
                    _notificationViewService.PushNotification(model.UserId, null, new int[] { model.UserId }, mobileTemplate.Title, mobileTemplate.Title, sbSelfText.ToString(), DateTime.UtcNow, "O", "P", "");
                    _pushNotificationSender.SendNotificationToDevice(useridArray, CommonHelper.RemoveTags(sbSelfText), customData);
                }
            }
        }

      

        public void OrgMembershipCashCheckPaymentSuccessNotification(OrgMembershipBillDetailModel model)
        {
            var orgAdmins = _commonSystemAndJobService.GetOrgAdmins(model.OrganizationId);
            //Email Notification 
            var template = _commonSystemAndJobService.GetMessageTemplateByName("OrgMembershipPaymentSuccess");  //OrgMembershipCashChequePaymentSuccess
            if (template != null)
            {
                string templateBody = CommonHelper.RenderPartial("~/Views/EmailTemplates/OrgMembership/OrgMembershipCashCheckPayment.cshtml", model);
                template.Subject = template.Subject.Replace("%OrgName%", model.OrganizationName);
                var emailToSend = new QueuedEmail_UpdateInput()
                {
                    ActionType = "ADD",
                    Priority = 20,
                    OrganizationId = model.OrganizationId,
                    CreatedOnUtc = DateTime.UtcNow,
                    SentOnUtc = DateTime.UtcNow,
                    Subject = template.Subject,
                    Body = templateBody,
                    EmailAccountId = template.EmailAccountId,
                    From = template.Email,
                    FromName = template.EmailAccountName,
                    Bcc = "",
                    CC = "",
                    To = model.PlayerEmail,
                    ToName = model.PlayerName
                };

                if (!string.IsNullOrEmpty(model.OrganizationName))
                {
                    emailToSend.FromName = model.OrganizationName;
                }
                var bcc = WebConfigurationManager.AppSettings["PaymentEmailBCC"];
                if (!String.IsNullOrEmpty(bcc))
                {
                    emailToSend.Bcc = bcc;
                }
                _queuedEmailService.UpdateQueuedEmail(ref emailToSend);
            }
            const string code = "ORGMEM002";
            var customData = new JObject() { { "Module", "OrgMembership" }, { "Action", string.Empty } };
            var mobileTemplate = _notificationTemplateService.GetNotificationTemplateByCode(code);
            var fullName = model.PlayerName;
            string date = model.PaidDate.HasValue ? Convert.ToDateTime(model.PaidDate).ToShortDateString() : "";
            var amount = model.PaidAmount.ToString();
            var useridArray = new int[] { model.UserId };

            var orgMembershipName = model.MembershipFeeCategory;

            if (mobileTemplate != null)
            {
                if (orgAdmins.Any())
                {
                    var sbMain = new StringBuilder();
                    sbMain.Append(mobileTemplate.Text);
                    sbMain.Replace("%USERNAME%", fullName);
                    sbMain.Replace("%MEMBERSHIPNAME%", model.MembershipFeeCategory);
                    sbMain.Replace("%DATE%", DateTime.Now.ToShortDateString());
                    sbMain.Replace("%AMOUNT%", amount);
                    _notificationViewService.PushNotification(model.UserId, null, orgAdmins.Select(x => x.AdminUserId).ToArray(), mobileTemplate.Title, mobileTemplate.Title, sbMain.ToString(), DateTime.UtcNow, "C", "C", null);
                    var sbMobileText = new StringBuilder();
                    sbMobileText.Append(mobileTemplate.TextMobile);
                    sbMobileText.Replace("%USERNAME%", fullName);
                    sbMobileText.Replace("%AMOUNT%", amount);
                    sbMobileText.Replace("%MEMBERSHIPNAME%", orgMembershipName);
                    sbMain.Replace("%DATE%", date);
                    _pushNotificationSender.SendNotificationToDevice(orgAdmins.Select(x => x.AdminUserId).ToArray(), CommonHelper.RemoveTags(sbMain), customData);
                }
                if (!string.IsNullOrEmpty(mobileTemplate.SelfText) && model.UserId > 0)
                {
                    var sbSelfText = new StringBuilder();
                    sbSelfText.Append(mobileTemplate.SelfText);
                    sbSelfText.Replace("%MEMBERSHIPNAME%", orgMembershipName);
                    sbSelfText.Replace("%DATE%", date);
                    sbSelfText.Replace("%AMOUNT%", amount);
                    _notificationViewService.PushNotification(model.UserId, null, new int[] { model.UserId }, mobileTemplate.Title, mobileTemplate.Title, sbSelfText.ToString(), DateTime.UtcNow, "O", "P", "");
                    _pushNotificationSender.SendNotificationToDevice(useridArray, CommonHelper.RemoveTags(sbSelfText), customData);
                }
            }
        }

        public void OrgMembershipCashCheckPaymentByCoachSuccessNotification(OrgMembershipBillDetailModel model)
        {
            var orgAdmins = _commonSystemAndJobService.GetOrgAdmins(model.OrganizationId);
            //Email Notification 
            var template = _commonSystemAndJobService.GetMessageTemplateByName("OrgMembershipPaymentByCoachSuccess");  //OrgMembershipCashChequePaymentSuccess
            if (template != null)
            {
                string templateBody = CommonHelper.RenderPartial("~/Views/EmailTemplates/OrgMembership/OrgMembershipCashCheckPaymentByCoach.cshtml", model);
                template.Subject = template.Subject.Replace("%OrgName%", model.OrganizationName);
                var emailToSend = new QueuedEmail_UpdateInput()
                {
                    ActionType = "ADD",
                    Priority = 20,
                    OrganizationId = model.OrganizationId,
                    CreatedOnUtc = DateTime.UtcNow,
                    SentOnUtc = DateTime.UtcNow,
                    Subject = template.Subject,
                    Body = templateBody,
                    EmailAccountId = template.EmailAccountId,
                    From = template.Email,
                    FromName = template.EmailAccountName,
                    Bcc = "",
                    CC = "",
                    To = model.PlayerEmail,
                    ToName = model.PlayerName
                };

                if (!string.IsNullOrEmpty(model.OrganizationName))
                {
                    emailToSend.FromName = model.OrganizationName;
                }
                var bcc = WebConfigurationManager.AppSettings["PaymentEmailBCC"];
                if (!String.IsNullOrEmpty(bcc))
                {
                    emailToSend.Bcc = bcc;
                }
                _queuedEmailService.UpdateQueuedEmail(ref emailToSend);
            }
            const string code = "ORGMEM002";
            var customData = new JObject() { { "Module", "OrgMembership" }, { "Action", string.Empty } };
            var mobileTemplate = _notificationTemplateService.GetNotificationTemplateByCode(code);
            var fullName = model.PlayerName;
            string date = model.PaidDate.HasValue ? Convert.ToDateTime(model.PaidDate).ToShortDateString() : "";
            var amount = model.PaidAmount.ToString();
            var useridArray = new int[] { model.UserId };

            var orgMembershipName = model.MembershipFeeCategory;

            if (mobileTemplate != null)
            {
                if (orgAdmins.Any())
                {
                    var sbMain = new StringBuilder();
                    sbMain.Append(mobileTemplate.Text);
                    sbMain.Replace("%USERNAME%", fullName);
                    sbMain.Replace("%MEMBERSHIPNAME%", model.MembershipFeeCategory);
                    sbMain.Replace("%DATE%", DateTime.Now.ToShortDateString());
                    sbMain.Replace("%AMOUNT%", amount);
                    _notificationViewService.PushNotification(model.UserId, null, orgAdmins.Select(x => x.AdminUserId).ToArray(), mobileTemplate.Title, mobileTemplate.Title, sbMain.ToString(), DateTime.UtcNow, "C", "C", null);
                    var sbMobileText = new StringBuilder();
                    sbMobileText.Append(mobileTemplate.TextMobile);
                    sbMobileText.Replace("%USERNAME%", fullName);
                    sbMobileText.Replace("%AMOUNT%", amount);
                    sbMobileText.Replace("%MEMBERSHIPNAME%", orgMembershipName);
                    sbMain.Replace("%DATE%", date);
                    _pushNotificationSender.SendNotificationToDevice(orgAdmins.Select(x => x.AdminUserId).ToArray(), CommonHelper.RemoveTags(sbMain), customData);
                }
                if (!string.IsNullOrEmpty(mobileTemplate.SelfText) && model.UserId > 0)
                {
                    var sbSelfText = new StringBuilder();
                    sbSelfText.Append(mobileTemplate.SelfText);
                    sbSelfText.Replace("%MEMBERSHIPNAME%", orgMembershipName);
                    sbSelfText.Replace("%DATE%", date);
                    sbSelfText.Replace("%AMOUNT%", amount);
                    _notificationViewService.PushNotification(model.UserId, null, new int[] { model.UserId }, mobileTemplate.Title, mobileTemplate.Title, sbSelfText.ToString(), DateTime.UtcNow, "O", "P", "");
                    _pushNotificationSender.SendNotificationToDevice(useridArray, CommonHelper.RemoveTags(sbSelfText), customData);
                }
            }
        }

        public void OrgMembershipBillUpdateNotification(OrgMembershipBillDetailModel model,int requestingUserId)
        {
            var orgAdmins = _commonSystemAndJobService.GetOrgAdmins(model.OrganizationId);
            //Email Notification 
            var template = _commonSystemAndJobService.GetMessageTemplateByName("MembershipBillUpdate");  
            if (template != null)
            {
                string templateBody = CommonHelper.RenderPartial("~/Views/EmailTemplates/OrgMembership/OrgMembershipBillUpdateByCoach.cshtml", model);
                template.Subject = template.Subject.Replace("%OrgName%", model.OrganizationName);
                var emailToSend = new QueuedEmail_UpdateInput()
                {
                    ActionType = "ADD",
                    Priority = 20,
                    OrganizationId = model.OrganizationId,
                    CreatedOnUtc = DateTime.UtcNow,
                    SentOnUtc = DateTime.UtcNow,
                    Subject = template.Subject,
                    Body = templateBody,
                    EmailAccountId = template.EmailAccountId,
                    From = template.Email,
                    FromName = template.EmailAccountName,
                    Bcc = "",
                    CC = "",
                    To = model.PlayerEmail,
                    ToName = model.PlayerName
                };

                if (!string.IsNullOrEmpty(model.OrganizationName))
                {
                    emailToSend.FromName = model.OrganizationName;
                }
                _queuedEmailService.UpdateQueuedEmail(ref emailToSend);
            }
            //
            const string code = "ORGMEM007";
            var customData = new JObject() { { "Module", "OrgMembership" }, { "Action", string.Empty } };
            var mobileTemplate = _notificationTemplateService.GetNotificationTemplateByCode(code);
            var fullName = model.PlayerName;
            string date = model.PaidDate.HasValue ? Convert.ToDateTime(model.PaidDate).ToShortDateString() : "";
            var useridArray = new int[] { model.UserId };
            var orgMembershipName = model.MembershipFeeCategory;
            if (mobileTemplate != null)
            {
                //if (orgAdmins.Any())
                //{
                //    var sbMain = new StringBuilder();
                //    sbMain.Append(mobileTemplate.Text);
                //    sbMain.Replace("%MEMBERSHIPNAME%", model.MembershipFeeCategory);
                //    sbMain.Replace("%AMOUNT%", model.BillTotalAmt.ToString());
                //    _notificationViewService.PushNotification(model.UserId, null, orgAdmins.Select(x => x.AdminUserId).ToArray(), mobileTemplate.Title, mobileTemplate.Title, sbMain.ToString(), DateTime.UtcNow, "C", "C", null);
                //    var sbMobileText = new StringBuilder();
                //    sbMobileText.Append(mobileTemplate.TextMobile);
                //    sbMobileText.Replace("%USERNAME%", fullName);
                //    sbMobileText.Replace("%AMOUNT%", amount);
                //    sbMobileText.Replace("%MEMBERSHIPNAME%", orgMembershipName);
                //    sbMain.Replace("%DATE%", date);
                //    _pushNotificationSender.SendNotificationToDevice(orgAdmins.Select(x => x.AdminUserId).ToArray(), CommonHelper.RemoveTags(sbMain), customData);
                //}
                if (model.UserId > 0)
                {
                    var sbText = new StringBuilder();
                    sbText.Append(mobileTemplate.Text);
                    sbText.Replace("%MEMBERSHIPNAME%", orgMembershipName);
                    sbText.Replace("%AMOUNT%", model.BillTotalAmt.ToString());
                    sbText.Replace("%BILLFROMDATE%", Convert.ToDateTime(model.BillFromDate).ToShortDateString());
                    sbText.Replace("%BILLTODATE%", Convert.ToDateTime(model.BillToDate).ToShortDateString());
                    if (requestingUserId <= 0)
                    {
                        requestingUserId = model.UserId;
                    }
                    _notificationViewService.PushNotification(requestingUserId, null, new int[] { model.UserId }, mobileTemplate.Title, mobileTemplate.Title, sbText.ToString(), DateTime.UtcNow, "O", "P", "");
                    _pushNotificationSender.SendNotificationToDevice(useridArray, CommonHelper.RemoveTags(sbText), customData);
                }
            }
        }

        public void OrgMemberShipCancel(OrgMembershipDetailModel model)
        {

            var admin = _commonSystemAndJobService.GetOrgAdmins(model.OrganizationId);
            //if (model.AdminNotification == true && model.OrgId.HasValue)
            //{
            //    model.Admin = _commonSystemAndJobService.GetOrgAdmins(model.OrgId.Value);
            //}
            var template = _commonSystemAndJobService.GetMessageTemplateByName("OrgMemberShipCancelAdmin", model.OrganizationId);
            if (template != null && admin.Any())
            {
                string templateBody = CommonHelper.RenderPartial("~/Views/EmailTemplates/OrgMembership/OrgMemberShipCancelAdmin.cshtml", model);
                template.Subject = template.Subject.Replace("%OrgName%", model.OrganizationName);
                var toemail = "";
                if (admin.Any(x => x.IsOwner == true))
                {
                    toemail = admin.FirstOrDefault(x => x.IsOwner == true).Email;
                }
                var emailToSend = new QueuedEmail_UpdateInput()
                {
                    ActionType = "ADD",
                    Priority = 20,
                    OrganizationId = model.OrganizationId,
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
                    ToName = model.UserFullName
                };
                _queuedEmailService.UpdateQueuedEmail(ref emailToSend);

            }
            const string code = "ORGMEM003";
            var customData = new JObject(){
                        {"Module", "OrgMembership"},
                        {"Action", string.Empty}
                    };
            var mobileTemplate = _notificationTemplateService.GetNotificationTemplateByCode(code);
            //var parms = ((IDictionary<string, object>)model.Parms);
            //var orgMembershipName = CommonHelper.GetDictionaryValue(parms, "OrgMembershipName").ToString();
            //var fullName = CommonHelper.GetDictionaryValue(parms, "FullName").ToString();
            //var date = CommonHelper.GetDictionaryValue(parms, "Date").ToString();
            //var orgName = CommonHelper.GetDictionaryValue(parms, "OrgName").ToString();
            var orgMembershipName = model.MembershipTypeName;
            var fullName = model.UserFullName;
            var date = "";
            if (model.CancelFrom.HasValue)
                date = Convert.ToDateTime(model.CancelFrom).ToShortDateString();

            var orgName = model.OrganizationName;

            if (mobileTemplate != null)
            {
                if (admin.Any())
                {
                    var sbMain = new StringBuilder();
                    sbMain.Append(mobileTemplate.Text);
                    sbMain.Replace("%USERNAME%", fullName);
                    sbMain.Replace("%MEMBERSHIPTYPENAME%", orgMembershipName);
                    sbMain.Replace("%DATE%", date);
                    sbMain.Replace("%OrgName%", orgName);

                    _notificationViewService.PushNotification(model.UserId, null, admin.Select(x => x.AdminUserId).ToArray(), mobileTemplate.Title, mobileTemplate.Title, sbMain.ToString(), DateTime.UtcNow, "C", "C", null);
                    var sbMobileText = new StringBuilder();
                    sbMobileText.Append(mobileTemplate.TextMobile);
                    sbMobileText.Replace("%USERNAME%", fullName);
                    sbMobileText.Replace("%MEMBERSHIPTYPENAME%", orgMembershipName);
                    sbMobileText.Replace("%DATE%", date);
                    sbMobileText.Replace("%OrgName%", orgName);
                    _pushNotificationSender.SendNotificationToDevice(admin.Select(x => x.AdminUserId).ToArray(), CommonHelper.RemoveTags(sbMain), customData);
                }
                if (!string.IsNullOrEmpty(mobileTemplate.SelfText))
                {
                    var sbSelfText = new StringBuilder();
                    sbSelfText.Append(mobileTemplate.SelfText);
                    sbSelfText.Replace("%MEMBERSHIPTYPENAME%", orgMembershipName);
                    sbSelfText.Replace("%DATE%", date);
                    sbSelfText.Replace("%OrgName%", orgName);
                    _notificationViewService.PushNotification(model.UserId, null, new[] { model.UserId }, mobileTemplate.Title, mobileTemplate.Title, sbSelfText.ToString(), DateTime.UtcNow, "O", "P", "");
                    _pushNotificationSender.SendNotificationToDevice(new[] { model.UserId }, CommonHelper.RemoveTags(sbSelfText), customData);
                }
            }
        }

    }

}