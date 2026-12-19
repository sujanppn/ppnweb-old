using System;
using System.Collections.Generic;
using System.Dynamic;
using System.Linq;
using System.Threading;
using AutoMapper.Internal;
using Elmah;
using Microsoft.AspNet.Identity;
using Newtonsoft.Json;
using PPN.API.Helper;
using PPN.API.Plugins.Payments.AuthorizeNet;
using PPN.API.ViewModel;
using PPN.API.ViewModelService.Notification;
using PPN.Entities.StoredProcedures.Models;
using PPN.Entities.StoredProcedures.Models.License;
using PPN.Entities.StoredProcedures.Models.Org;
using PPN.Entities.StoredProcedures.Models.Payment;
using PPN.Service.Organization;
using PPN.Service.Payment;

namespace PPN.API.ViewModelService
{
    public interface IOrgMembershipViewModelService
    {
        CommonResponseModel GetOrgMemberShipFeeCategory(OrgMemberShipFeeCategoryGetInputViewModel model);
        CommonResponseModel GetOrgMemberShipFeeCategoryV2(OrgMemberShipFeeCategoryGetInputViewModel model);

        CommonResponseModel UpdateOrgMemberShipFeeCategory(OrgMemberShipFeeCategoryInputViewModel model);
        CommonResponseModel DeleteOrgMemberShipFeeCategory(int orgMemberShipFeeCategoryId);
        CommonResponseModel OrgMembershipRegistrationSave(OrgMembershipRegistration_InputViewModel model);
        CommonResponseModel GetOrgMemberList(OrgMemberGet_InputViewModel model);
        CommonResponseModel OrgMembershipPaymentRefund(OrgMembershipPaymentRefundInputViewModel model);
        CommonResponseModel OrgMembershipLookupByUser(int? userId = 0);
        CommonResponseModel GetOrgMemberDetail(GetOrgMemberDetailInputViewModel model);
        CommonResponseModel DeleteOrgMembership(int membershipRegistrationId);
        CommonResponseModel SuspendOrgMembership(OrgMembershipSuspend_ViewModel model);

        CommonResponseModel OrgMembershipCreditCardPayment(OrgMembershipPayment_InputViewModel model);

        CommonResponseModel OrgMembershipCashCheckPayment(OrgMembershipCashCheckPayment_InputViewModel model);


        CommonResponseModel OrgMembershipBillGetCoach(OrgMembershipBillGetInputModelCoach model);

        CommonResponseModel CashCheckPaymentByCoach(CashChequePaymentByCoachModel model);


        CommonResponseModel OrgMembershipPaymentSettingUpdate(OrgMembershipPaymentSettingUpdateModel model);
        CommonResponseModel OrgMembershipPaymentSettingGet(OrgMembershipPaymentSettingGetModel model);


        CommonResponseModel OrgMembershipBillGetPlayer(OrgMembershipBillGetInputModelPlayer model);
        CommonResponseModel OrgMemberShipCancel(OrgMemberShipCancelInputViewModel model);
        CommonResponseModel OrgMemberShipUpdateInvoiceDate(OrgMemberShipInvoiceDateUpdateInputViewModel model);
        CommonResponseModel OrgMemberShipResume(int orgMembershipRegistrationId);


        CommonResponseModel PlayerOrgMembershipList(int userId);
        CommonResponseModel PendingBillPaymentProcess(PendingMembershipPaymentProcessModel model);

        CommonResponseModel DeleteMembershipBills(int billId);

        CommonResponseModel UpdateMembershipBills(OrgMembershipBillUpdateModel model);

        CommonResponseModel OrgMembershipManualBillCreate(OrgMembershipBGManualViewModel model);

        CommonResponseModel OrgMembershipCreditCardPaymentPartial(OrgMembershipPartialPayment_InputViewModel model);

        CommonResponseModel OrgMembershipBillGetPlayerV2(OrgMembershipBillGetInputModelPlayer_Partial model);

        CommonResponseModel OrgMembershipCashCheckPaymentV2(OrgMembershipCashCheckPaymentPartialViewModel model);

        //CommonResponseModel OrgMembershipPaidDetailsGet(int orgMembershipBillId);
        CommonResponseModel OrgMembershipPaidDetailsGet(int orgMembershipBillId, string getFor = "");

        CommonResponseModel OrgMembershipBillGetCoachV2(OrgMembershipBillGetInputModelCoachPartial model);

        CommonResponseModel CashCheckPaymentByCoachV2(CashChequePaymentByCoachModelV2 model);

        CommonResponseModel OrgMembershipUnverifiedPaymentCancel(int orgMembershipPaymentId);

        // CommonResponseModel CashCheckPaymentEmailNotifyTempCoachV2(int orgMembershipPaymentId, int orgMembershipBillId);

         CommonResponseModel PendingBillPaymentProcess_CashCheck(PendingMembershipPaymentProcessModel model);

    }
    public class OrgMembershipViewModelService : IOrgMembershipViewModelService
    {
        private readonly IOrgMembershipService _orgMembershipService;
        private readonly CustomUserManager _userManager;
        private readonly AuthorizeNetPaymentProcessorV2 _authorizeNetPaymentProcessorV2;
        private readonly IOrgMembershipNotificationViewModelService _orgMembershipNotificationViewModelService;
        private readonly IBillPaymentService _billPaymentService;
        public OrgMembershipViewModelService(IOrgMembershipService orgMembershipService, IOrgMembershipNotificationViewModelService membershipNotificationViewModelService,
            IBillPaymentService billPaymentService)
        {
            _orgMembershipService = orgMembershipService;
            _userManager = Startup.UserManagerFactory();
            _authorizeNetPaymentProcessorV2 = new AuthorizeNetPaymentProcessorV2();
            _orgMembershipNotificationViewModelService = membershipNotificationViewModelService;
            _billPaymentService = billPaymentService;

        }
        public CommonResponseModel GetOrgMemberShipFeeCategory(OrgMemberShipFeeCategoryGetInputViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var input = new OrgMemberShipFeeCategoryGetInputModel
            {
                OrganizationId = model.OrganizationId,
                RequestingUserId = user.UserId,
                PageNumber = model.PageNumber,
                PageSize = model.PageSize
            };
            var data = _orgMembershipService.GetOrgMemberShipFeeCategory(input);
            var returnmodel = new CommonResponseModel { Data = data };
            return returnmodel;
        }

        public CommonResponseModel GetOrgMemberShipFeeCategoryV2(OrgMemberShipFeeCategoryGetInputViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var input = new OrgMemberShipFeeCategoryGetInputModel
            {
                OrganizationId = model.OrganizationId,
                RequestingUserId = user.UserId,
                PageNumber = model.PageNumber,
                PageSize = model.PageSize
            };
            var data = _orgMembershipService.GetOrgMemberShipFeeCategoryV2(input);
            var returnmodel = new CommonResponseModel { Data = data };
            return returnmodel;
        }

