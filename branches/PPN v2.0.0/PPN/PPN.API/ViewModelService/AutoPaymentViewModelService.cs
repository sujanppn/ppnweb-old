using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using PPN.API.Helper;
using PPN.API.Plugins.Payments.AuthorizeNet;
using PPN.Entities.StoredProcedures.Models;
using PPN.Entities.StoredProcedures.Models.EmailScheduler;
using PPN.Entities.StoredProcedures.Models.License;
using PPN.Entities.StoredProcedures.Models.Reservation;
using PPN.Service.Common;
using PPN.Service.Notification;
using PPN.Service.Payment;
using PPN.Service.Reservation;

namespace PPN.API.ViewModelService
{
    public interface IAutoPaymentViewModelService
    {
        void ReservationAutoPay(ReservationAutoPaymentGet model);
        void OrgLicenseRenewBillNotify(OrgLicenseRenewBillSaveOutputModel model);
        void ReservationConfirmation26Hr(ReservationConfirmation26HrGetModel model);
        void OrgLicenseBillAutoPay(int id, ref string msgType, ref string msgText);
        void OrgLicenseBillPendingNotify(int id, ref string msgType, ref string msgText);
    }
    public class AutoPaymentViewModelService : IAutoPaymentViewModelService
    {
        private readonly IReservationService _reservationService;
        private readonly AuthorizeNetPaymentProcessorV2 _authorizeNetPaymentProcessor;
        private readonly INotificationViewModelService _notificationViewModelService;
        private readonly IQueuedEmailSpService _queuedEmailService;
        private readonly ICommonSystemAndJobService _commonSystemAndJobService;

        public AutoPaymentViewModelService(IReservationService reservationService,
            INotificationViewModelService notificationViewModelService,
            IQueuedEmailSpService queuedEmailService,
            ICommonSystemAndJobService commonSystemAndJobService)
        {
            _reservationService = reservationService;
            _notificationViewModelService = notificationViewModelService;
            _queuedEmailService = queuedEmailService;
            _commonSystemAndJobService = commonSystemAndJobService;
            _authorizeNetPaymentProcessor = new AuthorizeNetPaymentProcessorV2();
        }

