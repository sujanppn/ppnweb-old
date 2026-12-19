using System;
using System.Collections.Generic;
using System.Dynamic;
using System.Globalization;
using System.Linq;
using System.Threading;
using Elmah;
using Microsoft.AspNet.Identity;
using Newtonsoft.Json;
using PPN.API.Helper;
using PPN.API.Plugins.Payments.AuthorizeNet;
using PPN.API.ViewModel;
using PPN.API.ViewModelService.Notification;
using PPN.Entities.StoredProcedures.Models;
using PPN.Entities.StoredProcedures.Models.License;
using PPN.Entities.StoredProcedures.Models.Payment;
using PPN.Service.License;
using PPN.Service.Payment;

namespace PPN.API.ViewModelService
{
    public interface IBillPaymentViewModelService
    {
        CommonResponseModel CreditCardNumberUpdate(CreditCardNumberInputViewModel model);
        CommonResponseModel OrgCreditCardNumberUpdate(CreditCardNumberInputViewModel model);
        CommonResponseModel SetOrgCardNumberAsPrimary(int cardId);
        CommonResponseModel CreditCardNumberDelete(int id, int? userId = 0);
        CommonResponseModel CreditCardNumberGetMasked(int? userId = 0);
        CommonResponseModel OrgCreditCardNumberGetMasked(int orgId, bool? showPrimaryOnly);
        CommonResponseModel OrgLicensePaymentUpdate(OrgLicensePaymentCardInputViewModel model);
        CommonResponseModel EventPaymentUpdate(EventPaymentInputViewModel model, out EventPaymentSuccessModel billmodel);
        CommonResponseModel EventPaymentUpdate(MultipleEventPaymentInputViewModel model, out EventPaymentSuccessModel billmodel);
        CommonResponseModel EventPaymentUpdateCashCheque(EventPaymentCashChequeInputViewModel model);
        CommonResponseModel MultipleEventPaymentUpdateCashCheque(MultipleEventPaymentCashChequeInputViewModel model);
        CommonResponseModel EventPaymentUpdateCashChequeByCoach(EventPaymentCashChequeByCoachInputViewModel model);

        CommonResponseModel MembershipPaymentUpdateCashChequeByCoach(MembershipPaymentCashChequeByCoachInputViewModel model);


        CommonResponseModel EventPaymentUpdateRefund(EventPaymentRefundInputViewModel model);
        CommonResponseModel EventCashPaymentCancel(EventCashPaymentCancelInputModel model);

        CommonResponseModel MembershipCashPaymentCancel(MembershipCashPaymentCancelInputModel model);


    }
    public class BillPaymentViewModelService : IBillPaymentViewModelService
    {
        private readonly IBillPaymentService _billPaymentService;
        private readonly CustomUserManager _userManager;
        private readonly AuthorizeNetPaymentProcessorV2 _authorizeNetPaymentProcessorV2;
        private readonly INotificationViewModelService _notificationViewModelService;
        private readonly IEventNotificationViewModelService _eventNotificationViewModelService;
        private readonly IQueuedEmailViewModelService _queuedEmailViewModelService;
        private readonly ILicenseNotificationViewModelService _licenseNotificationViewModelService;
        private readonly ILicenseService _orgLicenseService;
        public BillPaymentViewModelService(IBillPaymentService billPaymentService,
            INotificationViewModelService notificationViewModelService,
            IQueuedEmailViewModelService queuedEmailViewModelService,
            ILicenseNotificationViewModelService licenseNotificationViewModelService,
            IEventNotificationViewModelService eventNotificationViewModelService, ILicenseService licenseService)
        {
            _userManager = Startup.UserManagerFactory();
            _billPaymentService = billPaymentService;
            _notificationViewModelService = notificationViewModelService;
            _queuedEmailViewModelService = queuedEmailViewModelService;
            _licenseNotificationViewModelService = licenseNotificationViewModelService;
            _eventNotificationViewModelService = eventNotificationViewModelService;
            _orgLicenseService = licenseService;
            _authorizeNetPaymentProcessorV2 = new AuthorizeNetPaymentProcessorV2();
        }