        public CommonResponseModel UpdateOrgMemberShipFeeCategory(OrgMemberShipFeeCategoryInputViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var input = new OrgMemberShipFeeCategoryInputModel
            {
                ActionType = model.OrgMemberShipFeeCategoryId > 0 ? "UPDATE" : "ADD",
                OrgMemberShipFeeCategoryId = model.OrgMemberShipFeeCategoryId,
                OrganizationId = model.OrganizationId,
                FeeCategory = model.FeeCategory,
                ShortName = model.ShortName,
                MonthlyFeeAmount = model.MonthlyFeeAmount,
                YearlyFeeAmount = model.YearlyFeeAmount,
                MonthlyBaseAmount = model.MonthlyBaseAmount,
                YearlyBaseAmount = model.YearlyBaseAmount,
                TCandCCPaidByPlayer = model.TCandCCPaidByPlayer,
                IsActive = model.IsActive,
                RequestingUserId = user.UserId,
                HasFixedBillingDay = model.HasFixedBillingDay,
                MonthDayToBill = model.MonthDayToBill ?? null,
                MsgText = "",
                MsgType = "",
                ReturnPrimaryID = ""
            };
            _orgMembershipService.UpdateOrgMemberShipFeeCategory(ref input);
            var returnmodel = new CommonResponseModel();
            if (input.MsgType != "OK")
                returnmodel.IsError = true;
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = input.MsgText } };
            returnmodel.Data = input.ReturnPrimaryID;
            return returnmodel;
        }

        public CommonResponseModel DeleteOrgMemberShipFeeCategory(int orgMemberShipFeeCategoryId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var input = new OrgMemberShipFeeCategoryInputModel
            {
                ActionType = "DELETE",
                OrgMemberShipFeeCategoryId = orgMemberShipFeeCategoryId,
                RequestingUserId = user.UserId,
                MsgText = "",
                MsgType = "",
                ReturnPrimaryID = ""
            };
            _orgMembershipService.UpdateOrgMemberShipFeeCategory(ref input);
            var returnmodel = new CommonResponseModel();
            if (input.MsgType != "OK")
                returnmodel.IsError = true;
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = input.MsgText } };
            returnmodel.Data = input.ReturnPrimaryID;
            return returnmodel;
        }

        public CommonResponseModel OrgMembershipRegistrationSave(OrgMembershipRegistration_InputViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var input = new OrgMembershipRegistrationInputModel
            {
                OrgMembershipRegistrationId = model.OrgMembershipRegistrationId ?? 0,
                ActionType = model.OrgMembershipRegistrationId > 0 ? "UPDATE" : "ADD",
                OrgMemberShipFeeCategoryId = model.OrgMemberShipFeeCategoryId,
                OrganizationId = model.OrgId ?? 0,
                MembershipTypeId = model.MembershipTypeId ?? 0,
                UserIds = model.UserIds,
                MembershipFee = model.MembershipFee,
                DiscountAmt = model.DiscountAmt,
                TaxAmt = model.TaxAmt,
                TotalAmt = model.TotalAmt,
                EffectiveDate = model.EffectiveFromDate,
                EffectiveToDate = model.EffectiveToDate,
                GenerateNextBillOnSetByCoach = model.GenerateNextBillOnSetByCoach,
                NumberOfInstallment = model.NumberOfInstallment,
                RequestingUserId = user.UserId,
                AutoCancelMembership = model.AutoCancelMembership,
                BillDueDateXML = UtilityHelpers.Serialize(model.BillDueDates),
                TCandCCPaidByPlayer = model.TCandCCPaidByPlayer ?? false,
                MsgText = "",
                MsgType = "",
                ReturnPrimaryID = "",
                ReturnMembershipBillId = ""
            };
            var inputModel = new OrgMemberGetCommon_InputModel
            {
                OrganizationId = input.OrganizationId,
                OrgMemberShipFeeCategoryId = input.OrgMemberShipFeeCategoryId,
                RequestingUserId = user.UserId,
                ShowAll = 1,
                RootURL = UtilityHelpers.GetAppSettings("ApiURL")
            };
            var previousMember = _orgMembershipService.GetOrgMemberList(inputModel);
            if (input.NumberOfInstallment > 1)
            {
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(input)));
            }

            _orgMembershipService.UpdateOrgMembershipRegistration(ref input);

            var returnmodel = new CommonResponseModel();
            if (input.MsgType != "OK")
            {
                returnmodel.IsError = true;

            }

            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = input.MsgText } };
            returnmodel.Data = input.ReturnPrimaryID;
            if (returnmodel.IsError != true && model.Notify == true)
            {
                try
                {
                    var notificationModel = new OrgMembershipAssignNotificationModel();
                    var newMember = input.UserIds.Split(',').Select(x => int.Parse(x));
                    notificationModel.Receivers = newMember.ToList();
                    notificationModel.UserId = user.UserId;
                    var inputorgMembership = new OrgMemberShipFeeCategoryGetInputModel
                    {
                        OrganizationId = input.OrganizationId,
                        RequestingUserId = user.UserId,
                        OrgMembershipFeeCategoryId = input.OrgMemberShipFeeCategoryId,
                        ShowAll = 1
                    };
                    var data = _orgMembershipService.GetOrgMemberShipFeeCategory(inputorgMembership).OrgMemberShipFeeCategory.FirstOrDefault();
                    if (data != null)
                    {
                        notificationModel.OrgMemberShipName = data.FeeCategory;
                        notificationModel.OrgName = data.OrganizationName;
                        _orgMembershipNotificationViewModelService.OrgMembershipAssignNotification(notificationModel);
                    }
                }
                catch (Exception)
                {
                }
                //To-do send membership assign message

            }

            return returnmodel;
        }

        public CommonResponseModel GetOrgMemberList(OrgMemberGet_InputViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var input = new OrgMemberGetCommon_InputModel
            {
                OrganizationId = model.OrganizationId,
                OrgMemberShipFeeCategoryId = model.OrgMemberShipFeeCategoryId,
                UserId = model.UserId,
                RequestingUserId = user.UserId,
                PageNumber = model.PageNumber,
                PageSize = model.PageSize,
                ShowAll = model.ShowAll ?? 1,
                RootURL = UtilityHelpers.GetAppSettings("ApiURL"),
                SearchText = model.SearchText
            };
            var data = _orgMembershipService.GetOrgMemberList(input);
            var returnmodel = new CommonResponseModel { Data = data };
            return returnmodel;
        }

        public CommonResponseModel OrgMembershipPaymentRefund(OrgMembershipPaymentRefundInputViewModel model)
        {
            var data = _orgMembershipService.OrgMembershipPaymentCardDetail(Convert.ToInt32(model.OrgMembershipPaymentId), model.PaymentGUID);

            var inputmodel = new RefundPaymentRequest();
            inputmodel.MaskedCreditCardNumber = data.MaskedCreditCardNumber;
            inputmodel.AuthorizationTransactionCode = data.AuthorizationTransactionCode;
            inputmodel.CaptureTransactionId = data.CaptureTransactionId;
            inputmodel.PaymentGUID = data.OrderGuid;
            //   inputmodel.AmountToRefund = data.TotalAmount;
            inputmodel.AmountToRefund = Convert.ToDecimal(model.Refund);

            var outputModel = new CommonResponseModel();
            if (data.TotalAmount >= (data.RefundedAmount ?? 0 + model.Refund))
            {
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(inputmodel)));

                var payment = _authorizeNetPaymentProcessorV2.Refund(inputmodel);
                if (payment.Success)
                {
                    var refundModel = new OrgMembershipPaymentRefundInput();
                    refundModel.PaymentGUID = data.OrderGuid;
                    refundModel.RefundedAmount = model.Refund;
                    _orgMembershipService.OrgMembershipPaymentRefund(ref refundModel);
                    if (refundModel.MsgType != "OK")
                    {
                        ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(refundModel)));

                    }
                    else
                    {
                        //send notification + email
                        var notificationModel = _orgMembershipService.GetDetailForOrgMembershipRefundNotification(refundModel.OrgMembershipPaymentId, refundModel.PaymentGUID);
                        notificationModel.AdminNotification = true;
                        _orgMembershipNotificationViewModelService.OrgMembershipRefundNotification(notificationModel);
                    }
                    outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = refundModel.MsgText } };
                }
                else
                {
                    outputModel.IsError = true;
                    outputModel.Message = new List<KeyValue>();
                    foreach (var error in payment.Errors)
                    {
                        outputModel.Message.Add(new KeyValue { Key = "", Value = error });
                    }
                }
            }
            else
            {
                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Refund amount is greater than paid amount" } };
            }

            return outputModel;
        }

        public CommonResponseModel OrgMembershipLookupByUser(int? userId = 0)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var _userId = user.UserId;

            if (userId > 0)
            {
                _userId = userId ?? 0;
            }
            try
            {
                var data = _orgMembershipService.OrgMembershipLookup(_userId);
                var returnmodel = new CommonResponseModel { Data = data, IsError = false, Message = null };
                return returnmodel;
            }
            catch (Exception ex)
            {
                var returnmodel = new CommonResponseModel { Data = null, IsError = true, Message = new List<KeyValue> { new KeyValue { Key = "", Value = ex.Message } } };
                return returnmodel;
            }
        }

        public CommonResponseModel GetOrgMemberDetail(GetOrgMemberDetailInputViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var input = new OrgMemberGetDetail_InputModel
            {
                OrganizationId = model.OrganizationId,
                UserId = model.UserId,
                OrgMembershipRegistrationId = model.OrgMembershipRegistrationId,
                RequestingUserId = user.UserId
            };
            var data = _orgMembershipService.GetOrgMemberDetail(input);
            var returnmodel = new CommonResponseModel { Data = data };
            return returnmodel;
        }

        public CommonResponseModel DeleteOrgMembership(int membershipRegistrationId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var input = new OrgMembershipRegistrationInputModel
            {
                ActionType = "DELETE",
                OrgMembershipRegistrationId = membershipRegistrationId,
                RequestingUserId = user.UserId,
                MsgText = "",
                MsgType = "",
                ReturnPrimaryID = ""
            };
            _orgMembershipService.UpdateOrgMembershipRegistration(ref input);
            var returnmodel = new CommonResponseModel();
            if (input.MsgType != "OK")
                returnmodel.IsError = true;
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = input.MsgText } };
            returnmodel.Data = input.ReturnPrimaryID;
            return returnmodel;
        }
        public CommonResponseModel SuspendOrgMembership(OrgMembershipSuspend_ViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var input = new OrgMembershipSuspend_InputModel
            {
               OrgMembershipRegistrationId = model.OrgMembershipRegistrationId,
               IsSuspended = model.IsSuspended ?? false,
                MsgText = "",
                MsgType = "",
            };
            _orgMembershipService.SuspendOrgMembershipRegistration(ref input);
            var returnmodel = new CommonResponseModel();
            if (input.MsgType != "OK")
                returnmodel.IsError = true;
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = input.MsgText } };
            return returnmodel;
        }

        public CommonResponseModel OrgMembershipCreditCardPayment(OrgMembershipPayment_InputViewModel model)
        {
            //  orgMembershipPaymentSuccessModel = new OrgMembershipPaymentSuccessModel();
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var userId = user.UserId;
            if (model.UserId.HasValue && model.UserId > 0)
            {
                userId = model.UserId ?? 0;
            }

            CardNumberModel cardNumberOutput = null;
            if (CommonHelper.NotNullGreaterThanZero(model.CardId))
            {
                var cardInput = new CardNumber_GetInput { UserId = userId, RequestingUserId = user.UserId, Id = model.CardId };
                cardNumberOutput = _billPaymentService.GetCardNumber(ref cardInput);
                if (cardNumberOutput == null || string.IsNullOrEmpty(cardNumberOutput.CardNumber))
                {
                    var returnModel = new CommonResponseModel { Message = new List<KeyValue>(), IsError = true };
                    returnModel.IsError = true;
                    returnModel.Message.Add(new KeyValue() { Key = "", Value = "Invalid Card Details" });
                    return returnModel;
                }
                model.BillingAddressId = cardNumberOutput.BillingAddressId;
            }
            else
            {
                model.CardType = CreditCardUtility.GetCardTypeFromNumber(model.CreditCardNumber).ToString();
            }
            var data = new OrgMembershipPayment_SpInputModel
            {
                CardType = cardNumberOutput == null ? model.CardType : cardNumberOutput.CardType,
                CardName = cardNumberOutput == null ? model.CardName : cardNumberOutput.CardName,
                MaskedCreditCardNumber = cardNumberOutput == null ? CreditCardUtility.GetMaskedCreditCardNumber(model.CreditCardNumber) : cardNumberOutput.MaskedCreditCardNumber,
                PaymentMethodSystemName = "CreditCard",
                CardNumber = cardNumberOutput == null ? EncryptionHelper.Encrypt(model.CreditCardNumber) : cardNumberOutput.CardNumber,
                CardCvv2 = cardNumberOutput == null ? EncryptionHelper.Encrypt(model.CardCvv2) : cardNumberOutput.CardCvv2,
                CardExpirationMonth = cardNumberOutput == null ? EncryptionHelper.Encrypt(model.CardExpirationMonth) : cardNumberOutput.CardExpirationMonth,
                CardExpirationYear = cardNumberOutput == null ? EncryptionHelper.Encrypt(model.CardExpirationYear) : cardNumberOutput.CardExpirationYear,
                PaidAmount = model.TotalAmount,
                PaidBy = userId,
                Remarks = model.Remarks,
                PaymentStatusId = (int)PaymentStatus.Pending,
                PaidDate = DateTime.UtcNow,
                BillingAddressId = model.BillingAddressId,
                OrgMembershipBillId = model.OrgMembershipBillId,
                PaymentGUID = string.Empty,
                ReturnPrimaryID = string.Empty,
                MsgText = string.Empty,
                MsgType = string.Empty
            };
            try
            {
                _orgMembershipService.OrgMembershipPaymentUpdate(ref data);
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
                var creditcarddetails = _orgMembershipService.OrgMembershipPaymentCardDetail(Convert.ToInt32(data.ReturnPrimaryID), data.PaymentGUID);
                if (creditcarddetails == null)
                {
                    return new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() } }, IsError = true };
                }

                var payment = _authorizeNetPaymentProcessorV2.ProcessPayment(creditcarddetails);
                if (payment.Success)
                {
                    data.OrgMembershipPaymentId = Convert.ToInt32(data.ReturnPrimaryID);
                    data.AuthorizationTransactionCode = payment.AuthorizationTransactionCode ?? payment.CaptureTransactionId;
                    data.PaymentStatusId = (int)PaymentStatus.Paid;
                    _orgMembershipService.OrgMembershipPaymentUpdate(ref data);

                    var notificationUser = _userManager.FindById(userId.ToString());

                    var notificationModel = new PaymentCommonEmailAndPushNotificationModel
                    {
                        FullName = notificationUser.FirstName + " " + notificationUser.LastName,
                        PaidDate = (data.PaidDate != null) ? Convert.ToDateTime(data.PaidDate).ToShortDateString() : "",
                        PaidAmount = CommonHelper.GetUsdAmount(creditcarddetails.TotalAmount),
                        UserId = notificationUser.UserId,
                        CardType = data.CardType,
                        Email = notificationUser.UserEmail,
                        ConfirmationCode = payment.AuthorizationTransactionCode ?? payment.CaptureTransactionId,
                        MaskedCreditCardNumber = data.MaskedCreditCardNumber,
                        Title = creditcarddetails.Title,
                        AdminNotification = true,
                        Parms = new ExpandoObject(),
                        OrgId = creditcarddetails.OrganizationId,
                        OrganizationName = creditcarddetails.OrganizationName
                    };
                    notificationModel.Parms.OrgMembershipName = creditcarddetails.Title;
                    _orgMembershipNotificationViewModelService.OrgMembershipPaymentSuccessNotification(notificationModel);
                    outputModel.Data = notificationModel;
                    if (cardNumberOutput == null && model.SaveCreditCard == true)
                    {
                        //  var currentYear = DateTime.Now.Year.ToString().Substring(0, 2);

                        var year = DateTime.Now.Year.ToString().Substring(0, 2) + model.CardExpirationYear;
                        var lastDay = DateTime.DaysInMonth(Convert.ToInt32(year), Convert.ToInt32(model.CardExpirationMonth));
                        var expireDate = new DateTime(Convert.ToInt32(year), Convert.ToInt32(model.CardExpirationMonth), lastDay);

                        var cardmodel = new CardNumber_UpdateInput
                        {
                            BillingAddressId = model.BillingAddressId,
                            CardCvv2 = data.CardCvv2,
                            CardExpirationMonth = data.CardExpirationMonth,
                            CardExpirationYear = data.CardExpirationYear,
                            MaskedCreditCardNumber = data.MaskedCreditCardNumber,
                            CardExpireDate = expireDate,
                            CardName = data.CardName,
                            CardNumber = data.CardNumber,
                            UserId = userId,
                            CardType = data.CardType,
                            ActionType = ""
                        };
                        _billPaymentService.CardNumberUpdate(ref cardmodel);
                    }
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
                //orgMembershipPaymentSuccessModel.ConfirmationNumber = "N/A";
                //orgMembershipPaymentSuccessModel.PaidAmount = "$0.00";
                //orgMembershipPaymentSuccessModel.MaskedCreditCardNumber = data.MaskedCreditCardNumber;
                //orgMembershipPaymentSuccessModel.PaymentStatus = ((PaymentStatus)data.PaymentStatusId).ToString();
                //orgMembershipPaymentSuccessModel.PaidDate = data.PaidDate;
            }
            return outputModel;
        }


        public CommonResponseModel OrgMembershipCreditCardPaymentPartial(OrgMembershipPartialPayment_InputViewModel model)
        {
            //  orgMembershipPaymentSuccessModel = new OrgMembershipPaymentSuccessModel();
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var userId = user.UserId;
            if (model.UserId.HasValue && model.UserId > 0)
            {
                userId = model.UserId ?? 0;
            }

            CardNumberModel cardNumberOutput = null;
            if (CommonHelper.NotNullGreaterThanZero(model.CardId))
            {
                var cardInput = new CardNumber_GetInput { UserId = userId, RequestingUserId = user.UserId, Id = model.CardId };
                cardNumberOutput = _billPaymentService.GetCardNumber(ref cardInput);
                if (cardNumberOutput == null || string.IsNullOrEmpty(cardNumberOutput.CardNumber))
                {
                    var returnModel = new CommonResponseModel { Message = new List<KeyValue>(), IsError = true };
                    returnModel.IsError = true;
                    returnModel.Message.Add(new KeyValue() { Key = "", Value = "Invalid Card Details" });
                    return returnModel;
                }
                model.BillingAddressId = cardNumberOutput.BillingAddressId;
            }
            else
            {
                model.CardType = CreditCardUtility.GetCardTypeFromNumber(model.CreditCardNumber).ToString();
            }
            var data = new OrgMembershipPaymentPartial_SpInputModel
            {
                CardType = cardNumberOutput == null ? model.CardType : cardNumberOutput.CardType,
                CardName = cardNumberOutput == null ? model.CardName : cardNumberOutput.CardName,
                MaskedCreditCardNumber = cardNumberOutput == null ? CreditCardUtility.GetMaskedCreditCardNumber(model.CreditCardNumber) : cardNumberOutput.MaskedCreditCardNumber,
                PaymentMethodSystemName = "CreditCard",
                CardNumber = cardNumberOutput == null ? EncryptionHelper.Encrypt(model.CreditCardNumber) : cardNumberOutput.CardNumber,
                CardCvv2 = cardNumberOutput == null ? EncryptionHelper.Encrypt(model.CardCvv2) : cardNumberOutput.CardCvv2,
                CardExpirationMonth = cardNumberOutput == null ? EncryptionHelper.Encrypt(model.CardExpirationMonth) : cardNumberOutput.CardExpirationMonth,
                CardExpirationYear = cardNumberOutput == null ? EncryptionHelper.Encrypt(model.CardExpirationYear) : cardNumberOutput.CardExpirationYear,
                BaseAmount = model.BaseAmount,
                // PaidAmount = model.TotalAmount,
                PaidAmount = model.PaidAmount,
                PaidBy = userId,
                Remarks = model.Remarks,
                PaymentStatusId = (int)PaymentStatus.Pending,
                PaidDate = DateTime.UtcNow,
                BillingAddressId = model.BillingAddressId,
                OrgMembershipBillId = model.OrgMembershipBillId,
                PaymentGUID = string.Empty,
                ReturnPrimaryID = string.Empty,
                MsgText = string.Empty,
                MsgType = string.Empty
            };
            try
            {
                _orgMembershipService.OrgMembershipPaymentPartialUpdate(ref data);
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
            if (model.PaidAmount > 0)
            {
                var creditcarddetails = _orgMembershipService.OrgMembershipPaymentCardDetail(Convert.ToInt32(data.ReturnPrimaryID), data.PaymentGUID);
                if (creditcarddetails == null)
                {
                    return new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() } }, IsError = true };
                }

                var payment = _authorizeNetPaymentProcessorV2.ProcessPayment(creditcarddetails);

                //if (payment.Success || CommonHelper.GetConfigSettingValue("AuthorizeNetUseSandbox") == "true") // to test locally forcefully payment

                if (payment.Success)
                {
                    data.OrgMembershipPaymentId = Convert.ToInt32(data.ReturnPrimaryID);
                    data.AuthorizationTransactionCode = payment.AuthorizationTransactionCode ?? payment.CaptureTransactionId;
                    data.PaymentStatusId = (int)PaymentStatus.Paid;
                    _orgMembershipService.OrgMembershipPaymentPartialUpdate(ref data);

                    var notificationUser = _userManager.FindById(userId.ToString());

                    var notificationModel = new PaymentCommonEmailAndPushNotificationModel
                    {
                        FullName = notificationUser.FirstName + " " + notificationUser.LastName,
                        PaidDate = (data.PaidDate != null) ? Convert.ToDateTime(data.PaidDate).ToShortDateString() : "",
                        PaidAmount = CommonHelper.GetUsdAmount(creditcarddetails.TotalAmount),
                        UserId = notificationUser.UserId,
                        CardType = data.CardType,
                        Email = notificationUser.UserEmail,
                        ConfirmationCode = payment.AuthorizationTransactionCode ?? payment.CaptureTransactionId,
                        MaskedCreditCardNumber = data.MaskedCreditCardNumber,
                        Title = creditcarddetails.Title,
                        AdminNotification = true,
                        Parms = new ExpandoObject(),
                        OrgId = creditcarddetails.OrganizationId,
                        OrganizationName = creditcarddetails.OrganizationName
                    };
                    notificationModel.Parms.OrgMembershipName = creditcarddetails.Title;
                    _orgMembershipNotificationViewModelService.OrgMembershipPaymentSuccessNotification(notificationModel);
                    outputModel.Data = notificationModel;
                    if (cardNumberOutput == null && model.SaveCreditCard == true)
                    {
                        //  var currentYear = DateTime.Now.Year.ToString().Substring(0, 2);

                        var year = DateTime.Now.Year.ToString().Substring(0, 2) + model.CardExpirationYear;
                        var lastDay = DateTime.DaysInMonth(Convert.ToInt32(year), Convert.ToInt32(model.CardExpirationMonth));
                        var expireDate = new DateTime(Convert.ToInt32(year), Convert.ToInt32(model.CardExpirationMonth), lastDay);

                        var cardmodel = new CardNumber_UpdateInput
                        {
                            BillingAddressId = model.BillingAddressId,
                            CardCvv2 = data.CardCvv2,
                            CardExpirationMonth = data.CardExpirationMonth,
                            CardExpirationYear = data.CardExpirationYear,
                            MaskedCreditCardNumber = data.MaskedCreditCardNumber,
                            CardExpireDate = expireDate,
                            CardName = data.CardName,
                            CardNumber = data.CardNumber,
                            UserId = userId,
                            CardType = data.CardType,
                            ActionType = ""
                        };
                        _billPaymentService.CardNumberUpdate(ref cardmodel);
                    }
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
                //orgMembershipPaymentSuccessModel.ConfirmationNumber = "N/A";
                //orgMembershipPaymentSuccessModel.PaidAmount = "$0.00";
                //orgMembershipPaymentSuccessModel.MaskedCreditCardNumber = data.MaskedCreditCardNumber;
                //orgMembershipPaymentSuccessModel.PaymentStatus = ((PaymentStatus)data.PaymentStatusId).ToString();
                //orgMembershipPaymentSuccessModel.PaidDate = data.PaidDate;
            }
            return outputModel;
        }


        public CommonResponseModel OrgMembershipUnverifiedPaymentCancel(int orgMembershipPaymentId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = new OrgMembershipUnverifiedBillCancelSPInputModel
            {
                OrgMembershipPaymentId = orgMembershipPaymentId,
                RequestingUserId = user.UserId,
                MsgText = "",
                MsgType = "",
            };
            try
            {
                _orgMembershipService.OrgMembershipUnverifiedAmtCancel(ref data);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                return new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() } }, IsError = true };
            }
            if (data.MsgType == "ERROR")
            {
                var returndata = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = data.MsgText } }, IsError = true };
                return returndata;
            }
            var outputModel = new CommonResponseModel { IsError = false, Message = new List<KeyValue> { new KeyValue { Key = "", Value = data.MsgText } } };
            return outputModel;
        }

        public CommonResponseModel OrgMembershipCashCheckPayment(OrgMembershipCashCheckPayment_InputViewModel model)
        {

            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = new OrgMembershipPayment_SpInputModel
            {
                PaymentMethodSystemName = "CashCheck",
                PaidAmount = model.TotalAmount,
                PaidBy = user.UserId,
                Remarks = model.Remarks,
                PaymentStatusId = (int)PaymentStatus.Pending,
                PaidDate = DateTime.UtcNow,
                OrgMembershipBillId = model.OrgMembershipBillId,
                PaymentGUID = string.Empty,
                ReturnPrimaryID = string.Empty,
                MsgText = string.Empty,
                MsgType = string.Empty
            };
            try
            {
                _orgMembershipService.OrgMembershipPaymentUpdate(ref data);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(data)));
                return new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() } }, IsError = true };
            }
            var returnmodel = new CommonResponseModel();
            if (data.MsgType != "OK")
                returnmodel.IsError = true;
            else
            {
                //To-do send Email & push notificaiton like event signup
                var dataMem = _orgMembershipService.OrgMembershipBillDetail(data.OrgMembershipBillId ?? 0, null, null);
                //_orgMembershipNotificationViewModelService.OrgMembershipCashCheckPaymentSuccessNotification(dataMem);

            }
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = data.MsgText } };
            returnmodel.Data = null;
            return returnmodel;
        }


        public CommonResponseModel OrgMembershipCashCheckPaymentV2(OrgMembershipCashCheckPaymentPartialViewModel model)
        {

            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = new OrgMembershipPaymentPartial_SpInputModel
            {
                PaymentMethodSystemName = "CashCheck",
                PaidAmount = model.PaidAmount,
                BaseAmount = model.BaseAmount,
                PaidBy = user.UserId,
                Remarks = model.Remarks,
                PaymentStatusId = (int)PaymentStatus.Pending,
                PaidDate = DateTime.UtcNow,
                OrgMembershipBillId = model.OrgMembershipBillId,
                PaymentGUID = string.Empty,
                ReturnPrimaryID = string.Empty,
                MsgText = string.Empty,
                MsgType = string.Empty
            };
            try
            {
                _orgMembershipService.OrgMembershipPaymentPartialUpdate(ref data);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(data)));
                return new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() } }, IsError = true };
            }
            var returnmodel = new CommonResponseModel();
            if (data.MsgType != "OK")
                returnmodel.IsError = true;
            else
            {
                //To-do send Email & push notificaiton like event signup
                var dataMem = _orgMembershipService.OrgMembershipBillDetail(data.OrgMembershipBillId ?? 0, null, Convert.ToInt32(data.ReturnPrimaryID));

                //var orgMembershipBillGetInputPartialModel = new OrgMembershipBillGetInputPartialModel()
                //{
                //    OrganizationId = model.OrgId ?? 0,
                //    RequestingUserId = user.UserId,
                //    GetFor = "paymenthistory",
                //    OrgMembershipBillId = data.OrgMembershipBillId,
                //    ShowAll = 1,
                //};

                //var returnModel = _orgMembershipService.OrgMembershipBillGet_Partial(orgMembershipBillGetInputPartialModel);
                //var dataMem = returnModel.OrgMembershipBill.FirstOrDefault();
                //_orgMembershipNotificationViewModelService.OrgMembershipCashCheckPaymentSuccessNotificationPartial(dataMem);

                _orgMembershipNotificationViewModelService.OrgMembershipCashCheckPaymentSuccessNotification(dataMem);
            }
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = data.MsgText } };
            returnmodel.Data = null;
            return returnmodel;
        }

        public CommonResponseModel OrgMembershipPaidDetailsGet(int orgMembershipBillId, string getFor = "")
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            try
            {
                var data = _orgMembershipService.OrgMembershipPaidDetailsGet(orgMembershipBillId, user.UserId, getFor);
                var returnmodel = new CommonResponseModel { Data = data };
                return returnmodel;
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                return new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() } }, IsError = true };
            }
        }


        public CommonResponseModel OrgMembershipBillGetCoach(OrgMembershipBillGetInputModelCoach model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var input = new OrgMembershipBillGetInputModel
            {
                OrganizationId = model.OrganizationId,
                RequestingUserId = user.UserId,
                OrgMemberShipFeeCategoryId = model.OrgMemberShipFeeCategoryId,
                BillState = model.BillState,
                ShowAll = model.ShowAll ?? 0,
                PageNumber = model.PageNumber,
                UserId = model.UserId,
                PageSize = model.PageSize,
                BillFromDate = model.BillFromDate,
                BillToDate = model.BillToDate,
                SearchText = model.SearchText,
            };
            var data = _orgMembershipService.OrgMembershipBillGet(input);
            var returnmodel = new CommonResponseModel { Data = data };
            return returnmodel;
        }

        public CommonResponseModel OrgMembershipBillGetCoachV2(OrgMembershipBillGetInputModelCoachPartial model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var input = new OrgMembershipBillGetInputPartialModel
            {
                OrganizationId = model.OrganizationId,
                RequestingUserId = user.UserId,
                OrgMemberShipFeeCategoryId = model.OrgMemberShipFeeCategoryId,
                GetFor = model.GetFor == null ? "" : model.GetFor,
                ShowAll = model.ShowAll ?? 0,
                PageNumber = model.PageNumber,
                UserId = model.UserId,
                PageSize = model.PageSize,
                BillFromDate = model.BillFromDate,
                BillToDate = model.BillToDate,
                SearchText = model.SearchText,
            };
            var data = _orgMembershipService.OrgMembershipBillGet_Partial(input);
            var returnmodel = new CommonResponseModel { Data = data };
            return returnmodel;
        }

        public CommonResponseModel CashCheckPaymentByCoach(CashChequePaymentByCoachModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = new OrgMembershipPayment_SpInputModel
            {
                CheckNumber = model.ChequeNumber,
                PaymentMethodSystemName = "CashCheck",
                PaidAmount = model.PendingAmount ?? 0,
                PaidBy = model.PlayerUserId,
                RequestingUserId = user.UserId,
                PaymentStatusId = (int)PaymentStatus.Pending,
                PaidDate = DateTime.UtcNow,
                OrgMembershipBillId = model.OrgMembershipBillId,
                PaymentGUID = string.Empty,
                ReturnPrimaryID = string.Empty,
                MsgText = string.Empty,
                MsgType = string.Empty
            };

            try
            {
                _orgMembershipService.OrgMembershipPaymentUpdate(ref data);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(data)));
                return new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() } }, IsError = true };
            }
            var returnmodel = new CommonResponseModel();


            if (data.MsgType != "OK")
                returnmodel.IsError = true;
            else
            {
                //To-do send Email & push notificaiton like event signup
                var dataMem = _orgMembershipService.OrgMembershipBillDetail(data.OrgMembershipBillId ?? 0, null, null);

                _orgMembershipNotificationViewModelService.OrgMembershipCashCheckPaymentByCoachSuccessNotification(dataMem);

            }

            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = data.MsgText } };
            returnmodel.Data = null;
            return returnmodel;
        }


        public CommonResponseModel CashCheckPaymentByCoachV2(CashChequePaymentByCoachModelV2 model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = new OrgMembershipPaymentPartial_SpInputModel
            {
                CheckNumber = model.ChequeNumber,
                OrgMembershipPaymentId = model.OrgMembershipPaymentId,
                PaymentMethodSystemName = "CashCheck",
                PaidAmount = model.PaidAmount ?? 0,
                BaseAmount = model.BaseAmount ?? 0,
                PaidBy = model.PlayerUserId,
                RequestingUserId = user.UserId,
                PaymentStatusId = (int)PaymentStatus.Paid,
                PaidDate = DateTime.UtcNow,
                OrgMembershipBillId = model.OrgMembershipBillId,
                PaymentGUID = string.Empty,
                ReturnPrimaryID = string.Empty,
                MsgText = string.Empty,
                MsgType = string.Empty
            };
            try
            {
                _orgMembershipService.OrgMembershipPaymentPartialUpdate(ref data);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(data)));
                return new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() } }, IsError = true };
            }
            var returnmodel = new CommonResponseModel();

            if (data.MsgType != "OK")
                returnmodel.IsError = true;
            else
            {
                //To-do send Email & push notificaiton like event signup
                var dataMem = _orgMembershipService.OrgMembershipBillDetail(data.OrgMembershipBillId ?? 0, null, Convert.ToInt32(data.ReturnPrimaryID));
                _orgMembershipNotificationViewModelService.OrgMembershipCashCheckPaymentByCoachSuccessNotification(dataMem);
            }
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = data.MsgText } };
            returnmodel.Data = null;
            return returnmodel;
        }

        //public CommonResponseModel CashCheckPaymentEmailNotifyTempCoachV2(int orgMembershipPaymentId, int orgMembershipBillId)
        //{
        //    try
        //    {
        //        //To-do send Email & push notificaiton like event signup
        //        var dataMem = _orgMembershipService.OrgMembershipBillDetail(orgMembershipBillId, null, orgMembershipPaymentId);
        //        _orgMembershipNotificationViewModelService.OrgMembershipCashCheckPaymentByCoachSuccessNotificationEmailCustom(dataMem);
        //        return new CommonResponseModel();
        //    }catch(Exception ex)
        //    {
        //        throw ex;
        //    }
        //}

        public CommonResponseModel OrgMembershipBillGetPlayer(OrgMembershipBillGetInputModelPlayer model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var userId = user.UserId;

            if (model.UserId.HasValue && model.UserId > 0)
            {
                userId = model.UserId ?? 0;
            }
            var input = new OrgMembershipBillGetInputModel
            {
                RequestingUserId = user.UserId,
                UserId = userId,
                BillState = model.BillState,
                OrganizationId = model.OrgId,
                ShowAll = model.ShowAll ?? 0,
                PageNumber = model.PageNumber,
                PageSize = model.PageSize
            };
            var data = _orgMembershipService.OrgMembershipBillGet(input);
            var returnmodel = new CommonResponseModel { Data = data };
            return returnmodel;
        }

        public CommonResponseModel OrgMembershipBillGetPlayerV2(OrgMembershipBillGetInputModelPlayer_Partial model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var userId = user.UserId;

            if (model.UserId.HasValue && model.UserId > 0)
            {
                userId = model.UserId ?? 0;
            }
            var input = new OrgMembershipBillGetInputPartialModel
            {
                RequestingUserId = user.UserId,
                UserId = userId,
                GetFor = model.GetFor == null ? "" : model.GetFor,
                OrganizationId = model.OrgId,
                ShowAll = model.ShowAll ?? 0,
                PageNumber = model.PageNumber,
                PageSize = model.PageSize
            };
            var data = _orgMembershipService.OrgMembershipBillGet_Partial(input);
            var returnmodel = new CommonResponseModel { Data = data };
            return returnmodel;
        }

        public CommonResponseModel OrgMemberShipCancel(OrgMemberShipCancelInputViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var userId = user.UserId;
            if (model.UserId.HasValue && model.UserId > 0)
            {
                userId = model.UserId ?? 0;
            }

            var input = new OrgMemberShipCancelInputModel
            {

                OrgMembershipRegistrationId = model.OrgMembershipRegistrationId,
                RequestingUserId = user.UserId,
                DiscontinueFrom = model.DiscontinueFrom,
                IsDelete = false,
                MsgText = "",
                MsgType = ""

            };
            var inputMembership = new OrgMemberGetDetail_InputModel
            {
                UserId = userId,
                OrgMembershipRegistrationId = model.OrgMembershipRegistrationId,
                RequestingUserId = user.UserId
            };
            var data = _orgMembershipService.GetOrgMemberDetail(inputMembership);

            _orgMembershipService.OrgMemberShipCancel(ref input);
            var returnmodel = new CommonResponseModel();
            if (input.MsgType != "OK")
                returnmodel.IsError = true;
            else
            {
                if (data != null)
                {
                    data.CancelFrom = model.DiscontinueFrom;

                    //var notificationModel = new CommonEmailAndPushNotificationModel { Parms = new ExpandoObject() };
                    //notificationModel.Parms.FullName = data.UserFullName;
                    //notificationModel.Parms.OrgMembershipName = data.MembershipTypeName;
                    //notificationModel.Parms.Date = Convert.ToDateTime(model.DiscontinueFrom).ToShortDateString();
                    //notificationModel.OrgId = data.OrganizationId;
                    //notificationModel.Parms.OrgName = data.OrganizationName;
                    //if (data.UserId == user.UserId)
                    //{
                    //    notificationModel.AdminNotification = true;
                    //}
                    //notificationModel.Users = new List<UserListWithId>
                    //{
                    //    new UserListWithId {UserId = data.UserId, Email = data.UserEmail, FullName = data.UserFullName}
                    //};
                    // _orgMembershipNotificationViewModelService.OrgMemberShipCancel(notificationModel);

                    _orgMembershipNotificationViewModelService.OrgMemberShipCancel(data);
                }
            }
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = input.MsgText } };
            return returnmodel;
        }

        public CommonResponseModel OrgMemberShipUpdateInvoiceDate(OrgMemberShipInvoiceDateUpdateInputViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var userId = user.UserId;

            var input = new OrgMemberShipInvoiceDateUpdateInputModel
            {

                OrgMembershipRegistrationId = model.OrgMembershipRegistrationId,
                GenerateNextBillOn = model.GenerateNextBillOn,
                RequestingUserId = user.UserId,
                MsgText = "",
                MsgType = ""

            };

            _orgMembershipService.OrgMemberShipUpdateInvoiceDate(ref input);
            var returnmodel = new CommonResponseModel();
            if (input.MsgType != "OK")
                returnmodel.IsError = true;
           
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = input.MsgText } };
            return returnmodel;
        }



        public CommonResponseModel OrgMemberShipResume(int orgMembershipRegistrationId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var userId = user.UserId;

            var input = new OrgMemberShipResumeInputModel
            {
                OrgMembershipRegistrationId = orgMembershipRegistrationId,
                RequestingUserId = userId,
                MsgText = "",
                MsgType = ""
            };
            _orgMembershipService.OrgMemberShipResume(ref input);
            var returnmodel = new CommonResponseModel();
            if (input.MsgType != "OK")
            {
                returnmodel.IsError = true;
            }
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = input.MsgText } };
            return returnmodel;
        }

        public CommonResponseModel PlayerOrgMembershipList(int userId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var rootURL = CommonHelper.GetApiRootUrl();
            var data = _orgMembershipService.PlayerOrgMembershipList(userId, user.UserId, rootURL);
            var returnmodel = new CommonResponseModel { Data = data };
            return returnmodel;
        }

        public CommonResponseModel PendingBillPaymentProcess(PendingMembershipPaymentProcessModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var errorPaymentlist = new List<KeyValue>();
            var anySuccessPayment = false;
            try
            {
                foreach (var item in model.OrgMembershipBillIds.Distinct())
                {
                    // LogWriter.WriteLogToFile("OrgMembershipBillAutoCaptureAndDueNotify_Error.txt", "Error Id" + item + " test:" );
                    #region AutoPaymentandNotificaiton
                    //var data = _orgMembershipService.OrgMembershipBillDetail(item, null);

                    var orgMembershipBillGetInputPartialModel = new OrgMembershipBillGetInputPartialModel()
                    {
                        OrganizationId = model.OrganizationId,
                        RequestingUserId = user.UserId,
                        GetFor = "pending",
                        OrgMembershipBillId = item,
                        ShowAll = 1,
                    };

                    var returnModel = _orgMembershipService.OrgMembershipBillGet_Partial(orgMembershipBillGetInputPartialModel);

                    var data = returnModel.OrgMembershipBill.FirstOrDefault();


                    if (data != null)
                    {
                        var input = new CardNumber_GetInput { UserId = data.UserId ?? 0, IsSystemRequest = true };

                        if (data.BillDueAmount > 0)
                        {
                            var totalamount = data.BillDueAmount;
                            if (data.TCandCCPaidByPlayer == true)
                            {
                                totalamount = totalamount + data.CreditCardFeeForDueAmt + data.TransactionFeeForDueAmt;
                            }

                            var currentCard = _billPaymentService.GetCardNumber(ref input);
                            if (currentCard != null)
                            {
                                //var orgMembershipPayment = new OrgMembershipPayment_SpInputModel
                                //{
                                //    CardType = currentCard.CardType,
                                //    CardName = currentCard.CardName,
                                //    MaskedCreditCardNumber = currentCard.MaskedCreditCardNumber,
                                //    PaymentMethodSystemName = "CreditCard",
                                //    CardNumber = currentCard.CardNumber,
                                //    CardCvv2 = currentCard.CardCvv2,
                                //    CardExpirationMonth = currentCard.CardExpirationMonth,
                                //    CardExpirationYear = currentCard.CardExpirationYear,
                                //    // PaidAmount = data.BillTotalAmt,
                                //    PaidAmount = totalamount,
                                //    PaidBy = data.UserId,
                                //    Remarks = "",
                                //    PaymentStatusId = (int)PaymentStatus.Pending,
                                //    PaidDate = DateTime.UtcNow,
                                //    BillingAddressId = currentCard.BillingAddressId,
                                //    OrgMembershipBillId = data.OrgMembershipBillId,
                                //    PaymentGUID = string.Empty,
                                //    ReturnPrimaryID = string.Empty,
                                //    MsgText = string.Empty,
                                //    MsgType = string.Empty
                                //};

                                var orgMembershipPayment = new OrgMembershipPaymentPartial_SpInputModel
                                {
                                    CardType = currentCard.CardType,
                                    CardName = currentCard.CardName,
                                    MaskedCreditCardNumber = currentCard.MaskedCreditCardNumber,
                                    PaymentMethodSystemName = "CreditCard",
                                    CardNumber = currentCard.CardNumber,
                                    CardCvv2 = currentCard.CardCvv2,
                                    CardExpirationMonth = currentCard.CardExpirationMonth,
                                    CardExpirationYear = currentCard.CardExpirationYear,
                                    // PaidAmount = data.BillTotalAmt,
                                    PaidAmount = totalamount,
                                    BaseAmount = data.BillDueAmount,
                                    PaidBy = data.UserId,
                                    Remarks = "",
                                    PaymentStatusId = (int)PaymentStatus.Pending,
                                    PaidDate = DateTime.UtcNow,
                                    BillingAddressId = currentCard.BillingAddressId,
                                    OrgMembershipBillId = data.OrgMembershipBillId,
                                    PaymentGUID = string.Empty,
                                    ReturnPrimaryID = string.Empty,
                                    MsgText = string.Empty,
                                    MsgType = string.Empty
                                };
                                try
                                {
                                    //_orgMembershipService.OrgMembershipPaymentUpdate(ref orgMembershipPayment);
                                    _orgMembershipService.OrgMembershipPaymentPartialUpdate(ref orgMembershipPayment);
                                }
                                catch (Exception ex)
                                {
                                    LogWriter.WriteLogToFile("OrgMembershipBillAutoCaptureAndDueNotify_Error.txt", "Error Id" + item + " OrgMembershipPaymentUpdateError:" + ex.Message + ex.StackTrace);
                                    continue;
                                }
                                if (orgMembershipPayment.MsgType == "ERROR")
                                {
                                    LogWriter.WriteLogToFile("OrgMembershipBillAutoCaptureAndDueNotify_Error.txt", "Error Id" + item + " OrgMembershipPaymentUpdateError:" + orgMembershipPayment.MsgText);
                                    continue;
                                }
                                if (orgMembershipPayment.PaidAmount > 0)
                                {
                                    var creditcarddetails = _orgMembershipService.OrgMembershipPaymentCardDetail(Convert.ToInt32(orgMembershipPayment.ReturnPrimaryID), orgMembershipPayment.PaymentGUID);
                                    if (creditcarddetails == null)
                                    {
                                        LogWriter.WriteLogToFile("OrgMembershipBillAutoCaptureAndDueNotify_Error.txt", "Error Id" + item + " OrgMembershipPaymentUpdateError:creditcarddetails == null" + orgMembershipPayment.MsgText);
                                        continue;
                                    }
                                    var payment = _authorizeNetPaymentProcessorV2.ProcessPayment(creditcarddetails);

                                    if (payment.Success)
                                    {
                                        anySuccessPayment = true;
                                        orgMembershipPayment.OrgMembershipPaymentId = Convert.ToInt32(orgMembershipPayment.ReturnPrimaryID);
                                        orgMembershipPayment.AuthorizationTransactionCode = payment.AuthorizationTransactionCode ?? payment.CaptureTransactionId;
                                        orgMembershipPayment.AuthorizationTransactionId = payment.AuthorizationTransactionId;
                                        orgMembershipPayment.PaymentStatusId = (int)PaymentStatus.Paid;
                                        // _orgMembershipService.OrgMembershipPaymentUpdate(ref orgMembershipPayment);
                                        _orgMembershipService.OrgMembershipPaymentPartialUpdate(ref orgMembershipPayment);
                                        var notificationModel = new PaymentCommonEmailAndPushNotificationModel
                                        {
                                            FullName = data.PlayerName,
                                            PaidDate = (orgMembershipPayment.PaidDate != null) ? Convert.ToDateTime(orgMembershipPayment.PaidDate).ToShortDateString() : "",
                                            PaidAmount = creditcarddetails.TotalAmount.ToString(),
                                            UserId = data.UserId ?? 0,
                                            Email = data.PlayerEmail,
                                            ConfirmationCode = payment.AuthorizationTransactionCode ?? payment.CaptureTransactionId,
                                            MaskedCreditCardNumber = currentCard.MaskedCreditCardNumber,
                                            Title = creditcarddetails.Title,
                                            AdminNotification = true,
                                            Parms = new ExpandoObject(),
                                            OrgId = creditcarddetails.OrganizationId,
                                            CardType = currentCard.CardType,
                                            OrganizationName = creditcarddetails.OrganizationName
                                        };
                                        notificationModel.Parms.OrgMembershipName = creditcarddetails.Title;
                                        _orgMembershipNotificationViewModelService.OrgMembershipPaymentSuccessNotification(notificationModel);
                                    }
                                    else
                                    {
                                        var errortxt = "Payment Error!";
                                        if (payment.Errors != null && payment.Errors.Any())
                                            errortxt = string.Join(",", payment.Errors.ToArray());
                                        try
                                        {
                                            _orgMembershipService.OrgMembershipPaymentErrorLog(Convert.ToInt32(orgMembershipPayment.ReturnPrimaryID), errortxt, user.UserId);
                                        }
                                        catch (Exception ex)
                                        {
                                            LogWriter.WriteLogToFile("OrgMembershipBillAutoCaptureAndDueNotify_Error.txt", "Error Id" + item + " Message:" + ex.InnerException.Message.ToString());
                                        }

                                        errorPaymentlist.Add(new KeyValue { Key = data.PlayerName, Value = errortxt });
                                        LogWriter.WriteLogToFile("OrgMembershipBillAutoCaptureAndDueNotify_Error.txt", "Error Id" + item + " Message:" + String.Join(", ", payment.Errors.ToArray()));
                                        _orgMembershipNotificationViewModelService.OrgMembershipBillPaymentFailedNotify(data);
                                        _orgMembershipService.OrgMembershipBillNotifyUpdate(item, true);
                                    }
                                }
                                //else
                                //{
                                //    //LogWriter.WriteLogToFile("OrgMembershipBillAutoCaptureAndDueNotify_Error.txt", "Error Id" + item + " orgMembershipPayment.PaidAmount:" + orgMembershipPayment.PaidAmount);
                                //}
                            }
                            else
                            {
                                LogWriter.WriteLogToFile("OrgMembershipBillAutoCaptureAndDueNotify_Error.txt", "Error Id" + item + " MsgText:" + "cardNumber not found in getdetail but in list");
                            }
                        }

                    }
                    else
                    {
                        LogWriter.WriteLogToFile("OrgMembershipBillAutoCaptureAndDueNotify_Error.txt", "Error Id" + item + " MsgText:" + "Membership not found in getdetail but in list");

                    }
                    #endregion
                }
            }
            catch (Exception ex)
            {
                var innerException = ex.InnerException;

                LogWriter.WriteLogToFile("OrgMembershipBillAutoCaptureAndDueNotify_Error.txt", "Error Id" + ex.InnerException);
                LogWriter.WriteLogToFile("OrgMembershipBillAutoCaptureAndDueNotify_Error.txt", "Error Id" + ex.Message);

                var returnmodel = new CommonResponseModel { };
                returnmodel.IsError = true;
                returnmodel.IsPartialError = anySuccessPayment;
                returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() } };
                if (errorPaymentlist.Any())
                {
                    returnmodel.Message.AddRange(errorPaymentlist);
                }
                return returnmodel;
            }
            var responseModel = new CommonResponseModel();
            if (anySuccessPayment && (errorPaymentlist != null && errorPaymentlist.Any()))
            {
                responseModel.IsPartialError = true;
                responseModel.MsgCode = "IsPartialSuccess";
                responseModel.Message = new List<KeyValue>();
                responseModel.Message.AddRange(errorPaymentlist);
            }
            else if (anySuccessPayment == false && (errorPaymentlist != null && errorPaymentlist.Any()))
            {
                responseModel.IsError = true;
                responseModel.IsPartialError = true;
                responseModel.Message = new List<KeyValue>();
                responseModel.Message.AddRange(errorPaymentlist);
            }
            else if (anySuccessPayment != true)
            {
                if (model.OrgMembershipBillIds.Count() == 1)
                {
                    //var data = _orgMembershipService.OrgMembershipBillDetail(model.OrgMembershipBillIds[0], null);

                    var orgMembershipBillGetInputPartialModel = new OrgMembershipBillGetInputPartialModel()
                    {
                        OrganizationId = model.OrganizationId,
                        RequestingUserId = user.UserId,
                        GetFor = "pending",
                        OrgMembershipBillId = model.OrgMembershipBillIds[0],
                        ShowAll = 1,
                    };
                    var returnModel = _orgMembershipService.OrgMembershipBillGet_Partial(orgMembershipBillGetInputPartialModel);
                    var data = returnModel.OrgMembershipBill.FirstOrDefault();

                    if (data.BillDueAmount == 0)
                    {
                        responseModel.IsError = true;
                        responseModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Bill amount should not be $0.00" } };
                    }
                    else
                    {
                        responseModel.IsError = true;
                        responseModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "" } };

                    }

                }
                else
                {
                    var allZeroSelect = 0;
                    foreach (var item in model.OrgMembershipBillIds.Distinct())
                    {
                        //var data = _orgMembershipService.OrgMembershipBillDetail(item, null);
                        var orgMembershipBillGetInputPartialModel = new OrgMembershipBillGetInputPartialModel()
                        {
                            OrganizationId = model.OrganizationId,
                            RequestingUserId = user.UserId,
                            GetFor = "pending",
                            OrgMembershipBillId = item,
                            ShowAll = 1,
                        };
                        var returnModel = _orgMembershipService.OrgMembershipBillGet_Partial(orgMembershipBillGetInputPartialModel);
                        var data = returnModel.OrgMembershipBill.FirstOrDefault();

                        if (data.BillDueAmount == 0)
                        {
                            allZeroSelect = 1;
                        }
                        else
                        {
                            allZeroSelect = 0;
                        }
                    }

                    if (allZeroSelect == 1)
                    {
                        responseModel.IsError = true;
                        responseModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Bill amount should not be $0.00" } };
                    }
                }

            }
            return responseModel;
        }



        public CommonResponseModel PendingBillPaymentProcess_CashCheck(PendingMembershipPaymentProcessModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var errorPaymentlist = new List<KeyValue>();
            var anySuccessPayment = false;
            try
            {
                foreach (var item in model.OrgMembershipBillIds.Distinct())
                {
                    // LogWriter.WriteLogToFile("OrgMembershipBillAutoCaptureAndDueNotify_Error.txt", "Error Id" + item + " test:" );
                    #region AutoPaymentandNotificaiton
                    //var data = _orgMembershipService.OrgMembershipBillDetail(item, null);

                    var orgMembershipBillGetInputPartialModel = new OrgMembershipBillGetInputPartialModel()
                    {
                        OrganizationId = model.OrganizationId,
                        RequestingUserId = user.UserId,
                        GetFor = "pending",
                        OrgMembershipBillId = item,
                        ShowAll = 1,
                    };

                    var returnModel = _orgMembershipService.OrgMembershipBillGet_Partial(orgMembershipBillGetInputPartialModel);

                    var data = returnModel.OrgMembershipBill.FirstOrDefault();


                    if (data != null)
                    {
                        if (data.BillDueAmount > 0)
                        {
                            //var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
                            //var data = new OrgMembershipPaymentPartial_SpInputModel
                            //{
                            //    CheckNumber = model.ChequeNumber,
                            //    OrgMembershipPaymentId = model.OrgMembershipPaymentId,
                            //    PaymentMethodSystemName = "CashCheck",
                            //    PaidAmount = model.PaidAmount ?? 0,
                            //    BaseAmount = model.BaseAmount ?? 0,
                            //    PaidBy = model.PlayerUserId,
                            //    RequestingUserId = user.UserId,
                            //    PaymentStatusId = (int)PaymentStatus.Paid,
                            //    PaidDate = DateTime.UtcNow,
                            //    OrgMembershipBillId = model.OrgMembershipBillId,
                            //    PaymentGUID = string.Empty,
                            //    ReturnPrimaryID = string.Empty,
                            //    MsgText = string.Empty,
                            //    MsgType = string.Empty
                            //};
                            //try
                            //{
                            //    _orgMembershipService.OrgMembershipPaymentPartialUpdate(ref data);
                            //}
                            //catch (Exception ex)
                            //{
                            //    ErrorSignal.FromCurrentContext().Raise(ex);
                            //    ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(data)));
                            //    return new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() } }, IsError = true };
                            //}
                            //var returnmodel = new CommonResponseModel();

                            //if (data.MsgType != "OK")
                            //    returnmodel.IsError = true;
                            //else
                            //{
                            //    //To-do send Email & push notificaiton like event signup
                            //    var dataMem = _orgMembershipService.OrgMembershipBillDetail(data.OrgMembershipBillId ?? 0, null, Convert.ToInt32(data.ReturnPrimaryID));
                            //    _orgMembershipNotificationViewModelService.OrgMembershipCashCheckPaymentByCoachSuccessNotification(dataMem);
                            //}
                            //returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = data.MsgText } };
                            //returnmodel.Data = null;
                            //return returnmodel;

                            var orgMembershipPayment = new OrgMembershipPaymentPartial_SpInputModel
                            {
                                CardType = null,
                                CardName = null,
                                MaskedCreditCardNumber = null,
                                PaymentMethodSystemName = "CashCheck",
                                CardNumber = null,
                                CardCvv2 = null,
                                CardExpirationMonth = null,
                                CardExpirationYear = null,
                                PaidAmount = data.BillDueAmount,
                                BaseAmount = data.BillDueAmount,
                                PaidBy = data.UserId,
                                Remarks = null,
                                PaymentStatusId = (int)PaymentStatus.Paid,
                                PaidDate = DateTime.UtcNow,
                                BillingAddressId = null,
                                OrgMembershipBillId = data.OrgMembershipBillId,
                                PaymentGUID = string.Empty,
                                ReturnPrimaryID = string.Empty,
                                MsgText = string.Empty,
                                MsgType = string.Empty
                            };
                            try
                            {
                                _orgMembershipService.OrgMembershipPaymentPartialUpdate(ref orgMembershipPayment);
                            }
                            catch (Exception ex)
                            {
                                LogWriter.WriteLogToFile("OrgMembershipBillAutoCaptureAndDueNotify_Error.txt", "Error Id" + item + " OrgMembershipPaymentUpdateError:" + ex.Message + ex.StackTrace);
                                continue;
                            }
                            if (orgMembershipPayment.MsgType == "ERROR")
                            {
                                LogWriter.WriteLogToFile("OrgMembershipBillAutoCaptureAndDueNotify_Error.txt", "Error Id" + item + " OrgMembershipPaymentUpdateError:" + orgMembershipPayment.MsgText);
                                continue;
                            }
                            if (orgMembershipPayment.PaidAmount > 0)
                            {
                                if (orgMembershipPayment.MsgType != "OK")
                                {
                                    errorPaymentlist = new List<KeyValue> { new KeyValue { Key = "", Value = orgMembershipPayment.MsgText } };
                                }
                                else
                                {
                                    anySuccessPayment = true;
                                    //To-do send Email & push notificaiton like event signup
                                    var dataMem = _orgMembershipService.OrgMembershipBillDetail(data.OrgMembershipBillId ?? 0, null, Convert.ToInt32(orgMembershipPayment.ReturnPrimaryID));
                                    _orgMembershipNotificationViewModelService.OrgMembershipCashCheckPaymentByCoachSuccessNotification(dataMem);
                                }
                            }
                        }
                    }
                    else
                    {
                        LogWriter.WriteLogToFile("OrgMembershipBillAutoCaptureAndDueNotify_Error.txt", "Error Id" + item + " MsgText:" + "Membership not found in getdetail but in list");

                    }
                    #endregion
                }
            }
            catch (Exception ex)
            {
                var innerException = ex.InnerException;

                LogWriter.WriteLogToFile("OrgMembershipBillAutoCaptureAndDueNotify_Error.txt", "Error Id" + ex.InnerException);
                LogWriter.WriteLogToFile("OrgMembershipBillAutoCaptureAndDueNotify_Error.txt", "Error Id" + ex.Message);

                var returnmodel = new CommonResponseModel { };
                returnmodel.IsError = true;
                returnmodel.IsPartialError = anySuccessPayment;
                returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() } };
                if (errorPaymentlist.Any())
                {
                    returnmodel.Message.AddRange(errorPaymentlist);
                }
                return returnmodel;
            }
            var responseModel = new CommonResponseModel();
            if (anySuccessPayment && (errorPaymentlist != null && errorPaymentlist.Any()))
            {
                responseModel.IsPartialError = true;
                responseModel.MsgCode = "IsPartialSuccess";
                responseModel.Message = new List<KeyValue>();
                responseModel.Message.AddRange(errorPaymentlist);
            }
            else if (anySuccessPayment == false && (errorPaymentlist != null && errorPaymentlist.Any()))
            {
                responseModel.IsError = true;
                responseModel.IsPartialError = true;
                responseModel.Message = new List<KeyValue>();
                responseModel.Message.AddRange(errorPaymentlist);
            }
            else if (anySuccessPayment != true)
            {
                if (model.OrgMembershipBillIds.Count() == 1)
                {
                    //var data = _orgMembershipService.OrgMembershipBillDetail(model.OrgMembershipBillIds[0], null);

                    var orgMembershipBillGetInputPartialModel = new OrgMembershipBillGetInputPartialModel()
                    {
                        OrganizationId = model.OrganizationId,
                        RequestingUserId = user.UserId,
                        GetFor = "pending",
                        OrgMembershipBillId = model.OrgMembershipBillIds[0],
                        ShowAll = 1,
                    };
                    var returnModel = _orgMembershipService.OrgMembershipBillGet_Partial(orgMembershipBillGetInputPartialModel);
                    var data = returnModel.OrgMembershipBill.FirstOrDefault();

                    if (data.BillDueAmount == 0)
                    {
                        responseModel.IsError = true;
                        responseModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Bill amount should not be $0.00" } };
                    }
                    else
                    {
                        responseModel.IsError = true;
                        responseModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "" } };
                    }
                }
                else
                {
                    var allZeroSelect = 0;
                    foreach (var item in model.OrgMembershipBillIds.Distinct())
                    {
                        //var data = _orgMembershipService.OrgMembershipBillDetail(item, null);
                        var orgMembershipBillGetInputPartialModel = new OrgMembershipBillGetInputPartialModel()
                        {
                            OrganizationId = model.OrganizationId,
                            RequestingUserId = user.UserId,
                            GetFor = "pending",
                            OrgMembershipBillId = item,
                            ShowAll = 1,
                        };
                        var returnModel = _orgMembershipService.OrgMembershipBillGet_Partial(orgMembershipBillGetInputPartialModel);
                        var data = returnModel.OrgMembershipBill.FirstOrDefault();

                        if (data.BillDueAmount == 0)
                        {
                            allZeroSelect = 1;
                        }
                        else
                        {
                            allZeroSelect = 0;
                        }
                    }

                    if (allZeroSelect == 1)
                    {
                        responseModel.IsError = true;
                        responseModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Bill amount should not be $0.00" } };
                    }
                }
            }
            return responseModel;
        }

        public CommonResponseModel DeleteMembershipBills(int billId)
        {
            var returnModel = new CommonResponseModel();
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

            var inputSpModel = new OrgMembershipBillDelete_SpInputModel()
            {
                OrgMembershipBillId = billId,
                RequestingUserId = user.UserId,
                MsgText = "",
                MsgType = ""
            };
            _orgMembershipService.OrgMembershipBillDelete(ref inputSpModel);
            if (inputSpModel.MsgType != "OK")
            {
                returnModel.IsError = true;
                returnModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = inputSpModel.MsgText } };
            }
            return returnModel;
        }

        public CommonResponseModel UpdateMembershipBills(OrgMembershipBillUpdateModel model)
        {
            var returnModel = new CommonResponseModel();
            var userId = CommonHelper.ReqUserId();

            var inputSpModel = new OrgMembershipBillUpdate_SpInputModel()
            {
                OrgMembershipBillId = model.OrgMembershipBillId,
                DiscountAmt = model.DiscountAmt,
                OrganizationId = model.OrganizationId ?? 0,
                RequestingUserId = userId,
                Remarks = model.Remarks,
                MsgText = "",
                MsgType = ""
            };
            _orgMembershipService.OrgMembershipBillUpdate(ref inputSpModel);
            if (inputSpModel.MsgType == "OK")
            {
                try
                {
                    // here send message ..                          
                    //To-do send Email & push notificaiton like event signup
                    var dataMem = _orgMembershipService.OrgMembershipBillDetail(model.OrgMembershipBillId ?? 0, null, null);
                    _orgMembershipNotificationViewModelService.OrgMembershipBillUpdateNotification(dataMem, userId);
                }
                catch (Exception ex)
                {

                }

            }
            if (inputSpModel.MsgType != "OK")
            {
                returnModel.IsError = true;
                returnModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = inputSpModel.MsgText } };
            }
            return returnModel;
        }

        public CommonResponseModel OrgMembershipPaymentSettingUpdate(OrgMembershipPaymentSettingUpdateModel model)
        {
            var reqUserId = CommonHelper.ReqUserId();
            var data = new OrgMembershipPaymentSettingUpdate_SpInputModel
            {
                RequestingUserId = reqUserId,
                EnableAutoPayment = model.EnableAutoPayment,
                OrganizationId = model.OrganizationId,
                EnableMultipleMembership = model.EnableMultipleMembership
            };

            var output = _orgMembershipService.OrgMembershipPaymentSettingUpdate(data);

            var returnmodel = new CommonResponseModel();
            if (output.MsgType != "OK")
                returnmodel.IsError = true;

            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = output.MsgText } };
            returnmodel.Data = null;
            return returnmodel;
        }

        public CommonResponseModel OrgMembershipPaymentSettingGet(OrgMembershipPaymentSettingGetModel model)
        {
            var reqUserId = CommonHelper.ReqUserId();
            var data = new OrgMembershipPaymentSettingGet_SpInputModel
            {
                RequestingUserId = reqUserId,
                OrganizationId = model.OrganizationId
            };

            var output = _orgMembershipService.OrgMembershipPaymentSettingUpdate(data);
            var outputModel = new CommonResponseModel();
            outputModel.Data = output;
            return outputModel;
        }

        public CommonResponseModel OrgMembershipManualBillCreate(OrgMembershipBGManualViewModel model)
        {
            var reqUserId = CommonHelper.ReqUserId();
            var data = new OrgMembershipBGManualInputModel
            {
                RequestingUserId = reqUserId,
                BillAmount = model.BillAmount,
                FromDate = Convert.ToDateTime(model.FromDate),
                ToDate = Convert.ToDateTime(model.ToDate),
                OrgMembershipRegistrationId = model.OrgMembershipRegistrationId,
                Remarks = model.Remarks
            };

            var output = _orgMembershipService.OrgMembershipManualBillGenerate(data);
            if (output.MsgType != "OK")
            {
                var returnModel = new CommonResponseModel();
                returnModel.IsError = true;
                returnModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = output.MsgText } };
                return returnModel;
            }
            try
            {
                var notificationModel = new OrgMembershipManualBillGeneratedNotificationModel();
                //var newMember = input.UserIds.Split(',').Select(x => int.Parse(x));
                //notificationModel.Receivers = newMember.ToList();
                notificationModel.BillFromDate = Convert.ToDateTime(model.FromDate);
                notificationModel.BillToDate = Convert.ToDateTime(model.ToDate);
                notificationModel.Receivers = new List<int>();
                notificationModel.Receivers.Add(model.UserId);
                notificationModel.UserId = model.UserId;
                notificationModel.OrgMemberShipName = model.OrgMemberShipName;
                if (data != null)
                {
                    _orgMembershipNotificationViewModelService.OrgMembershipBillGeneratedNotification(notificationModel);
                }
            }
            catch (Exception)
            {
            }
            var outputModel = new CommonResponseModel();
            outputModel.Data = output;
            return outputModel;
        }

    }
}