        #region Reservation
        public void ReservationAutoPay(ReservationAutoPaymentGet input)
        {
            var adminUserIds = _commonSystemAndJobService.GetOrgAdmins(input.OrganizationId);
            ReservationEmailResponseModel emailResponseModel = new ReservationEmailResponseModel();
            string templateBody = string.Empty;
            // Verify for Card details
            if (!CaptureLogFailure(input.CardNumber, input.CardType, input.UserId, input.ReservationId, adminUserIds))
            {
                return;
            }
            try
            {
                var model = new ReservationPayOnlyModel();
                model.ActionType = model.ReservationPaymentId > 0 ? "Update" : "Create";
                model.ReservationId = input.ReservationId;
                model.BillingAddressId = input.BillingAddressId;
                model.DiscountAmount = input.DiscountAmount;
                model.CheckoutPrice = input.TotalAmount;
                model.CardNumber = input.CardNumber;
                model.CardCvv2 = input.CardCvv2;
                model.CardType = input.CardType;
                model.MaskedCreditCardNumber = input.MaskedCreditCardNumber;
                model.CardExpirationMonth = input.CardExpirationMonth;
                model.CardExpirationYear = input.CardExpirationYear;
                model.CardHolderName = input.CardHolderName;
                model.IsAutoPay = true;

                var creditCardDetails = new BillPaymentCardDetailModel
                {
                    CreditCardExpireMonth = input.CardExpirationMonth,
                    CreditCardExpireYear = input.CardExpirationYear,
                    CreditCardCvv2 = input.CardCvv2,
                    TotalAmount = model.CheckoutPrice,
                    CreditCardNumber = input.CardNumber,
                    OrderGuid = Convert.ToString(Guid.NewGuid())
                };
                // If discount is 100% then total amount becomes zero
                // since authorizeNetPaymentProcessor throws an exception 
                // for valid input value.
                // need to skip this step and simply insert record to db.
                if (input.TotalAmount > 0)
                {
                    var payment = _authorizeNetPaymentProcessor.ProcessPayment(creditCardDetails);
                    if (!payment.Success)
                    {
                        string reason = string.Empty;
                        if (payment.Errors.Any())
                        {
                            reason = payment.Errors.Aggregate(reason, (current, item) => current + item.Split(':')[1]);
                        }
                        else
                        {
                            reason = string.Format("Reservation autopay failed due to anonymous reason.");
                            LogWriter.WriteLogToFile("payment.txt", string.Format("Module: ReservationPayOnly \t Payment processing done on {0}", DateTime.UtcNow));
                        }

                        CaptureLogFailure(input.CardNumber, input.CardType, input.UserId, input.ReservationId, adminUserIds, reason);

                        emailResponseModel = _reservationService.GetReservationEmailResponse(input.ReservationId);
                        emailResponseModel.ReservationEmailModel.Reason = reason;
                        emailResponseModel.ReservationEmailModel.AdminNotification = false;
                        emailResponseModel.ReservationEmailModel.UserNotification = true;
                        templateBody = CommonHelper.RenderPartial("~/Views/EmailTemplates/Reservation/ReservationPaymentFailed.cshtml", emailResponseModel);
                        _queuedEmailService.SendEmailForReservation(emailResponseModel, "ReservationPaymentFailed", templateBody, CommonHelper.PpnAdminBcc());
                        return;
                    }
                    if (payment.Success)
                    {
                        model.AuthorizationTransactionId = payment.AuthorizationTransactionId;
                        model.AuthorizationTransactionResult = payment.AuthorizationTransactionResult;
                        model.AuthorizationTransactionCode = payment.AuthorizationTransactionCode;
                        model.CaptureTransactionId = payment.CaptureTransactionId;
                        model.CaptureTransactionResult = payment.CaptureTransactionResult;
                        model.PaymentGuid = creditCardDetails.OrderGuid;
                        model.PaymentStatusId = (int)PaymentStatus.Paid;
                        model.PaymentMethodSystemName = "CreditCard";
                        model.PaidBy = input.UserId;
                        _reservationService.ReservationPayOnlyUpdate(ref model);
                        if (model.MsgType == "OK")
                        {
                            adminUserIds = _reservationService.GetOrgAdminUserIds(input.OrganizationId);
                            _reservationService.ReservationPaymentDateUpdate(input.ReservationId);


                            ReservationNotificationResponseModel notificationResponseModel = new ReservationNotificationResponseModel();
                            notificationResponseModel = _reservationService.GetNotificationResponse(input.ReservationId);
                            notificationResponseModel.NotificationUserDetailModel.AdminUserIds = adminUserIds;
                            _notificationViewModelService.SendReservationAutoPayNotification(notificationResponseModel);
                        }
                    }
                }
                else
                {
                    _reservationService.ReservationPayOnlyUpdate(ref model);
                    if (model.MsgType == "OK")
                    {
                        adminUserIds = _reservationService.GetOrgAdminUserIds(input.OrganizationId);
                        _reservationService.ReservationPaymentDateUpdate(input.ReservationId);

                        ReservationNotificationResponseModel notificationResponseModel = new ReservationNotificationResponseModel();
                        notificationResponseModel = _reservationService.GetNotificationResponse(input.ReservationId);
                        notificationResponseModel.NotificationUserDetailModel.AdminUserIds = adminUserIds;
                        _notificationViewModelService.SendReservationAutoPayNotification(notificationResponseModel);
                    }
                }

                emailResponseModel = _reservationService.GetReservationEmailResponse(input.ReservationId);
                emailResponseModel.ReservationEmailModel.AdminUserIds = adminUserIds;
                emailResponseModel.ReservationEmailModel.AdminNotification = true;
                emailResponseModel.ReservationEmailModel.UserNotification = true;
                templateBody = CommonHelper.RenderPartial("~/Views/EmailTemplates/Reservation/ReservationPaymentSuccess.cshtml", emailResponseModel);
                _queuedEmailService.SendEmailForReservation(emailResponseModel, "ReservationPaymentSuccess", templateBody, CommonHelper.PpnAdminBcc());
            }
            catch (Exception ex)
            {
                CaptureLogFailure(input.CardNumber, input.CardType, input.UserId, input.ReservationId, adminUserIds, ex.StackTrace, true);
            }
        }