        public CommonResponseModel CreditCardNumberUpdate(CreditCardNumberInputViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

            var userId = user.UserId;
            var requestingUserId = user.UserId;

            if (model.UserId.HasValue && model.UserId > 0)
            {
                userId = model.UserId ?? 0;
            }

            var year = DateTime.Now.Year.ToString().Substring(0, 2) + model.CardExpirationYear;
            var lastDay = DateTime.DaysInMonth(Convert.ToInt32(year), Convert.ToInt32(model.CardExpirationMonth));
            var expireDate = new DateTime(Convert.ToInt32(year), Convert.ToInt32(model.CardExpirationMonth), lastDay);

            var data = new CardNumber_UpdateInput
            {
                ActionType = "UPDATE",
                CardType = model.CardType,
                CardName = model.CardName,
                MaskedCreditCardNumber = CreditCardUtility.GetMaskedCreditCardNumber(model.CreditCardNumber),
                CardNumber = EncryptionHelper.Encrypt(model.CreditCardNumber),
                CardCvv2 = EncryptionHelper.Encrypt(model.CardCvv2),
                CardExpirationMonth = EncryptionHelper.Encrypt(model.CardExpirationMonth),
                CardExpirationYear = EncryptionHelper.Encrypt(model.CardExpirationYear),
                CardExpireDate = expireDate,
                OrganizationId = model.OrganizationId,
                BillingAddressId = model.BillingAddressId,
            };
            data.CardName = model.CardName;
            data.UserId = userId;
            data.RequestingUserId = requestingUserId;
            data.RequestingUserOrganizationId = model.OrganizationId;

            _billPaymentService.CardNumberUpdate(ref data);
            if (data.MsgType == "ERROR")
            {
                var returndata = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = data.MsgText } }, IsError = true };
                return returndata;
            }
            var outputModel = new CommonResponseModel();
            return outputModel;
        }

        public CommonResponseModel OrgCreditCardNumberUpdate(CreditCardNumberInputViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = new OrgCardNumber_UpdateInput
            {
                ActionType = "ADD",
                CardType = model.CardType,
                CardName = model.CardName,
                MaskedCreditCardNumber = CreditCardUtility.GetMaskedCreditCardNumber(model.CreditCardNumber),
                CardNumber = EncryptionHelper.Encrypt(model.CreditCardNumber),
                CardCvv2 = EncryptionHelper.Encrypt(model.CardCvv2),
                CardExpirationMonth = EncryptionHelper.Encrypt(model.CardExpirationMonth),
                CardExpirationYear = EncryptionHelper.Encrypt(model.CardExpirationYear),
                OrganizationId = model.OrganizationId,
                BillingAddressId = model.BillingAddressId,
                IsPrimary = model.IsPrimary
            };
            data.CardName = model.CardName;
            data.UserId = user.UserId;
            _billPaymentService.OrgCardNumberUpdate(ref data);
            if (data.MsgType == "ERROR")
            {
                var returndata = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = data.MsgText } }, IsError = true };
                return returndata;
            }
            var outputModel = new CommonResponseModel();
            return outputModel;
        }

        public CommonResponseModel SetOrgCardNumberAsPrimary(int cardId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = new OrgCardNumber_UpdateInput
            {
                ActionType = "UPDATE",
                IsPrimary = true,
                UserId = user.UserId,
                Id = cardId
            };

            _billPaymentService.SetOrgCardNumberPrimary(ref data);
            if (data.MsgType == "ERROR")
            {
                var returndata = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = data.MsgText } }, IsError = true };
                return returndata;
            }
            var outputModel = new CommonResponseModel();
            return outputModel;
        }

        public CommonResponseModel CreditCardNumberDelete(int id, int? userId = 0)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var _userId = user.UserId;
            if (userId > 0)
            {
                _userId = userId ?? 0;
            }
            var data = new CardNumber_UpdateInput { ActionType = "DELETE", Id = id, UserId = _userId };
            _billPaymentService.CardNumberUpdate(ref data);
            if (data.MsgType == "ERROR")
            {
                var returndata = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = data.MsgText } }, IsError = true };
                return returndata;
            }
            var outputModel = new CommonResponseModel();
            return outputModel;
        }

        public CommonResponseModel CreditCardNumberGetMasked(int? userId = 0)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var _userId = user.UserId;
            if (userId > 0)
            {
                _userId = userId ?? 0;
            }

            var data = new CardNumber_GetInput { UserId = _userId, RequestingUserId = user.UserId };
            var output = _billPaymentService.GetCardNumber(ref data);
            if (data.MsgType == "ERROR")
            {
                var returndata = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = data.MsgText } }, IsError = true };
                return returndata;
            }
            if (output != null)
            {
                output.CardNumber = "**********";
                output.CardCvv2 = "****";
                if (!String.IsNullOrEmpty(output.CardExpirationMonth) && !String.IsNullOrEmpty(output.CardExpirationYear))
                {
                    output.CardExpirationMonth = EncryptionHelper.Decrypt(output.CardExpirationMonth);
                    output.CardExpirationYear = EncryptionHelper.Decrypt(output.CardExpirationYear);
                }
            }
            var outputModel = new CommonResponseModel { Data = output };
            return outputModel;
        }

        public CommonResponseModel OrgCreditCardNumberGetMasked(int orgId, bool? showPrimaryOnly)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            //showPrimaryOnly is true by default in SP
            var data = new OrgCardNumber_GetInput { RequestingUserId = user.UserId, OrganizationId = orgId, ShowPrimaryOnly = showPrimaryOnly };
            var output = _billPaymentService.GetOrgCardNumber(ref data);
            if (data.MsgType == "ERROR")
            {
                var returndata = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = data.MsgText } }, IsError = true };
                return returndata;
            }
            if (output != null)
            {
                for (int i = 0; i < output.Count; i++)
                {
                    output[i].CardNumber = "**********";
                    output[i].CardCvv2 = "****";
                    if (!String.IsNullOrEmpty(output[i].CardExpirationMonth) && !String.IsNullOrEmpty(output[i].CardExpirationYear))
                    {
                        output[i].CardExpirationMonth = EncryptionHelper.Decrypt(output[i].CardExpirationMonth);
                        output[i].CardExpirationYear = EncryptionHelper.Decrypt(output[i].CardExpirationYear);
                    }
                }
            }
            var outputModel = new CommonResponseModel { Data = output };
            return outputModel;
        }

        public CommonResponseModel OrgLicensePaymentUpdate(OrgLicensePaymentCardInputViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = new OrgLicensePaymentInput
            {
                CardType = model.CardType,
                CardName = model.CardName,
                MaskedCreditCardNumber = CreditCardUtility.GetMaskedCreditCardNumber(model.CreditCardNumber),
                PaymentMethodSystemName = "CreditCard",
                CardNumber = EncryptionHelper.Encrypt(model.CreditCardNumber),
                CardCvv2 = EncryptionHelper.Encrypt(model.CardCvv2),
                CardExpirationMonth = EncryptionHelper.Encrypt(model.CardExpirationMonth),
                CardExpirationYear = EncryptionHelper.Encrypt(model.CardExpirationYear),
                BillTotal = model.BillTotal,
                BillingAddressId = model.BillingAddressId,
                OrgLicenseBillIds = model.OrgLicenseBillIds,
                PaidBy = user.UserId,
                Remarks = model.Remarks,
                OrganizationId = model.OrganizationId,
                OrgLicensePaymentId = model.OrgLicensePaymentId
            };
            data.PaymentMethodSystemName = model.PaymentMethodSystemName;
            data.PaymentStatusId = (int)PaymentStatus.Pending;
            data.PaidDate = DateTime.UtcNow;
            _billPaymentService.OrgLicensePaymentUpdate(ref data);
            if (data.MsgType == "ERROR")
            {
                var returndata = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = data.MsgText } }, IsError = true };
                return returndata;
            }
            var outputModel = new CommonResponseModel();
            var creditcarddetails = _billPaymentService.OrgLicenseBillPaymentCardDetail(Convert.ToInt32(data.ReturnPrimaryID));
            var payment = _authorizeNetPaymentProcessorV2.ProcessPayment(creditcarddetails);
            if (payment.Success)
            {
                data.OrgLicensePaymentId = Convert.ToInt32(data.ReturnPrimaryID);
                data.AuthorizationTransactionCode = payment.AuthorizationTransactionCode;
                data.CaptureTransactionId = payment.CaptureTransactionId;
                data.PaymentStatusId = (int)PaymentStatus.Paid;
                data.PaymentGUID = null;
                data.ReturnPrimaryID = "";
                _billPaymentService.OrgLicensePaymentUpdate(ref data);


                if (model.SaveCreditCard == true)
                {
                    var cardmodel = new OrgCardNumber_UpdateInput
                    {
                        OrganizationId = model.OrganizationId,
                        BillingAddressId = model.BillingAddressId,
                        CardCvv2 = data.CardCvv2,
                        CardExpirationMonth = data.CardExpirationMonth,
                        CardExpirationYear = data.CardExpirationYear,
                        MaskedCreditCardNumber = data.MaskedCreditCardNumber,
                        CardName = data.CardName,
                        CardNumber = data.CardNumber,
                        UserId = user.UserId,
                        CardType = data.CardType,
                        ActionType = "ADD",
                        IsPrimary = true
                    };
                    ////_billPaymentService.CardNumberUpdate(ref cardmodel);
                    _billPaymentService.OrgCardNumberUpdate(ref cardmodel);
                }
                var licensebillId = Convert.ToInt32(model.OrgLicenseBillIds.Split(',').ToList().LastOrDefault());
                var licensebillDetail = _orgLicenseService.OrgLicenseBillDetail(licensebillId, null);
                //Notification 
                var notificationModel = new PaymentCommonEmailAndPushNotificationModel
                {
                    FullName = user.FirstName + " " + user.LastName,
                    PaidDate = (data.PaidDate != null) ? Convert.ToDateTime(data.PaidDate).ToShortDateString() : "",
                    PaidAmount = CommonHelper.GetUsdAmount(creditcarddetails.TotalAmount),
                    TotalAmount = CommonHelper.GetUsdAmount(creditcarddetails.TotalAmount),
                    UserId = user.UserId,
                    Email = user.UserEmail,
                    ConfirmationCode = payment.AuthorizationTransactionCode ?? payment.CaptureTransactionId,
                    MaskedCreditCardNumber = data.MaskedCreditCardNumber,
                    Title = creditcarddetails.Title,
                    OrganizationName = creditcarddetails.OrganizationName,
                    AdminNotification = true,
                    Parms = licensebillDetail,
                    OrgId = model.OrganizationId,
                    CardType = data.CardType
                };
                outputModel.Data = notificationModel;
                _licenseNotificationViewModelService.OrgLicensePaymentSuccessNotification(notificationModel);

            }
            else
            {
                try
                {
                    var input = new OrgLicenseUpdateOnPaymentFailureInput
                    {
                        OrgLicenseBillId = Convert.ToInt32(model.OrgLicenseBillIds.Split(',').ToList().FirstOrDefault()),
                        OrgLicensePaymentId = Convert.ToInt32(data.ReturnPrimaryID),
                        IsPaymentsuccess = false
                    };
                    _billPaymentService.OrgLicensePaymentFailureUpdate(ref input);
                    LogWriter.WriteLogToFile("OrgLicensePaymentFailure.txt", " OrgLicenseBillId:" + model.OrgLicenseBillIds + " OrgLicensePaymentId:" + data.ReturnPrimaryID + "payment error:" + payment.Errors.FirstOrDefault());


                }
                catch (Exception ex)
                {
                    LogWriter.WriteLogToFile("OrgLicensePaymentFailure.txt", " OrgLicenseBillId:" + model.OrgLicenseBillIds + ex.Message + " OrgLicensePaymentId:" + data.ReturnPrimaryID);
                }
                outputModel.IsError = true;
                try
                {
                    var keyval = payment.Errors.Select(item => new KeyValue { Value = item }).ToList();
                    outputModel.Message = keyval;
                }
                catch (Exception)
                {
                }
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(model)));
            }
            return outputModel;

        }

        public CommonResponseModel EventPaymentUpdate(EventPaymentInputViewModel model, out EventPaymentSuccessModel billmodel)
        {
            billmodel = new EventPaymentSuccessModel();
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            //var userId = user.UserId;

            var data = new EventPaymentInput
            {
                CardType = model.CardType,
                CardName = model.CardName,
                MaskedCreditCardNumber = CreditCardUtility.GetMaskedCreditCardNumber(model.CreditCardNumber),
                PaymentMethodSystemName = "CreditCard",
                CardNumber = EncryptionHelper.Encrypt(model.CreditCardNumber),
                CardCvv2 = EncryptionHelper.Encrypt(model.CardCvv2),
                CardExpirationMonth = EncryptionHelper.Encrypt(model.CardExpirationMonth),
                CardExpirationYear = EncryptionHelper.Encrypt(model.CardExpirationYear),
                EventFee = model.TotalAmount,
                PaidBy = user.UserId,
                RequestingUserId = user.UserId,
                Remarks = model.Remarks,
                PaymentStatusId = (int)PaymentStatus.Pending,
                CouponCode = model.CouponCode,
                PaidDate = DateTime.UtcNow,
                BillingAddressId = model.BillingAddressId,
                EventMetaId = model.EventMetaId,
                EventPaymentId = 0,
                PaymentGUID = string.Empty,
                ReturnPrimaryID = string.Empty,
                MsgText = string.Empty,
                MsgType = string.Empty
            };
            if (model.UserId != null && model.UserId > 0)
            {
                data.PaidBy = model.UserId;
                data.RequestingUserId = user.UserId;
            }
            try
            {
                _billPaymentService.EventPaymentUpdate(ref data);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(data)));
                return new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() } }, IsError = true };
            }

            if (data.MsgType == "ERROR")
            {
                var returndata = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = data.MsgText } }, IsError = true };
                return returndata;
            }
            var creditcarddetails = _billPaymentService.EventPaymentCardDetail(Convert.ToInt32(data.ReturnPrimaryID), data.PaymentGUID);

            var outputModel = new CommonResponseModel { IsError = false };
            if (creditcarddetails.TotalAmount > 0 && creditcarddetails.PaymentStatusId == (int)PaymentStatus.Pending)
            {
                var payment = _authorizeNetPaymentProcessorV2.ProcessPayment(creditcarddetails);
                if (payment.Success)
                {
                    data.EventPaymentId = Convert.ToInt32(data.ReturnPrimaryID);
                    data.AuthorizationTransactionCode = payment.AuthorizationTransactionCode;
                    data.CaptureTransactionId = payment.CaptureTransactionId;
                    data.PaymentStatusId = (int)PaymentStatus.Paid;
                    data.CouponCode = "";
                    _billPaymentService.EventPaymentUpdate(ref data);

                    billmodel.ConfirmationNumber = payment.AuthorizationTransactionCode ?? payment.CaptureTransactionId;
                    billmodel.PaidAmount = CommonHelper.GetUsdAmount(creditcarddetails.TotalAmount);
                    billmodel.MaskedCreditCardNumber = data.MaskedCreditCardNumber;
                    billmodel.PaymentStatus = ((PaymentStatus)data.PaymentStatusId).ToString();
                    billmodel.PaidDate = data.PaidDate;
                }
                else
                {
                    outputModel.IsError = true;
                    var keyval = payment.Errors.Select(item => new KeyValue { Value = item }).ToList();
                    outputModel.Message = keyval;
                    ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(payment)));
                }
            }
            else
            {
                billmodel.ConfirmationNumber = "N/A";
                billmodel.PaidAmount = "$0.00";
                billmodel.MaskedCreditCardNumber = data.MaskedCreditCardNumber;
                billmodel.PaymentStatus = ((PaymentStatus)data.PaymentStatusId).ToString();
                billmodel.PaidDate = data.PaidDate;
            }
            return outputModel;

        }

        public CommonResponseModel EventPaymentUpdate(MultipleEventPaymentInputViewModel model, out EventPaymentSuccessModel billmodel)
        {
            billmodel = new EventPaymentSuccessModel();
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = new MultipleEventPaymentInput
            {
                CardType = model.CardType,
                CardName = model.CardName,
                MaskedCreditCardNumber = CreditCardUtility.GetMaskedCreditCardNumber(model.CreditCardNumber),
                PaymentMethodSystemName = "CreditCard",
                CardNumber = EncryptionHelper.Encrypt(model.CreditCardNumber),
                CardCvv2 = EncryptionHelper.Encrypt(model.CardCvv2),
                CardExpirationMonth = EncryptionHelper.Encrypt(model.CardExpirationMonth),
                CardExpirationYear = EncryptionHelper.Encrypt(model.CardExpirationYear),
                EventFee = model.TotalAmount,
                PaidBy = user.UserId,
                Remarks = model.Remarks,
                PaymentStatusId = (int)PaymentStatus.Pending,
                CouponCode = model.CouponCode,
                PaidDate = DateTime.UtcNow,
                BillingAddressId = model.BillingAddressId,
                EventMetaIds = string.Join(",", model.EventMetaIds),
                EventPaymentId = 0,
                PaymentGUID = string.Empty,
                ReturnPrimaryID = string.Empty,
                MsgText = string.Empty,
                MsgType = string.Empty
            };

            if (model.UserId > 0)
            {
                data.PaidBy = model.UserId;
                data.RequestingUserId = user.UserId;
            }
            if (model.TotalAmount <= 0)
            {
                data.PaymentStatusId = (int)PaymentStatus.Paid;
            }

            try
            {
                _billPaymentService.EventPaymentUpdate(ref data);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(data)));
                return new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() } }, IsError = true };
            }

            if (data.MsgType == "ERROR")
            {
                var returndata = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = data.MsgText } }, IsError = true };
                return returndata;
            }
            var outputModel = new CommonResponseModel { IsError = false };
            if (model.TotalAmount > 0)
            {
                var creditcarddetails = _billPaymentService.EventPaymentCardDetail(Convert.ToInt32(data.ReturnPrimaryID), data.PaymentGUID);
                var payment = _authorizeNetPaymentProcessorV2.ProcessPayment(creditcarddetails);
                if (payment.Success)
                {
                    data.EventPaymentId = Convert.ToInt32(data.ReturnPrimaryID);
                    data.AuthorizationTransactionCode = payment.AuthorizationTransactionCode;
                    data.PaymentStatusId = (int)PaymentStatus.Paid;
                    data.CouponCode = "";
                    data.CaptureTransactionId = payment.CaptureTransactionId;
                    _billPaymentService.EventPaymentUpdate(ref data);
                    billmodel.ConfirmationNumber = payment.AuthorizationTransactionCode ?? data.CaptureTransactionId;
                    billmodel.PaidAmount = "$" + Decimal.Round(creditcarddetails.TotalAmount, 2).ToString(CultureInfo.InvariantCulture);
                    billmodel.MaskedCreditCardNumber = data.MaskedCreditCardNumber;
                    billmodel.PaymentStatus = ((PaymentStatus)data.PaymentStatusId).ToString();
                    billmodel.PaidDate = data.PaidDate;
                }
                else
                {
                    outputModel.IsError = true;
                    var keyval = payment.Errors.Select(item => new KeyValue { Value = item }).ToList();
                    outputModel.Message = keyval;
                    ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(payment)));
                }
            }
            else
            {
                billmodel.ConfirmationNumber = "N/A";
                billmodel.PaidAmount = "$0.00";
                billmodel.MaskedCreditCardNumber = data.MaskedCreditCardNumber;
                billmodel.PaymentStatus = ((PaymentStatus)data.PaymentStatusId).ToString();
                billmodel.PaidDate = data.PaidDate;
            }

            return outputModel;

        }

        public CommonResponseModel EventPaymentUpdateCashCheque(EventPaymentCashChequeInputViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = new EventPaymentInput
            {
                PaymentMethodSystemName = "CashCheck",
                PaidBy = user.UserId,
                RequestingUserId = user.UserId,
                ChequeNumber = model.ChequeNumber,
                ChequeAmount = model.ChequeAmount,
                PaymentStatusId = (model.OrgId != null && model.OrgId > 0) ? (int)PaymentStatus.Paid : (int)PaymentStatus.Pending,
                PaidDate = DateTime.UtcNow,
                EventMetaId = model.EventMetaId,
                EventPaymentId = 0,
                CouponCode = model.CouponCode,
                PaymentGUID = string.Empty,
                ReturnPrimaryID = string.Empty,
                MsgText = string.Empty,
                MsgType = string.Empty
            };
            if (model.UserId != null && model.UserId > 0)
                data.PaidBy = model.UserId;
            try
            {
                _billPaymentService.EventPaymentUpdate(ref data);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(data)));
                return new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() } }, IsError = true };

            }
            if (data.MsgType == "ERROR")
            {
                var returndata = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = data.MsgText } }, IsError = true };
                return returndata;
            }
            var outputModel = new CommonResponseModel { Data = data.ReturnPrimaryID };
            return outputModel;
        }

        public CommonResponseModel MultipleEventPaymentUpdateCashCheque(MultipleEventPaymentCashChequeInputViewModel model)
        {
           // var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = new MultipleEventPaymentInput
            {
                PaymentMethodSystemName = "CashCheck",
                PaidBy = CommonHelper.ReqUserId(),
                ChequeNumber = model.ChequeNumber,

                PaymentStatusId = (model.OrgId.HasValue && model.OrgId > 0) ? (int)PaymentStatus.Paid : (int)PaymentStatus.Pending,
                PaidDate = DateTime.UtcNow,
                EventMetaIds = string.Join(",", model.EventMetaIds),
                EventPaymentId = 0,
                CouponCode = model.CouponCode,
                PaymentGUID = string.Empty,
                ReturnPrimaryID = string.Empty,
                MsgText = string.Empty,
                MsgType = string.Empty,
                ChequeAmount=model.ChequeAmount,
                RequestingUserId=CommonHelper.ReqUserId()
            };

            if (model.UserId.HasValue && model.UserId > 0)
            {
                data.PaidBy = model.UserId;
            }
            try
            {
                _billPaymentService.EventPaymentUpdate(ref data);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(data)));
                return new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() } }, IsError = true };
            }
            if (data.MsgType == "ERROR")
            {
                var returndata = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = data.MsgText } }, IsError = true };
                return returndata;
            }
            var outputModel = new CommonResponseModel { Data = data.ReturnPrimaryID };
            return outputModel;
        }

        public CommonResponseModel EventPaymentUpdateCashChequeByCoach(EventPaymentCashChequeByCoachInputViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = new EventPaymentCashChequeInput
            {
                RequestingUserId = user.UserId,
                ChequeAmount = model.ChequeAmount,
                ChequeNumber = model.ChequeNumber,
                PaymentStatusId = (int)PaymentStatus.Paid,
                PaymentGUID = model.PaymentGUID
            };
            try
            {
                _billPaymentService.EventPaymentUpdateCashChequeByCoach(ref data);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(data)));
                return new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() } }, IsError = true };
            }
            if (data.MsgType == "ERROR")
            {
                var returndata = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = data.MsgText } }, IsError = true };
                return returndata;
            }
            var outputModel = new CommonResponseModel();
            return outputModel;
        }


        public CommonResponseModel MembershipPaymentUpdateCashChequeByCoach(MembershipPaymentCashChequeByCoachInputViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = new MemberPaymentCashChequeInput
            {
                RequestingUserId = user.UserId,
                ChequeAmount = model.ChequeAmount,
                ChequeNumber = model.ChequeNumber,
                PaymentStatusId = (int)PaymentStatus.Paid,
                PaymentGUID = model.PaymentGUID,
                OrgMembershipPaymentId = model.OrgMembershipPaymentId
            };
            try
            {
                _billPaymentService.MemberPaymentUpdateCashChequeByCoach(ref data);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(data)));
                return new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() } }, IsError = true };
            }
            if (data.MsgType == "ERROR")
            {
                var returndata = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = data.MsgText } }, IsError = true };
                return returndata;
            }
            var outputModel = new CommonResponseModel();
            return outputModel;
        }

        public CommonResponseModel EventPaymentUpdateRefund(EventPaymentRefundInputViewModel model)
        {
            var outputModel = new CommonResponseModel();
            {
                string msgType;
                string msgText;
                _billPaymentService.EventPaymentRefundCheck(model.EventPaymentId ?? 0, model.PaymentGUID, out msgType, out msgText);
                if (msgType != "OK")
                {
                    outputModel.IsError = true;
                    outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = msgText } };
                    return outputModel;
                }
            }
            BillPaymentCardDetailModel data = _billPaymentService.EventPaymentCardDetail(Convert.ToInt32(model.EventPaymentId ?? 0), model.PaymentGUID);
            //if (data.IsSettled == true)
            //{
            //    outputModel.IsError = true;
            //    outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "This payment is already settled. Please Contact PPN for more info." } };
            //    return outputModel;

            //}
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var inputmodel = new RefundPaymentRequest
            {
                MaskedCreditCardNumber = data.MaskedCreditCardNumber,
                AuthorizationTransactionCode = data.AuthorizationTransactionCode,
                CaptureTransactionId = data.CaptureTransactionId,
                PaymentGUID = data.OrderGuid,
                AmountToRefund = Convert.ToDecimal(model.Refund)
            };
            //inputmodel.CaptureTransactionId = data.CaptureTransactionId;
            //inputmodel.PaymentGUID = data.OrderGuid;
            //inputmodel.AmountToRefund = Convert.ToDecimal(model.Refund);


            if (data.TotalAmount >= (data.RefundedAmount + model.Refund))
            {
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(inputmodel)));
                var payment = _authorizeNetPaymentProcessorV2.Refund(inputmodel);
                if (payment.Success)
                {
                    var refundModel = new EventPaymentRefundInput
                    {
                        PaymentGUID = data.OrderGuid,
                        RefundedAmount = model.Refund,
                        RequestingUserId = user.UserId
                    };
                    _billPaymentService.EventPaymentRefund(ref refundModel);
                    if (refundModel.MsgType != "OK")
                    {
                        ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(refundModel)));
                    }
                    else
                    {
                        //send notification + email
                        var notificationModel = _billPaymentService.GetDetailForEventRefundNotification(model.EventPaymentId, model.PaymentGUID);
                        notificationModel.AdminNotification = true;
                        _eventNotificationViewModelService.GetDetailForEventRefundNotification(notificationModel);
                    }
                    outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = refundModel.MsgText } };
                }
                else
                {
                    outputModel.IsError = true;
                    outputModel.Message = payment.Errors.Select(item => new KeyValue { Value = item }).ToList();
                }
            }
            else
            {
                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Refund amount is greater than paid amount" } };
            }

            return outputModel;
        }

        public CommonResponseModel EventCashPaymentCancel(EventCashPaymentCancelInputModel model)
        {
            var outputModel = new CommonResponseModel { IsError = false };

            string msgType;
            string msgText;
            _billPaymentService.EventCashPaymentCancel(model.PaymentGUID, model.RequestingUserId ?? 0, model.EventMetaId, out msgType, out msgText);
            if (msgType == "OK") return outputModel;
            ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(model)));
            outputModel.IsError = true;
            outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = msgText } };
            return outputModel;
        }


        public CommonResponseModel MembershipCashPaymentCancel(MembershipCashPaymentCancelInputModel model)
        {
            var outputModel = new CommonResponseModel { IsError = false };
            string msgType;
            string msgText;
            _billPaymentService.MembershipCashPaymentCancel(model.PaymentGUID, model.RequestingUserId ?? 0, model.OrgMembershipPaymentId, out msgType, out msgText);
            if (msgType == "OK") return outputModel;
            ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(model)));
            outputModel.IsError = true;
            outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = msgText } };
            return outputModel;
        }
    }
}