        public void ReservationConfirmation26Hr(ReservationConfirmation26HrGetModel model)
        {
            var adminUserIds = _commonSystemAndJobService.GetOrgAdmins(model.OrganizationId);
            var messageTemplate = _commonSystemAndJobService.GetMessageTemplateByName("ReservationConfirmation26Hr", model.OrganizationId);

            ReservationNotificationResponseModel notificationModel = new ReservationNotificationResponseModel();
            notificationModel = _reservationService.GetReservationNotificationDetail(model);
            _notificationViewModelService.SendReservationConfirmationNotification(notificationModel);
            _reservationService.UpdateReservationNotification(model.ReservationId);

            ReservationEmailResponseModel emailResponseModel = _reservationService.GetReservationEmailResponse(model.ReservationId);
            emailResponseModel.ReservationEmailModel.AdminUserIds = adminUserIds;
            emailResponseModel.ReservationEmailModel.AdminNotification = true;
            emailResponseModel.ReservationEmailModel.UserNotification = true;
            string templateBody = CommonHelper.RenderPartial("~/Views/EmailTemplates/Reservation/ReservationConfirmation26Hr.cshtml", emailResponseModel);
            _queuedEmailService.SendEmailForReservation(emailResponseModel, "ReservationConfirmation26Hr", templateBody, CommonHelper.PpnAdminBcc());
        }

        public void OrgLicenseBillAutoPay(int id, ref string msgType, ref string msgText)
        {
            throw new NotImplementedException();
        }

        public void OrgLicenseBillPendingNotify(int id, ref string msgType, ref string msgText)
        {
            throw new NotImplementedException();
        }

        private bool CaptureLogFailure(string cardNumber, string cardType, int userId, long reservationId, List<OrgAdminUserId> adminUserIds,
            string reason = "Invalid Card number or Card Type.", bool isException = false, bool isSystemPay = true)
        {
            bool isValid = true;

            CreditCardTypeType creditCardType;
            Enum.TryParse(cardType, out creditCardType);

            if (!CreditCardUtility.IsValidNumber(EncryptionHelper.Decrypt(cardNumber), creditCardType))
            {
                var errorModel = new PaymentLog
                {
                    CardNumber = cardNumber,
                    UserId = userId,
                    Module = "Reservation",
                    ModuleId = reservationId,
                    Reason = reason,
                    LoggedDate = DateTime.UtcNow,
                    IsSystemPay = isSystemPay
                };

                _commonSystemAndJobService.LogPaymentErrors(errorModel);
                if (!isException)
                {
                    _notificationViewModelService.SendInvalidCardOrCardTypeNotification(errorModel, adminUserIds, userId);
                }
                isValid = false;
            }
            return isValid;
        }
        #endregion Reservation


        #region license
        public void OrgLicenseRenewBillNotify(OrgLicenseRenewBillSaveOutputModel model)
        {
            var orgAdmins = _commonSystemAndJobService.GetOrgAdmins(Convert.ToInt32(model.OrganizationId));
            if (orgAdmins != null && orgAdmins.Any())
            {
                var owner = orgAdmins.FirstOrDefault(x => x.IsOwner == true);
                var messageTemplate = _commonSystemAndJobService.GetMessageTemplateByName("OrgLicenseBILLReady", model.OrganizationId ?? 0);
                var sb = new StringBuilder();
                sb.Append(messageTemplate.Body);
                sb.Replace("%FULLNAME", owner.FullName)
                .Replace("%BILLAMOUNT%", string.Format("$ {0}", model.TotalAmount));
                var pPnAddressTemplate = _commonSystemAndJobService.GetMessageTemplateByName("PPNAddressTemplate");
                if (pPnAddressTemplate != null)
                {
                    sb.Replace("%PPNAddressTemplate%", pPnAddressTemplate.Body);
                }
                var emailToSend = new QueuedEmail_UpdateInput
                {
                    ActionType = "ADD",
                    Priority = 20,
                    OrganizationId = model.OrganizationId,
                    CreatedOnUtc = DateTime.UtcNow,
                    SentOnUtc = DateTime.UtcNow,
                    Subject = messageTemplate.Subject,
                    Body = sb.ToString(),
                    EmailAccountId = messageTemplate.EmailAccountId,
                    From = messageTemplate.Email,
                    FromName = messageTemplate.EmailAccountName,
                    Bcc = CommonHelper.PpnAdminBcc(),
                    To = owner.Email,
                    CC = string.Join(";", orgAdmins.Where(x => x.IsOwner != true).Select(a => a.Email.ToString())),
                    ToName = owner.FullName
                };
                _queuedEmailService.UpdateQueuedEmail(ref emailToSend);
                var notificationModel = new PaymentCommonEmailAndPushNotificationModel();
                notificationModel.TotalAmount = model.TotalAmount.ToString();
                notificationModel.OrgId = model.OrganizationId;
                notificationModel.AdminNotification = true;
                notificationModel.Admin = orgAdmins;
                _notificationViewModelService.OrgLicenseRenewBillReadyNotification(notificationModel);

            }


        }
        #endregion
    }
}