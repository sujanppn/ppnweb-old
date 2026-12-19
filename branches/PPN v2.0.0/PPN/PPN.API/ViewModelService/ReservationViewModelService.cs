using Elmah;
using Microsoft.AspNet.Identity;
using Newtonsoft.Json;
using PPN.API.Areas.Admin.Models;
using PPN.API.Helper;
using PPN.API.Models.Kendoui;
using PPN.API.Plugins.Payments.AuthorizeNet;
using PPN.API.Providers;
using PPN.API.ViewModel;
using PPN.API.ViewModel.Reservation;
using PPN.Entities.StoredProcedures.Models;
using PPN.Entities.StoredProcedures.Models.License;
using PPN.Entities.StoredProcedures.Models.Payment;
using PPN.Entities.StoredProcedures.Models.Reservation;
using PPN.Entities.StoredProcedures.Models.Scheduler;
using PPN.Service.Common;
using PPN.Service.Notification;
using PPN.Service.Payment;
using PPN.Service.Reservation;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.IO;
using System.Linq;
using System.Threading;
using System.Web;
using System.Web.Mvc;

namespace PPN.API.ViewModelService
{
    /// <summary>
    /// Interface for reservation
    /// </summary>
    public interface IReservationViewModelService
    {
        void GetReservationLookupJSON(ref string lookupJSON, string lookupFor = "ALL");
        void GetMyReservations(ref string jsonOutput, MyReservationViewModel model);
        CommonResponseModel GetReservationDetail(int reservationId);
        CommonResponseModel ReservationPayOnly(ReservationPayOnlyViewModel model);
        CommonResponseModel GetReservationCalendarList(ReservationParamViewModel model);
        CommonResponseModel GetFeeDetails(ReservationAvailabilityViewModel model, List<RecurringEventDates> recDates);
        CommonResponseModel GetReservationStatus();
        CommonResponseModel GetLocationHavingStations(int organizationId, bool showAll);
        List<RecurringEventDates> GetRecurrenceValues(string recRule, DateTime startDate, DateTime endDate);
        CommonResponseModel GetAvailableStations(AvailableStationParamViewModel model);
        CommonResponseModel CancelReservation(Int64 reservationId);
        CommonResponseModel GetReservationReportMain(ReservationReportFilterViewModel model);
        CommonResponseModel GetReservedByLookup(int organizationId, string searchText);
        CommonResponseModel SendReservationRequest(ReservationRequestViewModel model);
        CommonResponseModel ReservationApproveReject(ReservationApproveRejectViewModel model);
        CommonResponseModel GetReservationTypeSelectList(int reservationTypeId);
        CommonResponseModel GetReservationApprovalList(int organizationId);
        CommonResponseModel GetReservationRequestDetail(int requestId);
        CommonResponseModel GetOrganizationSettingValue(int organizationId, string settingName);
        CommonResponseModel GetPPNSettings(int organizationId);
        CommonResponseModel ReservationSettingUpdate(ReservationSettingViewModel model);
        CommonResponseModel ApplyCouponCode(ReservationDiscountViewModel model);
        void GetReservationConfig(ref string configJson, int organizationId);
        CommonResponseModel GetReservationDatesForLocation(LocationAvailabilityViewModel model);
        CommonResponseModel ReservationUpdate_V3(ReservationBookAndPayViewModelV3 model);
        CommonResponseModel ModifyReservation(ReservationModificationViewModel model);
        CommonResponseModel GetReservationPaymentReport(ReservationPaymentReport_InputViewModel model);
        CommonResponseModel ReservePublicStation(ReservePublicStationViewModel model);
        CommonResponseModel PaymentSettlementUpdate(SettlementViewModel model, string moduleName);
        CommonResponseModel RefundReservation(ReservationRefundViewModel model);
        CommonResponseModel ReservationRefundDetailCheck(ReservationRefundCheckViewModel model);
        CommonResponseModel CancelAndRefundReservation(ReservationRefundCancelViewModel model);

    }

    /// <summary>
    /// View Model Service for Reservation
    /// </summary>
    public class ReservationViewModelService : IReservationViewModelService
    {
        private readonly CustomUserManager _userManager;
        private readonly IReservationService _reservationService;
        private readonly IRecurrenceParseProvider _recurrenceParseProvider;
        private readonly IBillPaymentService _billPaymentService;
        private readonly AuthorizeNetPaymentProcessorV2 _authorizeNetPaymentProcessor;
        private readonly INotificationViewModelService _notificationViewModelService;
        private readonly IStationViewModelService _stationViewModelService;
        private readonly IOrganizationViewModelService _organizationViewModelService;
        private readonly IQueuedEmailSpService _queuedEmailService;
        private readonly ICommonSystemAndJobService _commonSystemAndJobService;

        public ReservationViewModelService(IReservationService reservationService,
            IRecurrenceParseProvider recurrenceParseProvider,
            IBillPaymentService billPaymentService,
            IQueuedEmailSpService queuedEmailService,
            INotificationViewModelService notificationViewModelService,
            IStationViewModelService stationViewModelService,
            IOrganizationViewModelService organizationViewModelService,
            ICommonSystemAndJobService commonSystemAndJobService)
        {
            _userManager = Startup.UserManagerFactory();
            _reservationService = reservationService;
            _recurrenceParseProvider = recurrenceParseProvider;
            _billPaymentService = billPaymentService;
            _queuedEmailService = queuedEmailService;
            _authorizeNetPaymentProcessor = new AuthorizeNetPaymentProcessorV2();
            _notificationViewModelService = notificationViewModelService;
            _stationViewModelService = stationViewModelService;
            _organizationViewModelService = organizationViewModelService;
            _commonSystemAndJobService = commonSystemAndJobService;
        }

        public CommonResponseModel ReservationPayOnly(ReservationPayOnlyViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var outputModel = new CommonResponseModel();
            var input = new ReservationPayOnlyModel();
            var data = new CardNumber_GetInput { UserId = user.UserId, RequestingUserId = user.UserId };
            if (model.CardId != null && model.CardId > 0)
            {
                var output = _billPaymentService.GetCardNumber(ref data);

                input.BillingAddressId = output.BillingAddressId;
                input.CardHolderName = output.CardName;
                input.CardNumber = output.CardNumber;
                input.CardType = output.CardType;
                input.CardCvv2 = output.CardCvv2;
                input.CardExpirationMonth = output.CardExpirationMonth;
                input.CardExpirationYear = output.CardExpirationYear;
                input.MaskedCreditCardNumber = output.MaskedCreditCardNumber;
            }
            else
            {
                if (string.IsNullOrEmpty(model.CardCvv2) ||
                    !CreditCardUtility.IsValidNumber(model.CardNumber))
                {
                    outputModel.IsError = true;
                    outputModel.Message.Add(new KeyValue()
                    {
                        Key = "",
                        Value = "Invalid Card Details"
                    });
                    return outputModel;
                }

                input.BillingAddressId = model.BillingAddressId;
                input.CardHolderName = model.CardHolderName;
                input.CardNumber = EncryptionHelper.Encrypt(model.CardNumber);
                input.CardType = CreditCardUtility.GetCardTypeFromNumber(model.CardNumber).ToString();
                input.CardCvv2 = EncryptionHelper.Encrypt(model.CardCvv2);
                input.CardExpirationMonth = EncryptionHelper.Encrypt(model.CardExpirationMonth);
                input.CardExpirationYear = EncryptionHelper.Encrypt(model.CardExpirationYear);
                input.MaskedCreditCardNumber = CreditCardUtility.GetMaskedCreditCardNumber(model.CardNumber);
            }

            ReservationPaymentCheckModel check = new ReservationPaymentCheckModel();
            check.ReservationId = model.ReservationId;

            // Check if the payment is already done for the given Reservation.
            _reservationService.IsAlreadyPaid(ref check);
            if (check.IsPaid)
            {
                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue> { new KeyValue { Value = string.Format("{0}: {1}", check.MsgType, check.MsgText) } };
                return outputModel;
            }


            input.RequestingUserId = user.UserId;
            input.ActionType = input.ReservationPaymentId == 0 ? "Create" : "Update";
            input.ReservationPaymentId = 0;
            input.ReservationId = model.ReservationId;
            input.BillingAddressId = model.BillingAddressId;
            input.Remarks = model.Remarks;
            input.CheckoutPrice = model.TotalAmount;
            input.PaymentGuid = Convert.ToString(Guid.NewGuid());
            input.ReservationIdCsv = model.ReservationIdCsv;
            input.CouponCode = model.CouponCode;

            var creditCardDetails = _reservationService.GetCardDetails(Convert.ToInt32(input.BillingAddressId));
            if (creditCardDetails != null)
            {
                #region CreditCardDetails
                creditCardDetails.CreditCardExpireMonth = input.CardExpirationMonth;
                creditCardDetails.CreditCardExpireYear = input.CardExpirationYear;
                creditCardDetails.CreditCardCvv2 = input.CardCvv2;
                creditCardDetails.TotalAmount = input.CheckoutPrice;
                creditCardDetails.CreditCardNumber = input.CardNumber;
                creditCardDetails.OrderGuid = input.PaymentGuid;
                creditCardDetails.MaskedCreditCardNumber = input.MaskedCreditCardNumber;
                #endregion CreditCardDetails
                #region Payment

                try
                {
                    var payment = _authorizeNetPaymentProcessor.ProcessPayment(creditCardDetails);
                    if (!payment.Success)
                    {
                        if (payment.Errors.Any())
                        {
                            foreach (var item in payment.Errors)
                            {
                                outputModel.Message.Add(new KeyValue() { Key = item.Split(':')[0], Value = item.Split(':')[1] });
                            }
                        }
                        else
                        {
                            LogWriter.WriteLogToFile("payment.txt", string.Format("Module: ReservationPayOnly \t Payment processing done on {0}", DateTime.UtcNow));
                        }

                        ReservationEmailResponseModel emailResponseModel = new ReservationEmailResponseModel();
                        emailResponseModel = _reservationService.GetReservationEmailResponse(input.ReservationId);
                        emailResponseModel.ReservationEmailModel.Reason = string.Join(",", outputModel.Message.Select(m => m.Value.ToString()));
                        emailResponseModel.ReservationEmailModel.AdminNotification = false;
                        emailResponseModel.ReservationEmailModel.UserNotification = true;
                        string templateBody = CommonHelper.RenderPartial("~/Views/EmailTemplates/Reservation/ReservationPaymentFailed.cshtml", emailResponseModel);
                        _queuedEmailService.SendEmailForReservation(emailResponseModel, "ReservationPaymentFailed", templateBody, CommonHelper.PpnAdminBcc());
                        return outputModel;
                    }
                    else
                    {
                        input.AuthorizationTransactionId = payment.AuthorizationTransactionId;
                        input.AuthorizationTransactionResult = payment.AuthorizationTransactionResult;
                        input.AuthorizationTransactionCode = payment.AuthorizationTransactionCode;
                        input.CaptureTransactionId = payment.CaptureTransactionId;
                        input.CaptureTransactionResult = payment.CaptureTransactionResult;

                        input.PaymentStatusId = (int)PaymentStatus.Paid;
                        input.PaymentMethodSystemName = "CreditCard";
                        input.PaidBy = user.UserId;

                        _reservationService.ReservationPayOnlyUpdate(ref input);

                        if (input.MsgType == "OK")
                        {
                            var detail = _reservationService.GetReservationDetail(model.ReservationId, user.UserId);
                            //var adminUserIds = _commonSystemAndJobService.GetOrgAdmins(detail.OrganizationId);
                            //var adminUsers = _reservationService.GetOrgAdminsForNotifAndEmail("RES0007", true, 0, input.ReservationId);
                            var adminUsers = _reservationService.GetOrgAdminsForNotifAndEmail("RES0001", true, 0, input.ReservationId);

                            ReservationSuccessResponseModel _responseModel = new ReservationSuccessResponseModel();
                            _responseModel = _reservationService.GetPaymentSuccessMessage(input.PaymentGuid);
                            outputModel.Data = _responseModel;

                            ReservationEmailResponseModel emailResponseModel = new ReservationEmailResponseModel();
                            emailResponseModel = _reservationService.GetReservationEmailResponse(model.ReservationId);
                            emailResponseModel.ReservationEmailModel.AdminUserIds = adminUsers.UserListForEmail;
                            emailResponseModel.ReservationEmailModel.AdminNotification = true;
                            emailResponseModel.ReservationEmailModel.UserNotification = true;
                            string templateBody = CommonHelper.RenderPartial("~/Views/EmailTemplates/Reservation/ReservationPaymentSuccess.cshtml", emailResponseModel);
                            _queuedEmailService.SendEmailForReservation(emailResponseModel, "ReservationPaymentSuccess", templateBody, CommonHelper.PpnAdminBcc());

                            ReservationNotificationResponseModel notificationResponseModel = new ReservationNotificationResponseModel();
                            notificationResponseModel = _reservationService.GetNotificationResponse(model.ReservationId);
                            notificationResponseModel.NotificationUserDetailModel.AdminUserIds = adminUsers.UserListForNotif;
                            _notificationViewModelService.SendReservationPaidNotification(notificationResponseModel);
                        }

                        if (input.MsgType == "ERROR")
                        {
                            var returndata = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = string.Format("{0}: {1}", input.MsgType, input.MsgText) } }, IsError = true };
                            return returndata;
                        }
                    }
                }
                catch (Exception ex)
                {

                }
                #endregion Payment
            }
            else
            {
                outputModel.IsError = true;
                outputModel.Message.Add(new KeyValue() { Key = "", Value = "Credit Card information not valid." });
            }

            return outputModel;
        }
        public CommonResponseModel CancelReservation(Int64 reservationId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var returnmodel = new CommonResponseModel();
            var detail = _reservationService.GetReservationDetail(reservationId, user.UserId);

            if (detail == null)
            {
                returnmodel.IsError = true;
                returnmodel.Message.Add(new KeyValue() { Key = "", Value = "Reservation does not exist." });
                return returnmodel;
            }

            //var adminUserIds = _commonSystemAndJobService.GetOrgAdmins(detail.OrganizationId);
            var adminUsers = _reservationService.GetOrgAdminsForNotifAndEmail("RES0008", true, 0, reservationId);

            ReservationEmailResponseModel emailResponseModel = _reservationService.GetReservationEmailResponse(reservationId);
            emailResponseModel.ReservationEmailModel.AdminUserIds = adminUsers.UserListForEmail;
            emailResponseModel.ReservationEmailModel.AdminNotification = true;
            emailResponseModel.ReservationEmailModel.UserNotification = true;

            ReservationNotificationResponseModel notificationResponseModel = new ReservationNotificationResponseModel();
            notificationResponseModel = _reservationService.GetNotificationResponse(reservationId);

            var model = new ReservationCancelModel
            {
                ReservationId = reservationId,
                RequestingUserId = user.UserId,
                PaymentStatusId = (int)PaymentStatus.Cancel
            };

            _reservationService.CancelReservation(ref model);

            if (model.MsgType != "OK")
                returnmodel.IsError = true;
            else
            {
                notificationResponseModel.NotificationUserDetailModel.AdminUserIds = adminUsers.UserListForNotif;
                _notificationViewModelService.SendReservationCancelNotification(notificationResponseModel);
                
                string templateBody = CommonHelper.RenderPartial("~/Views/EmailTemplates/Reservation/ReservationCancel.cshtml", emailResponseModel);
                _queuedEmailService.SendEmailForReservation(emailResponseModel, "ReservationCancel", templateBody, CommonHelper.PpnAdminBcc());
            }
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = model.MsgText } };
            return returnmodel;
        }

        public CommonResponseModel GetReservationTypeSelectList(int reservationTypeId = 0)
        {
            //var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = _reservationService.GetReservationTypeSelectList(reservationTypeId);
            var returnmodel = new CommonResponseModel();
            returnmodel.Data = data;
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "Ok", Value = "Success" } };
            return returnmodel;
        }
        public void GetReservationLookupJSON(ref string lookupJSON, string lookupFor = "ALL")
        {
            _reservationService.GetReservationLookupJSON(ref lookupJSON, lookupFor);
        }

        public CommonResponseModel GetReservationCalendarList(ReservationParamViewModel model)
        {
            var input = new ReservationParamModel();
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

            input.OrganizationId = model.OrganizationId;
            input.LocationId = model.LocationId;
            input.StartDate = model.StartDate ?? DateTime.Today;
            input.EndDate = model.EndDate ?? DateTime.Today.AddDays(7);
            input.ReservationStatus = model.ReservationStatus;
            input.ReservedById = user.UserId;
            input.UserTimeZoneOffset = model.UserTimeZoneOffset;
            input.StationIds = model.StationIds;
            input.StationTypeId = model.StationTypeId;

            var data = _reservationService.GetReservationCalendarList(input);

            var returnmodel = new CommonResponseModel();
            returnmodel.Data = data;
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "Ok", Value = "Success" } };
            return returnmodel;
        }
        public CommonResponseModel GetReservationDetail(int reservationId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = _reservationService.GetReservationDetail(reservationId, user.UserId);
            if (!string.IsNullOrEmpty(data.ReservationGroup))
            {
                data.ReservationGroupJson = JsonConvert.DeserializeObject(data.ReservationGroup);
                data.ReservationGroup = string.Empty;
            }
            var returnmodel = new CommonResponseModel();
            returnmodel.Data = data;
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "Ok", Value = "Success" } };
            return returnmodel;
        }
        public List<RecurringEventDates> GetRecurrenceValues(string recRule, DateTime startDate, DateTime endDate)
        {
            List<RecurringEventDates> recDates = new List<RecurringEventDates>();
            if (!string.IsNullOrEmpty(recRule))
            {
                var startdate = Convert.ToDateTime(startDate);
                var enddate = Convert.ToDateTime(endDate);
            }

            if (!string.IsNullOrEmpty(recRule))
            {
                if (recRule.IndexOf("UNTIL", StringComparison.Ordinal) > -1 || recRule.IndexOf("COUNT", StringComparison.Ordinal) > -1)
                {
                    var rrule = string.Format("DTSTART:{0:yyyyMMddTHHmmssZ}\r\nDTEND:{1:yyyyMMddTHHmmssZ}\r\nRRULE:{2}", startDate, endDate, recRule);
                    var dtStart = Convert.ToDateTime(startDate);
                    var dtEnd = Convert.ToDateTime(endDate);

                    var b = RecurrenceRule.TryParseWithEventDates(rrule, out recDates);
                }
            }
            return recDates;
        }
        public CommonResponseModel GetFeeDetails(ReservationAvailabilityViewModel model, List<RecurringEventDates> recDates)
        {
            var returnmodel = new CommonResponseModel();

            var input = new ReservationAvailabilityModel();
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

            input.ReservationId = model.ReservationId;
            input.StartDate = model.StartDate;
            input.EndDate = model.EndDate;
            input.StationId = model.StationId;
            input.IsRequest = model.IsRequest ?? false;

            if (!input.IsRequest)
            {
                _reservationService.CheckStationHourIsValid(ref input);
                if (input.MsgType == "ERROR")
                {
                    returnmodel.IsError = true;
                    returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "ERROR", Value = input.MsgText } };
                    return returnmodel;
                }
            }

            var recurringDatesXml = string.Empty;
            if (recDates != null && recDates.Any())
            {
                recurringDatesXml = UtilityHelpers.Serialize(recDates);
                input.ReservationDatesXml = recurringDatesXml;
            }
            else
            {
                input.ReservationDatesXml = null;
            }

            var data = _reservationService.GetFeeDetails(input);

            if (input.MsgType == "ERROR")
            {
                returnmodel.IsError = true;
                returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "ERROR", Value = input.MsgText } };
                return returnmodel;
            }

            returnmodel.Data = data;
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "Ok", Value = "Success" } };
            return returnmodel;
        }

        public CommonResponseModel GetReservationDatesForLocation(LocationAvailabilityViewModel model)
        {
            var returnmodel = new CommonResponseModel();
            var recurringDatesXml = string.Empty;
            if (model.ReservationDatesForLocation != null && model.ReservationDatesForLocation.Any())
            {
                recurringDatesXml = UtilityHelpers.Serialize(model.ReservationDatesForLocation);
            }
            string msgType = "", msgText = "";
            var data = _reservationService.GetReservationDatesForLocation(model.LocationId, model.WholeDay, model.IsEntireLocation, recurringDatesXml, ref msgType, ref msgText);

            if (msgType == "ERROR")
            {
                returnmodel.IsError = true;
                returnmodel.Message.Add(new KeyValue() { Key = "", Value = msgText });
            }
            else
            {
                returnmodel.Data = data;
                returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "Ok", Value = "Success" } };
            }
            return returnmodel;
        }
        public CommonResponseModel GetReservationStatus()
        {
            var data = new SelectList(Enum.GetValues(typeof(ReservationStatusEnum)).Cast<ReservationStatusEnum>().Select(item => new ReservationStatusLookup
            {
                Id = (int)item,
                ReservationStatusName = item.ToString()
            }).ToList(), "Id", "ReservationStatusName");

            var returnmodel = new CommonResponseModel();
            returnmodel.Data = data;
            return returnmodel;
        }
        public CommonResponseModel GetLocationHavingStations(int organizationId, bool showAll)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = _reservationService.GetLocationHavingStations(organizationId, user.UserId, showAll);

            var returnmodel = new CommonResponseModel();
            returnmodel.Data = data;
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "Ok", Value = "Success" } };
            return returnmodel;
        }
        public void GetMyReservations(ref string jsonOutput, MyReservationViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            MyReservationModel input = new MyReservationModel();
            input.OrganizationId = model.OrganizationId;
            input.StartDate = model.StartDate ?? DateTime.Today.AddDays(-1);
            input.EndDate = model.EndDate ?? DateTime.Today.AddMonths(3);
            input.LocationId = model.LocationId;
            input.ReservedBy = user.UserId;

            _reservationService.GetMyReservations(ref jsonOutput, input);
        }
        public CommonResponseModel GetAvailableStations(AvailableStationParamViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var input = new AvailableStationParamModel();

            input.OrganizationId = model.OrganizationId;
            input.LocationId = model.LocationId;
            input.StartDate = model.StartDate;
            input.EndDate = model.EndDate;
            input.RootUrl = ConfigurationManager.AppSettings["ApiURL"];

            var data = _reservationService.GetAvailableStations(input);

            var returnmodel = new CommonResponseModel();
            returnmodel.Data = data;
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "Ok", Value = "Success" } };
            return returnmodel;
        }
        public CommonResponseModel GetReservationReportMain(ReservationReportFilterViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var input = new ReservationReportFilterModel();
            input.OrganizationId = model.OrganizationId;
            input.BookedBy = model.BookedBy;
            input.StationId = model.StationId;
            input.StartDate = model.StartDate ?? DateTime.Today;
            input.EndDate = model.EndDate ?? DateTime.Today;
            input.IsSettled = model.IsSettled;
            input.LocationId = model.LocationId;
            input.RequestingUserId = user.UserId;
            input.Title = model.Title;
            input.StationTypeId = model.StationTypeId;
            input.Field = model.Field;
            input.PageNumber = model.PageNumber ?? 1;
            input.PageSize = model.PageSize ?? 10;
            input.Dir = model.Dir;
            input.ShowAll = model.ShowAll ?? false;
            var data = _reservationService.GetReservationReportMain(input);

            var returnmodel = new CommonResponseModel();
            returnmodel.Data = data;
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "Ok", Value = "Success" } };
            return returnmodel;
        }
        public CommonResponseModel GetReservedByLookup(int organizationId, string searchText)
        {
            //var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = _reservationService.GetReservedByLookup(organizationId, searchText);

            var returnmodel = new CommonResponseModel();
            returnmodel.Data = data;
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "Ok", Value = "Success" } };
            return returnmodel;
        }

        #region Reservation Request
        public CommonResponseModel SendReservationRequest(ReservationRequestViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var input = new ReservationRequestModel
            {
                RequestId = model.RequestId,
                ReservationTypeId = model.ReservationTypeId,
                OrganizationId = model.OrganizationId,
                TimeZone = model.TimeZone,
                Title = model.Title,
                Description = model.Description,
                RequestingUserId = user.UserId,
                ReservedBy = user.UserId,
                RequestStatus = (Int16)RequestStatus.Pending
            };


            var dateListWithStation = UtilityHelpers.Serialize(model.ReservationDateList);
            input.ReservationDatesXML = dateListWithStation;

            if (model.ReservationDateList.Count > 1)
            {
                input.GroupId = Guid.NewGuid().ToString();
            }

            _reservationService.SendReservationRequest(ref input);

            var returnmodel = new CommonResponseModel();
            if (input.MsgType != "OK")
                returnmodel.IsError = true;
            else
            {
                //var adminUserIds = _commonSystemAndJobService.GetOrgAdmins(model.OrganizationId);
                var adminUsers = _reservationService.GetOrgAdminsForNotifAndEmail("RES0005", true, model.OrganizationId, 0);

                ReservationNotificationResponseModel notificationResponseModel = new ReservationNotificationResponseModel();
                notificationResponseModel = _reservationService.GetRequestNotificationResponse(Convert.ToInt32(input.ReturnPrimaryId));
                notificationResponseModel.NotificationUserDetailModel.AdminUserIds = adminUsers.UserListForNotif;
                _notificationViewModelService.SendReservationRequestNotification(notificationResponseModel);

                ReservationEmailResponseModel emailResponseModel = new ReservationEmailResponseModel();
                emailResponseModel = _reservationService.GetReservationRequestEmailResponse(Convert.ToInt32(input.ReturnPrimaryId));
                emailResponseModel.ReservationEmailModel.AdminUserIds = adminUsers.UserListForEmail;
                emailResponseModel.ReservationEmailModel.AdminNotification = true;
                emailResponseModel.ReservationEmailModel.UserNotification = false;
                string templateBody = CommonHelper.RenderPartial("~/Views/EmailTemplates/Reservation/ReservationRequestReceived.cshtml", emailResponseModel);
                _queuedEmailService.SendEmailForReservation(emailResponseModel, "ReservationRequestReceived", templateBody, CommonHelper.PpnAdminBcc());
            }
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = input.MsgText } };
            return returnmodel;
        }
        public CommonResponseModel ReservationApproveReject(ReservationApproveRejectViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var oldData = _reservationService.GetReservationRequestDetail(model.RequestId, user.UserId);
            var input = new ReservationApproveRejectModel();

            input.ApprovedBy = user.UserId;
            input.RequestId = model.RequestId;
            input.RequestStatus = model.RequestStatus;

            _reservationService.ReservationApproveReject(ref input);
            var returnmodel = new CommonResponseModel();
            if (input.MsgType != "OK")
                returnmodel.IsError = true;
            else
            {
                //var adminUserIds = _commonSystemAndJobService.GetOrgAdmins(oldData.OrganizationId);
                
                string action = model.RequestStatus == (int)RequestStatus.Approved ? "approved" : "rejected";
                ReservationNotificationResponseModel notificationResponseModel = new ReservationNotificationResponseModel();
                notificationResponseModel = _reservationService.GetRequestNotificationResponse(Convert.ToInt32(model.RequestId));
                //notificationResponseModel.NotificationUserDetailModel.AdminUserIds = adminUserIds;
                _notificationViewModelService.SendReservationApproveRejectNotification(notificationResponseModel, action);

                ReservationEmailResponseModel emailResponseModel = new ReservationEmailResponseModel();
                emailResponseModel = _reservationService.GetReservationRequestEmailResponse(model.RequestId);
                //emailResponseModel.ReservationEmailModel.AdminUserIds = adminUserIds;
                emailResponseModel.ReservationEmailModel.RequestStatus = action;
                emailResponseModel.ReservationEmailModel.AdminNotification = false;
                emailResponseModel.ReservationEmailModel.UserNotification = true;
                string templateBody = CommonHelper.RenderPartial("~/Views/EmailTemplates/Reservation/ReservationRequestApproval.cshtml", emailResponseModel);
                _queuedEmailService.SendEmailForReservation(emailResponseModel, "ReservationRequestApproval", templateBody, CommonHelper.PpnAdminBcc());
            }

            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = input.MsgText } };
            return returnmodel;
        }
        public CommonResponseModel GetReservationApprovalList(int organizationId)
        {
            var data = _reservationService.GetReservationApprovalList(organizationId);
            var returnmodel = new CommonResponseModel();
            returnmodel.Data = data;
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "Ok", Value = "Success" } };
            return returnmodel;
        }
        public CommonResponseModel GetReservationRequestDetail(int requestId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var outputObj = new { MsgType = string.Empty, MsgText = string.Empty };
            var data = _reservationService.GetReservationRequestDetail(requestId, user.UserId);
            var returnmodel = new CommonResponseModel();
            returnmodel.Data = data;
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "Ok", Value = "Success" } };
            return returnmodel;
        }
        #endregion Reservation Request

        public CommonResponseModel GetOrganizationSettingValue(int organizationId, string settingName)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = _reservationService.GetOrganizationSettingValue(organizationId, settingName, user.UserId);
            var returnmodel = new CommonResponseModel();
            returnmodel.Data = data;
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "Ok", Value = "Success" } };
            return returnmodel;
        }
        public CommonResponseModel GetPPNSettings(int organizationId)
        {
            var data = _reservationService.GetPPNSettings(organizationId);
            var returnmodel = new CommonResponseModel();
            returnmodel.Data = data;
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "Ok", Value = "Success" } };
            return returnmodel;
        }
        public CommonResponseModel ReservationSettingUpdate(ReservationSettingViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

            var input = new ReservationSettingModel();
            input.SettingId = model.SettingId;
            input.RequestingUserId = user.UserId;
            input.SettingName = model.SettingName;
            input.DisplayName = model.DisplayName;
            input.OrganizationId = model.OrganizationId;
            input.Value = model.Value ?? false;

            input.ShowFacilityInPulbicProfile = model.ShowFacilityInPulbicProfile;

            _reservationService.ReservationSettingUpdate(ref input);

            var returnmodel = new CommonResponseModel();
            if (input.MsgType != "OK")
                returnmodel.IsError = true;
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = input.MsgText } };
            return returnmodel;
        }
        public CommonResponseModel ApplyCouponCode(ReservationDiscountViewModel model)
        {
            var input = new ReservationDiscountModel();
            input.CouponCode = model.CouponCode;
            input.Amount = model.Amount;
            input.OrganizationId = model.OrganizationId;

            var data = _reservationService.ApplyCouponCode(ref input);

            var returnmodel = new CommonResponseModel();
            if (input.MsgType != "OK")
                returnmodel.IsError = true;
            else
                returnmodel.Data = data;
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = input.MsgText } };
            return returnmodel;
        }
        //private void ReservationChanged(ReservationDetailModel detail, ReservationViewModel model, List<OrgAdminUserId> adminCoachList, Entities.Models.User.UserInfo user)
        //{
        //    var notification = new ReservationChangeNotification();
        //    var changedValues = new ReservationChangedValues();

        //    if (!detail.Title.Equals(model.Title))
        //    {
        //        changedValues.Field = "Title";
        //        changedValues.OldValue = detail.Title;
        //        changedValues.NewValue = model.Title;
        //        notification.ChangedValues.Add(changedValues);
        //    }

        //    if (DateTime.Compare(detail.StartDate, model.ReservationDateList[0].StartDate) != 0
        //            || DateTime.Compare(detail.EndDate, model.ReservationDateList[0].EndDate) != 0)
        //    {
        //        changedValues.Field = "Date";
        //        changedValues.OldValue = string.Format("{0}-{1}", detail.StartDate.ToString("MM-dd-yyyy hh:mm tt"), detail.EndDate.ToString("hh:mm tt"));
        //        changedValues.NewValue = string.Format("{0}-{1}", model.ReservationDateList[0].StartDate.ToString("MM-dd-yyyy hh:mm tt"), model.ReservationDateList[0].EndDate.ToString("hh:mm tt"));
        //        notification.ChangedValues.Add(changedValues);
        //    }

        //    if (notification.ChangedValues.Count > 0)
        //    {
        //        notification.AdminUserIds = adminCoachList;
        //        notification.Action = "modified";
        //        notification.UserId = user.UserId;
        //        notification.Username = string.Format("{0} {1}", user.FirstName.ToUpper(), user.LastName.ToUpper());
        //        notification.Title = detail.Title;
        //        notification.StationName = detail.StationName;
        //        _notificationViewModelService.SendReservationChangeNotification(notification);
        //    }
        //}
        public void GetReservationConfig(ref string configJson, int organizationId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            _reservationService.GetReservationConfig(ref configJson, organizationId, user.UserId);
        }
        //public CommonResponseModel ReservationUpdate_V3(ReservationBookAndPayViewModelV3 model)
        //{
        //    var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

        //    ReservationSettingDisplayModel _orgSettings = _reservationService.GetOrganizationSettingValue(model.OrganizationId, "UserMustPayReservation", user.UserId);
        //    bool userMustPay = true;
        //    if (_orgSettings.Value.HasValue)
        //    {
        //        userMustPay = _orgSettings.Value.Value;
        //    }

        //    var input = new ReservationBookAndPayModelV3();
        //    var outputModel = new CommonResponseModel();
        //    var creditCardDetails = new BillPaymentCardDetailModel();

        //    var data = new CardNumber_GetInput();
        //    data.UserId = user.UserId;
        //    data.RequestingUserId = user.UserId;
        //    CardNumberModel output = null;
        //    if (model.CardId != null && model.CardId > 0)
        //    {
        //        output = _billPaymentService.GetCardNumber(ref data);
        //        input.CardId = model.CardId.Value;
        //        input.BillingAddressId = output.BillingAddressId;
        //        input.CardHolderName = output.CardName;
        //        input.CardNumber = output.CardNumber;
        //        input.CardType = output.CardType;
        //        input.CardCvv2 = output.CardCvv2;
        //        input.CardExpirationMonth = output.CardExpirationMonth;
        //        input.CardExpirationYear = output.CardExpirationYear;
        //        input.MaskedCreditCardNumber = output.MaskedCreditCardNumber;
        //    }
        //    else
        //    {
        //        if (string.IsNullOrEmpty(model.CardCvv2) ||
        //            !CreditCardUtility.IsValidNumber(model.CardNumber))
        //        {
        //            outputModel.IsError = true;
        //            outputModel.Message.Add(new KeyValue()
        //            {
        //                Key = "",
        //                Value = "Invalid Card Details"
        //            });
        //            return outputModel;
        //        }

        //        input.BillingAddressId = model.BillingAddressId;
        //        input.CardId = model.CardId ?? 0;
        //        input.CardHolderName = model.CardHolderName;
        //        input.CardNumber = EncryptionHelper.Encrypt(model.CardNumber);
        //        input.CardType = CreditCardUtility.GetCardTypeFromNumber(model.CardNumber).ToString();
        //        input.CardCvv2 = EncryptionHelper.Encrypt(model.CardCvv2);
        //        input.CardExpirationMonth = EncryptionHelper.Encrypt(model.CardExpirationMonth);
        //        input.CardExpirationYear = EncryptionHelper.Encrypt(model.CardExpirationYear);
        //        input.MaskedCreditCardNumber = CreditCardUtility.GetMaskedCreditCardNumber(model.CardNumber);
        //    }

        //    input.ReservationId = model.ReservationId;
        //    input.ReservationTypeId = model.ReservationTypeId;

        //    input.OrganizationId = model.OrganizationId;
        //    input.TimeZone = model.TimeZone;

        //    input.Title = model.Title;
        //    input.Description = model.Description;

        //    input.RequestingUserId = user.UserId;
        //    input.ReservedBy = user.UserId;

        //    input.ReservationPaymentId = 0;

        //    input.CouponCode = model.CouponCode;
        //    input.PaymentGuid = Convert.ToString(Guid.NewGuid());

        //    input.IsBulkPayment = model.IsBulkPayment;
        //    input.IsWholeDay = model.IsWholeDay;
        //    input.IsEntireLocation = model.IsEntireLocation;
        //    input.SaveCreditCard = model.SaveCreditCard ?? false;
        //    input.Remarks = model.Remarks;

        //    var dateListWithStation = UtilityHelpers.Serialize(model.ReservationDateList);
        //    input.StationDetailXml = dateListWithStation;

        //    if (model.ReservationDateList.Count > 1)
        //    {
        //        input.GroupId = Guid.NewGuid().ToString();
        //    }

        //    var paymentSummary = _reservationService.ValidateReservation(ref input);
        //    if (input.MsgType != "OK")
        //    {
        //        outputModel.IsError = true;
        //        outputModel.Message.Add(new KeyValue()
        //        {
        //            Key = "",
        //            Value = input.MsgText
        //        });
        //        return outputModel;
        //    }

        //    if (model.TotalAmount != paymentSummary.TotalAmount)
        //    {
        //        PaymentLog errorLog = new PaymentLog()
        //        {
        //            CardNumber = input.CardNumber,
        //            IsSystemPay = false,
        //            LoggedDate = DateTime.UtcNow,
        //            Module = "Reservation",
        //            ModuleId = 0,
        //            Reason = "Total amount mismatch!",
        //            UserId = user.UserId
        //        };
        //        _commonSystemAndJobService.LogPaymentErrors(errorLog);
        //    }

        //    if (userMustPay)
        //    {
        //        creditCardDetails = _reservationService.GetCardDetails(Convert.ToInt32(input.BillingAddressId));

        //        if (creditCardDetails != null)
        //        {
        //            #region CreditCardDetails
        //            creditCardDetails.CreditCardExpireMonth = input.CardExpirationMonth;
        //            creditCardDetails.CreditCardExpireYear = input.CardExpirationYear;
        //            creditCardDetails.CreditCardCvv2 = input.CardCvv2;
        //            creditCardDetails.TotalAmount = paymentSummary.TotalAmount;
        //            creditCardDetails.CreditCardNumber = input.CardNumber;
        //            creditCardDetails.OrderGuid = input.PaymentGuid;
        //            creditCardDetails.MaskedCreditCardNumber = input.MaskedCreditCardNumber;
        //            #endregion CreditCardDetails

        //            #region Payment
        //            ProcessPaymentResult payment = null;
        //            try
        //            {
        //                input.CheckoutPrice = paymentSummary.TotalAmount;
        //                if (input.CheckoutPrice > 0)
        //                {
        //                    payment = _authorizeNetPaymentProcessor.ProcessPayment(creditCardDetails);
        //                    if (!payment.Success)
        //                    {
        //                        outputModel.IsError = true;
        //                        if (payment.Errors.Count() > 0)
        //                        {
        //                            foreach (var item in payment.Errors)
        //                            {
        //                                outputModel.Message.Add(new KeyValue() { Key = item.Split(':')[0], Value = item.Split(':')[1] });
        //                            }
        //                        }
        //                        else
        //                        {
        //                            LogWriter.WriteLogToFile("payment.txt", string.Format("Payment processing done on {0}", DateTime.UtcNow));
        //                        }

        //                        ReservationEmailResponseModel emailResponseModel = new ReservationEmailResponseModel();
        //                        if (input.ReservationId != null)
        //                            emailResponseModel = _reservationService.GetReservationEmailResponse(input.ReservationId.Value);
        //                        emailResponseModel.ReservationEmailModel.Reason = string.Join(",", outputModel.Message.Select(m => m.Value.ToString()));
        //                        emailResponseModel.ReservationEmailModel.AdminNotification = false;
        //                        emailResponseModel.ReservationEmailModel.UserNotification = true;
        //                        string templateBody = CommonHelper.RenderPartial("~/Views/EmailTemplates/Reservation/ReservationPaymentFailed.cshtml", emailResponseModel);
        //                        _queuedEmailService.SendEmailForReservation(emailResponseModel, "ReservationPaymentFailed", templateBody, CommonHelper.PpnAdminBcc());
        //                        return outputModel;
        //                    }
        //                    input.AuthorizationTransactionId = payment.AuthorizationTransactionId;
        //                    input.AuthorizationTransactionResult = payment.AuthorizationTransactionResult;
        //                    input.AuthorizationTransactionCode = payment.AuthorizationTransactionCode;
        //                    input.CaptureTransactionId = payment.CaptureTransactionId;
        //                    input.CaptureTransactionResult = payment.CaptureTransactionResult;
        //                }

        //                input.PaymentMethodSystemName = "CreditCard";
        //                input.PaymentStatusId = (int)PaymentStatus.Paid;
        //                input.IsPaid = true;

        //                _reservationService.ReservationBookAndPayUpdateV2(ref input);

        //                if (input.MsgType == "OK")
        //                {
        //                    ReservationSuccessResponseModel _responseModel = new ReservationSuccessResponseModel();
        //                    _responseModel = _reservationService.GetPaymentSuccessMessage(input.PaymentGuid);
        //                    outputModel.Data = _responseModel;

        //                    var adminUserIds = _commonSystemAndJobService.GetOrgAdmins(input.OrganizationId);
        //                    //Reservation Email
        //                    ReservationEmailResponseModel emailResponseModel = new ReservationEmailResponseModel();
        //                    emailResponseModel = _reservationService.GetReservationEmailResponse(Convert.ToInt64(input.ReturnPrimaryId));
        //                    emailResponseModel.ReservationEmailModel.AdminUserIds = adminUserIds;
        //                    emailResponseModel.ReservationEmailModel.UserNotification = true;
        //                    emailResponseModel.ReservationEmailModel.AdminNotification = true;
        //                    string templateBody = CommonHelper.RenderPartial("~/Views/EmailTemplates/Reservation/ReservationPaymentSuccess.cshtml", emailResponseModel);
        //                    _queuedEmailService.SendEmailForReservation(emailResponseModel, "ReservationPaymentSuccess", templateBody, CommonHelper.PpnAdminBcc());
        //                    //Notification
        //                    ReservationNotificationResponseModel notificationResponseModel = new ReservationNotificationResponseModel();
        //                    notificationResponseModel = _reservationService.GetNotificationResponse(Convert.ToInt64(input.ReturnPrimaryId), true);
        //                    notificationResponseModel.NotificationUserDetailModel.AdminUserIds = adminUserIds;
        //                    _notificationViewModelService.SendReservationPaidNotification(notificationResponseModel);
        //                }
        //                if (input.MsgType == "ERROR")
        //                {
        //                    var returndata = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = input.MsgType, Value = input.MsgText } }, IsError = true };
        //                    return returndata;
        //                }
        //            }

        //            catch (Exception ex)
        //            {
        //                new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "Invalid!", Value = ex.Message } }, IsError = true };
        //            }
        //            #endregion Payment
        //        }
        //        else
        //        {
        //            outputModel.IsError = true;
        //            outputModel.Message.Add(new KeyValue() { Key = "", Value = "Credit Card information not valid." });
        //        }
        //    }
        //    else
        //    {
        //        input.PaymentStatusId = (int)PaymentStatus.Pending;
        //        input.IsPaid = false;
        //        _reservationService.ReservationBookAndPayUpdateV2(ref input);

        //        if (input.MsgType != "OK")
        //        {
        //            outputModel.IsError = true;
        //            outputModel.Message.Add(new KeyValue()
        //            {
        //                Key = "",
        //                Value = input.MsgText
        //            });
        //        }
        //        else
        //        {
        //            ReservationSuccessResponseModel _responseModel = new ReservationSuccessResponseModel();
        //            var paramId = input.ReturnPrimaryId;

        //            _responseModel = _reservationService.GetReservationSuccessMessage(paramId, user.UserId);
        //            outputModel.Data = _responseModel;

        //            var adminUserIds = _commonSystemAndJobService.GetOrgAdmins(model.OrganizationId);
        //            ReservationNotificationResponseModel notificationResponseModel = new ReservationNotificationResponseModel();
        //            notificationResponseModel = _reservationService.GetNotificationResponse(Convert.ToInt64(input.ReturnPrimaryId), true);
        //            notificationResponseModel.NotificationUserDetailModel.AdminUserIds = adminUserIds;
        //            _notificationViewModelService.SendReservationNotification(notificationResponseModel);

        //            //Reservation Email
        //            ReservationEmailResponseModel emailResponseModel = new ReservationEmailResponseModel();
        //            emailResponseModel = _reservationService.GetReservationEmailResponse(Convert.ToInt64(paramId), true);
        //            emailResponseModel.ReservationEmailModel.AdminUserIds = adminUserIds;
        //            emailResponseModel.ReservationEmailModel.UserNotification = true;
        //            emailResponseModel.ReservationEmailModel.AdminNotification = true;
        //            string templateBody = CommonHelper.RenderPartial("~/Views/EmailTemplates/Reservation/ReservationSuccess.cshtml", emailResponseModel);
        //            _queuedEmailService.SendEmailForReservation(emailResponseModel, "ReservationSuccess", templateBody, CommonHelper.PpnAdminBcc());
        //        }
        //    }
        //    return outputModel;
        //}

        public CommonResponseModel ReservationUpdate_V3(ReservationBookAndPayViewModelV3 model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var outputModel = new CommonResponseModel();

            ReservationSettingDisplayModel _orgSettings = _reservationService.GetOrganizationSettingValue(model.OrganizationId, "UserMustPayReservation", user.UserId);
            bool userMustPay = true;
            if (_orgSettings.Value.HasValue)
            {
                userMustPay = _orgSettings.Value.Value;
            }

            if (!userMustPay)
            {
                model.SaveCreditCard = true;
            }

            // If total amount is 0, then ignore credit card saving process because those details are not received from front end
            if(model.TotalAmount <= 0)
            {
                model.SaveCreditCard = false;
                userMustPay = false;
            }

            if ((model.CardId == null || model.CardId == 0) && model.SaveCreditCard == true)
            {
                var year = DateTime.Now.Year.ToString().Substring(0, 2) + model.CardExpirationYear;
                var lastDay = DateTime.DaysInMonth(Convert.ToInt32(year), Convert.ToInt32(model.CardExpirationMonth));
                var expireDate = new DateTime(Convert.ToInt32(year), Convert.ToInt32(model.CardExpirationMonth), lastDay);

                CardNumber_UpdateInput inputCard = new CardNumber_UpdateInput();
                inputCard.ActionType = model.CardId > 0 ? "UPDATE" : "ADD";
                inputCard.OrganizationId = model.OrganizationId;
                inputCard.BillingAddressId = model.BillingAddressId;
                inputCard.Id = model.CardId ?? 0;
                inputCard.CardName = model.CardHolderName;
                inputCard.CardNumber = EncryptionHelper.Encrypt(model.CardNumber);
                inputCard.CardType = CreditCardUtility.GetCardTypeFromNumber(model.CardNumber).ToString();
                inputCard.CardCvv2 = EncryptionHelper.Encrypt(model.CardCvv2);
                inputCard.CardExpirationMonth = EncryptionHelper.Encrypt(model.CardExpirationMonth);
                inputCard.CardExpirationYear = EncryptionHelper.Encrypt(model.CardExpirationYear);
                inputCard.MaskedCreditCardNumber = CreditCardUtility.GetMaskedCreditCardNumber(model.CardNumber);
                inputCard.UserId = user.UserId;
                inputCard.CardExpireDate = expireDate;

                _billPaymentService.CardNumberUpdate(ref inputCard);

                if (inputCard.MsgType != "OK")
                {
                    outputModel.IsError = true;
                    outputModel.Message.Add(new KeyValue() { Key = "", Value = inputCard.MsgText });
                    return outputModel;
                }
            }

            #region Reservation Update
            var inputReservation = new ReservationModelV4();
            inputReservation.OrganizationId = model.OrganizationId;
            var dateListWithStation = UtilityHelpers.Serialize(model.ReservationDateList);
            inputReservation.ReservationDateXML = dateListWithStation;
            inputReservation.ReservationTypeId = model.ReservationTypeId;
            inputReservation.ReservationId = model.ReservationId;
            if (model.ReservationDateList.Count > 1)
            {
                inputReservation.GroupId = Guid.NewGuid().ToString();
            }
            inputReservation.RequestId = model.RequestID;
            inputReservation.Title = model.Title;
            inputReservation.Description = model.Description;
            if(model.TotalAmount <= 0)
                inputReservation.IsPaid = true;
            else if (model.TotalAmount > 0)
                inputReservation.IsPaid = false;

            inputReservation.IsBulkPayment = model.IsBulkPayment;
            inputReservation.IsEntireLocation = model.IsEntireLocation;
            inputReservation.IsWholeDay = model.IsWholeDay;
            inputReservation.ReservedBy = user.UserId;
            inputReservation.CouponCode = model.CouponCode;
            inputReservation.RequestingUserId = user.UserId;
            inputReservation.TimeZone = model.TimeZone;
            _reservationService.ReservationBookAndPayUpdateV2(ref inputReservation);

            if (inputReservation.MsgType != "OK")
            {
                outputModel.IsError = true;
                outputModel.Message.Add(new KeyValue()
                {
                    Key = "",
                    Value = inputReservation.MsgText
                });
                return outputModel;
            }
            #endregion

            ReservationPayableAmountGetModel paymentSummary = new ReservationPayableAmountGetModel();
            paymentSummary = _reservationService.GetPayableAmount(Convert.ToInt64(inputReservation.ReturnPrimaryId));

            if (userMustPay)
            {
                #region Reservation Payment
                ReservationPaymentModelV4 inputPayment = new ReservationPaymentModelV4();
                inputPayment.ReservationPaymentId = 0;
                inputPayment.ReservationId = Convert.ToInt64(inputReservation.ReturnPrimaryId);
                inputPayment.GroupId = inputReservation.GroupId;
                inputPayment.RequestingUserId = user.UserId;
                inputPayment.PaymentStatusId = (int)PaymentStatus.Paid;
                inputPayment.PaymentMethodSystemName = "CreditCard";
                var creditCardDetails = new BillPaymentCardDetailModel();
                var data = new CardNumber_GetInput();
                data.UserId = user.UserId;
                data.RequestingUserId = user.UserId;
              //  data.Id = model.CardId;
                CardNumberModel output = null;
                if (model.CardId != null && model.CardId > 0)
                {
                    output = _billPaymentService.GetCardNumber(ref data);
                    inputPayment.CardId = model.CardId.Value;
                    inputPayment.BillingAddressId = output.BillingAddressId;
                    inputPayment.CardHolderName = output.CardName;
                    inputPayment.CardNumber = output.CardNumber;
                    inputPayment.CardType = output.CardType;
                    inputPayment.CardCvv2 = output.CardCvv2;
                    inputPayment.CardExpirationMonth = output.CardExpirationMonth;
                    inputPayment.CardExpirationYear = output.CardExpirationYear;
                    inputPayment.MaskedCreditCardNumber = output.MaskedCreditCardNumber;
                }
                else
                {
                    if (string.IsNullOrEmpty(model.CardCvv2) ||
                        !CreditCardUtility.IsValidNumber(model.CardNumber))
                    {
                        outputModel.IsError = true;
                        outputModel.Message.Add(new KeyValue()
                        {
                            Key = "",
                            Value = "Invalid Card Details"
                        });
                        return outputModel;
                    }

                    inputPayment.BillingAddressId = model.BillingAddressId;
                    inputPayment.CardId = model.CardId ?? 0;
                    inputPayment.CardHolderName = model.CardHolderName;
                    inputPayment.CardNumber = EncryptionHelper.Encrypt(model.CardNumber);
                    inputPayment.CardType = CreditCardUtility.GetCardTypeFromNumber(model.CardNumber).ToString();
                    inputPayment.CardCvv2 = EncryptionHelper.Encrypt(model.CardCvv2);
                    inputPayment.CardExpirationMonth = EncryptionHelper.Encrypt(model.CardExpirationMonth);
                    inputPayment.CardExpirationYear = EncryptionHelper.Encrypt(model.CardExpirationYear);
                    inputPayment.MaskedCreditCardNumber = CreditCardUtility.GetMaskedCreditCardNumber(model.CardNumber);
                }
                inputPayment.PaymentGuid = Convert.ToString(Guid.NewGuid());
                inputPayment.TotalAmount = paymentSummary.TotalAmount;
                inputPayment.TransactionFee = paymentSummary.TransactionFee;
                inputPayment.CreditCardFee = paymentSummary.CreditCardFee;
                inputPayment.DiscountAmount = paymentSummary.DiscountAmount;
                inputPayment.ReservationFee = paymentSummary.ReservationFee;
                #endregion

                creditCardDetails = _reservationService.GetCardDetails(Convert.ToInt32(inputPayment.BillingAddressId));
                if (creditCardDetails != null)
                {
                    #region CreditCardDetails
                    creditCardDetails.CreditCardExpireMonth = inputPayment.CardExpirationMonth;
                    creditCardDetails.CreditCardExpireYear = inputPayment.CardExpirationYear;
                    creditCardDetails.CreditCardCvv2 = inputPayment.CardCvv2;
                    creditCardDetails.TotalAmount = paymentSummary.TotalAmount;
                    creditCardDetails.CreditCardNumber = inputPayment.CardNumber;
                    creditCardDetails.OrderGuid = inputPayment.PaymentGuid;
                    creditCardDetails.MaskedCreditCardNumber = inputPayment.MaskedCreditCardNumber;
                    #endregion CreditCardDetails
                    #region Payment
                    ProcessPaymentResult payment = null;
                    try
                    {
                        if (inputPayment.TotalAmount > 0)
                        {
                            payment = _authorizeNetPaymentProcessor.ProcessPayment(creditCardDetails);
                            if (!payment.Success)
                            {
                                outputModel.IsError = true;
                                if (payment.Errors.Count() > 0)
                                {
                                    foreach (var item in payment.Errors)
                                    {
                                        outputModel.Message.Add(new KeyValue() { Key = item.Split(':')[0], Value = item.Split(':')[1] });
                                    }
                                }
                                else
                                {
                                    LogWriter.WriteLogToFile("payment.txt", string.Format("Payment processing done on {0}", DateTime.UtcNow));
                                }

                                _reservationService.RollBackReservation(paymentSummary.ReservationId);

                                ReservationEmailResponseModel emailResponseModel = new ReservationEmailResponseModel();
                                if (inputPayment.ReservationId != null)
                                    emailResponseModel = _reservationService.GetReservationEmailResponse(inputPayment.ReservationId.Value);
                                emailResponseModel.ReservationEmailModel.Reason = string.Join(",", outputModel.Message.Select(m => m.Value.ToString()));
                                emailResponseModel.ReservationEmailModel.AdminNotification = false;
                                emailResponseModel.ReservationEmailModel.UserNotification = true;
                                string templateBody = CommonHelper.RenderPartial("~/Views/EmailTemplates/Reservation/ReservationPaymentFailed.cshtml", emailResponseModel);
                                _queuedEmailService.SendEmailForReservation(emailResponseModel, "ReservationPaymentFailed", templateBody, CommonHelper.PpnAdminBcc());
                                return outputModel;
                            }
                            inputPayment.AuthorizationTransactionId = payment.AuthorizationTransactionId;
                            inputPayment.AuthorizationTransactionResult = payment.AuthorizationTransactionResult;
                            inputPayment.AuthorizationTransactionCode = payment.AuthorizationTransactionCode;
                            inputPayment.CaptureTransactionId = payment.CaptureTransactionId;
                            inputPayment.CaptureTransactionResult = payment.CaptureTransactionResult;
                            inputPayment.PaymentStatusId = (int)PaymentStatus.Paid;
                        }

                        _reservationService.UpdateReservationPayment(ref inputPayment);

                        if (inputPayment.MsgType == "OK")
                        {
                            #region notification and email
                            ReservationSuccessResponseModel _responseModel = new ReservationSuccessResponseModel();
                            _responseModel = _reservationService.GetPaymentSuccessMessage(inputPayment.PaymentGuid);
                            outputModel.Data = _responseModel;
                            
                            // NotificationCode - WIP
                            //var adminUsers = _reservationService.GetOrgAdminsForNotifAndEmail("RES0007", true, model.OrganizationId, inputPayment.ReservationId ?? 0);
                            //var adminUserIds = _commonSystemAndJobService.GetOrgAdmins(inputReservation.OrganizationId);
                            var adminUsers = _reservationService.GetOrgAdminsForNotifAndEmail("RES0001", true, model.OrganizationId, inputPayment.ReservationId ?? 0);

                            //Reservation Email
                            ReservationEmailResponseModel emailResponseModel = new ReservationEmailResponseModel();
                            emailResponseModel = _reservationService.GetReservationEmailResponse(Convert.ToInt64(inputReservation.ReturnPrimaryId));
                            emailResponseModel.ReservationEmailModel.AdminUserIds = adminUsers.UserListForEmail;
                            emailResponseModel.ReservationEmailModel.UserNotification = true;
                            emailResponseModel.ReservationEmailModel.AdminNotification = true;
                            string templateBody = "";

                            //Notification
                            ReservationNotificationResponseModel notificationResponseModel = new ReservationNotificationResponseModel();
                            notificationResponseModel = _reservationService.GetNotificationResponse(Convert.ToInt64(inputReservation.ReturnPrimaryId), true);
                            notificationResponseModel.NotificationUserDetailModel.AdminUserIds = adminUsers.UserListForNotif;

                            if (inputPayment.TotalAmount > 0)
                            {
                                _notificationViewModelService.SendReservationPaidNotification(notificationResponseModel);

                                templateBody = CommonHelper.RenderPartial("~/Views/EmailTemplates/Reservation/ReservationPaymentSuccess.cshtml", emailResponseModel);
                                _queuedEmailService.SendEmailForReservation(emailResponseModel, "ReservationPaymentSuccess", templateBody, CommonHelper.PpnAdminBcc());
                            }
                            else
                            {
                                _notificationViewModelService.SendReservationNotification(notificationResponseModel);

                                templateBody = CommonHelper.RenderPartial("~/Views/EmailTemplates/Reservation/ReservationSuccess.cshtml", emailResponseModel);
                                _queuedEmailService.SendEmailForReservation(emailResponseModel, "ReservationSuccess", templateBody, CommonHelper.PpnAdminBcc());
                            }
                            
                            #endregion
                        }
                        if (inputPayment.MsgType == "ERROR")
                        {
                            var returndata = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = inputPayment.MsgType, Value = inputPayment.MsgText } }, IsError = true };
                            return returndata;
                        }
                    }

                    catch (Exception ex)
                    {
                        new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "Invalid!", Value = ex.Message } }, IsError = true };
                    }
                    #endregion Payment
                }
                else
                {
                    outputModel.IsError = true;
                    outputModel.Message.Add(new KeyValue() { Key = "", Value = "Billing address is invalid." });
                }
            }
            else //userMustPay = false -> send book only notification
            {
                ReservationSuccessResponseModel _responseModel = new ReservationSuccessResponseModel();
                _responseModel = _reservationService.GetReservationSuccessMessage(Convert.ToString(paymentSummary.ReservationId), user.UserId);
                outputModel.Data = _responseModel;

                var adminUsers = _reservationService.GetOrgAdminsForNotifAndEmail("RES0001", true, model.OrganizationId, paymentSummary.ReservationId);
                //var adminUserIds = _commonSystemAndJobService.GetOrgAdmins(model.OrganizationId);

                ReservationNotificationResponseModel notificationResponseModel = new ReservationNotificationResponseModel();
                notificationResponseModel = _reservationService.GetNotificationResponse(Convert.ToInt64(inputReservation.ReturnPrimaryId), true);
                notificationResponseModel.NotificationUserDetailModel.AdminUserIds = adminUsers.UserListForNotif;
                _notificationViewModelService.SendReservationNotification(notificationResponseModel);

                //Reservation Email
                ReservationEmailResponseModel emailResponseModel = new ReservationEmailResponseModel();
                emailResponseModel = _reservationService.GetReservationEmailResponse(paymentSummary.ReservationId, true);
                emailResponseModel.ReservationEmailModel.AdminUserIds = adminUsers.UserListForEmail;
                emailResponseModel.ReservationEmailModel.UserNotification = true;
                emailResponseModel.ReservationEmailModel.AdminNotification = true;
                string templateBody = CommonHelper.RenderPartial("~/Views/EmailTemplates/Reservation/ReservationSuccess.cshtml", emailResponseModel);
                _queuedEmailService.SendEmailForReservation(emailResponseModel, "ReservationSuccess", templateBody, CommonHelper.PpnAdminBcc());
            }
            return outputModel;
        }

        public CommonResponseModel ModifyReservation(ReservationModificationViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            ReservationDetailModel oldRecord = null;
            if (model.ReservationId > 0)
                oldRecord = _reservationService.GetReservationDetail(model.ReservationId, user.UserId);

            var outputModel = new CommonResponseModel();
            var inputModel = new ReservationModificationModel
            {
                RequestingUserId = user.UserId,
                IsBulkUpdate = model.IsBulkUpdate,
                ReservationId = model.ReservationId,
                StationId = model.StationId,
                ReservationTypeId = model.ReservationTypeId == 0 ? null : model.ReservationTypeId,
                Title = model.Title,
                StartDate = model.StartDate,
                EndDate = model.EndDate,
                Description = model.Description
            };

            _reservationService.ModifyReservation(ref inputModel);
            if (inputModel.MsgType != "OK")
            {
                outputModel.IsError = true;
            }
            else
            {
                //var adminUserIds = _commonSystemAndJobService.GetOrgAdmins(oldRecord.OrganizationId);
                var adminUsers = _reservationService.GetOrgAdminsForNotifAndEmail("RES0002", true, oldRecord.OrganizationId, model.ReservationId);

                ReservationNotificationResponseModel notificationResponseModel = new ReservationNotificationResponseModel();
                notificationResponseModel = _reservationService.GetNotificationResponse(model.ReservationId, model.IsBulkUpdate);
                notificationResponseModel.NotificationUserDetailModel.AdminUserIds = adminUsers.UserListForNotif;
                _notificationViewModelService.SendReservationChangeNotification(notificationResponseModel);

                ReservationEmailResponseModel emailResponseModel = new ReservationEmailResponseModel();
                emailResponseModel = _reservationService.GetReservationEmailResponse(model.ReservationId);
                emailResponseModel.ReservationEmailModel.AdminUserIds = adminUsers.UserListForEmail;
                emailResponseModel.ReservationEmailModel.AdminNotification = true;
                emailResponseModel.ReservationEmailModel.UserNotification = true;
                string templateBody = CommonHelper.RenderPartial("~/Views/EmailTemplates/Reservation/ReservationUpdated.cshtml", emailResponseModel);
                _queuedEmailService.SendEmailForReservation(emailResponseModel, "ReservationUpdated", templateBody, CommonHelper.PpnAdminBcc());
            }
            outputModel.Message.Add(new KeyValue() { Key = "ModifyReservation", Value = inputModel.MsgText });
            return outputModel;
        }
        public CommonResponseModel GetReservationPaymentReport(ReservationPaymentReport_InputViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var outputModel = new CommonResponseModel();

            var inputModel = new ReservationPaymentReport_InputModel();
            inputModel.RequestingUserId = user.UserId;
            inputModel.OrganizationId = model.OrganizationId;
            inputModel.StartDate = model.StartDate;
            inputModel.EndDate = model.EndDate;
            inputModel.IsSettled = model.IsSettled;

            try
            {
                var response = _reservationService.GetReservationPaymentReport(inputModel);
                outputModel.Data = response;
                outputModel.IsError = false;
                outputModel.Message.Add(new KeyValue() { Key = "", Value = "Success" });
            }
            catch (Exception)
            {
                outputModel.IsError = true;
                outputModel.Message.Add(new KeyValue() { Key = "", Value = ConfigurationManager.AppSettings["ExceptionMessage"] });
            }

            return outputModel;
        }
        public CommonResponseModel ReservePublicStation(ReservePublicStationViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var outputModel = new CommonResponseModel();
            var inputModel = new ReservePublicStationModel();
            inputModel.StationId = model.StationId;
            inputModel.UserId = user.UserId;
            inputModel.RootUrl = CommonHelper.GetApiRootUrl();

            _reservationService.ReservePublicStation(ref inputModel);

            if (inputModel.MsgType == "ERROR")
            {
                outputModel.IsError = true;
                outputModel.Message.Add(new KeyValue() { Key = "", Value = inputModel.MsgText });
            }
            else
            {
                outputModel.Data = inputModel.LookupJSON;
                outputModel.IsError = false;
                outputModel.Message.Add(new KeyValue()
                {
                    Key = "",
                    Value = inputModel.MsgText
                });
            }
            return outputModel;
        }

        public CommonResponseModel PaymentSettlementUpdate(SettlementViewModel model, string moduleName)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var outputModel = new CommonResponseModel();
            var inputModel = new PaymentSettlementModel();

            inputModel.RequestingUserId = user.UserId;
            inputModel.PaymentIds = model.ReservationPaymentIds;
            inputModel.Amount = model.Amount;
            inputModel.ModuleName = moduleName;

            inputModel.OrganizationId = model.OrganizationId;
            inputModel.PaidBy = user.UserId;
            inputModel.PaidDate = DateTime.UtcNow;

            inputModel.PaymentStatusId = Convert.ToInt32(PaymentStatus.Paid);
            inputModel.PaymentType = model.PaymentType;

            var guid = Guid.NewGuid().ToString();
            string fileName = string.Empty;
            if (model.File != null)
            {
                fileName = Path.GetFileName(model.File.FileName);
                inputModel.ReferenceFile = string.IsNullOrEmpty(model.File.FileName) ? "" : "/PaymentSettlementReservation/" + guid + fileName;
            }
            inputModel.ReferenceFileCode = guid;

            inputModel.BankName = model.BankName;
            inputModel.BankBranchAddress = model.BankBranchAddress;

            inputModel.AccountName = model.AccountName;
            inputModel.AccountNumber = model.AccountNumber;

            var data = string.IsNullOrEmpty(fileName) || Upload(model.File, guid);
            if (data)
            {
                _reservationService.PaymentSettlementUpdate(ref inputModel);
            }
            else
            {
                inputModel.MsgType = "ERROR";
                inputModel.MsgText = "Error while Uploading file";
            }


            if (inputModel.MsgType == "ERROR")
            {
                outputModel.IsError = true;
                outputModel.Message.Add(new KeyValue() { Key = "", Value = inputModel.MsgText });
            }
            else
            {
                outputModel.IsError = false;
                outputModel.Message.Add(new KeyValue()
                {
                    Key = "",
                    Value = inputModel.MsgText
                });
            }
            return outputModel;
        }

        private bool Upload(HttpPostedFileBase file, string guid)
        {
            try
            {
                if (file.ContentLength > 0)
                {
                    var fileName = Path.GetFileName(file.FileName);
                    var subPath = Path.Combine(HttpContext.Current.Server.MapPath("~/PaymentSettlementReservation/"));
                    if (!Directory.Exists(subPath))
                    {
                        Directory.CreateDirectory(subPath);
                    }
                    var path = Path.Combine(HttpContext.Current.Server.MapPath("~/PaymentSettlementReservation/"), guid + fileName);
                    file.SaveAs(path);
                }

                return true;
            }
            catch (Exception ex)
            {
                return false;
            }

        }

        public CommonResponseModel RefundReservation(ReservationRefundViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var outputModel = new CommonResponseModel();
            //var inputModel = new ReservationRefundModel()
            //{
            //    ReservationPaymentGuid = model.ReservationPaymentGuid,
            //    RequestingUserId = user.UserId,
            //    Amount = model.Amount,
            //    OrganizationId = model.OrganizationId,
            //    ReservationIds = model.ReservationIds
            //};

            string msgType = string.Empty, msgText = string.Empty;
            _billPaymentService.ReservationPaymentRefundCheck(model.ReservationPaymentGuid, model.Amount, model.OrganizationId, out msgType, out msgText);
            if (msgType != "OK")
            {
                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = msgText } };
                return outputModel;
            }

            BillPaymentCardDetailModel data = _billPaymentService.ReservationPaymentCardDetail(model.ReservationPaymentGuid);

            var inputmodel = new RefundPaymentRequest
            {
                MaskedCreditCardNumber = data.MaskedCreditCardNumber,
                AuthorizationTransactionCode = data.AuthorizationTransactionCode,
                CaptureTransactionId = data.CaptureTransactionId,
                PaymentGUID = data.OrderGuid,
                AmountToRefund = Convert.ToDecimal(model.Amount)
            };

            if (data.TotalAmount >= (data.RefundedAmount + model.Amount))
            {
                var payment = _authorizeNetPaymentProcessor.Refund(inputmodel);
                if (payment.Success)
                {
                    var refundModel = new ReservationRefundModel
                    {
                        ReservationPaymentGuid = data.OrderGuid,
                        Amount = model.Amount,
                        RequestingUserId = user.UserId
                    };
                    //_reservationService.RefundReservation(ref refundModel);
                    _reservationService.RefundReservation(ref refundModel);
                    
                    if (refundModel.MsgType != "OK")
                    {
                        ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(refundModel)));
                    }
                    //else
                    //{
                    //    //send notification + email
                    //    var notificationModel = _billPaymentService.GetDetailForEventRefundNotification(model.EventPaymentId, model.PaymentGUID);
                    //    notificationModel.AdminNotification = true;
                    //    _eventNotificationViewModelService.GetDetailForEventRefundNotification(notificationModel);
                    //}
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
            //_reservationService.RefundReservation(ref inputModel);

            //if (inputModel.MsgType == "ERROR")
            //{
            //    outputModel.IsError = true;
            //    outputModel.Message.Add(new KeyValue() { Key = "", Value = inputModel.MsgText });
            //}
            //else if (inputModel.MsgType == "OK")
            //{
            //    outputModel.IsError = false;
            //    outputModel.Message.Add(new KeyValue() { Key = "", Value = inputModel.MsgText });
            //}
            return outputModel;
        }

        public CommonResponseModel ReservationRefundDetailCheck(ReservationRefundCheckViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

            ReservationRefundCheck_SpInputModel input = new ReservationRefundCheck_SpInputModel();
            input.ReservationId = model.ReservationId;
            input.PaymentGUID = model.PaymentGuid;
            input.RequestingUserId = user.UserId;
            input.IsGroupRefund = model.IsGroupRefund;
            input.MsgText = "";
            input.MsgType = "";

            var outputModel = new CommonResponseModel();
            
            string msgType = string.Empty, msgText = string.Empty;
            var refundDetail = _reservationService.ReservationRefundDetailCheck(ref input);
            if (input.MsgType != "OK")
            {
                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue> { new KeyValue { Key = input.MsgType, Value = input.MsgText} };
                return outputModel;
            }
            outputModel.Data = refundDetail;

            return outputModel;
        }

        public CommonResponseModel CancelAndRefundReservation(ReservationRefundCancelViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var outputModel = new CommonResponseModel();

            ReservationRefundCheck_SpInputModel input = new ReservationRefundCheck_SpInputModel();
            input.ReservationId = model.ReservationId;
            input.PaymentGUID = model.PaymentGuid;
            input.RequestingUserId = user.UserId;
            input.IsGroupRefund = model.IsGroupRefund;
            input.MsgText = "";
            input.MsgType = "";

            var refundDetail = _reservationService.ReservationRefundDetailCheck(ref input);

            if (input.MsgType != "OK")
            {
                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue> { new KeyValue { Key = input.MsgType, Value = input.MsgText } };
                return outputModel;
            }

            BillPaymentCardDetailModel cardDetail = _billPaymentService.ReservationPaymentCardDetail(model.PaymentGuid);

            //db update
            var refundModel = new ReservationRefundPayment_SpInputModel
            {
                PaymentGuid = cardDetail.OrderGuid,
                ReservationId = model.ReservationId,
                OrganizationId = cardDetail.OrganizationId ?? 0,
                RefundAmount = model.RefundAmount ?? 0,
                RequestingUserId = user.UserId,
                IsSeriesRefund = model.IsGroupRefund,
                MsgText = "",
                MsgType = ""
            };

            // get notification and emailmodel before deleting
            //var adminUserIds = _commonSystemAndJobService.GetOrgAdmins(cardDetail.OrganizationId ?? 0);
            var adminUsers = _reservationService.GetOrgAdminsForNotifAndEmail("RES0008", true, cardDetail.OrganizationId ?? 0, model.ReservationId);

            ReservationNotificationResponseModel notificationResponseModel = new ReservationNotificationResponseModel();
            ReservationEmailResponseModel emailResponseModel = new ReservationEmailResponseModel();

            try
            {
                notificationResponseModel = _reservationService.GetNotificationResponse(refundModel.ReservationId, refundModel.IsSeriesRefund);
                emailResponseModel = _reservationService.GetReservationEmailResponse(refundModel.ReservationId, refundModel.IsSeriesRefund);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
            }

            // cancel & refund - db update
            _reservationService.CancelAndRefundReservationPayment(ref refundModel);

            if (refundModel.MsgType != "OK")
            {
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(refundModel)));
                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = refundModel.MsgText } };
                return outputModel;
            }

            var inputModel = new RefundPaymentRequest
            {
                MaskedCreditCardNumber = cardDetail.MaskedCreditCardNumber,
                AuthorizationTransactionCode = cardDetail.AuthorizationTransactionCode,
                CaptureTransactionId = cardDetail.CaptureTransactionId,
                PaymentGUID = cardDetail.OrderGuid,
                AmountToRefund = Convert.ToDecimal(model.RefundAmount)
            };
            
            if (cardDetail.TotalAmount >= (cardDetail.RefundedAmount + model.RefundAmount))
            {
                var payment = new RefundPaymentResult();
                var zeroRefundCase = false;

                if (cardDetail.TotalAmount == 0 && model.RefundAmount == 0)
                {
                    zeroRefundCase = true;
                }
                else
                {
                    payment = _authorizeNetPaymentProcessor.Refund(inputModel);
                }

                if (payment.Success || zeroRefundCase == true)
                {
                    outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = refundModel.MsgText } };

                    //send notification and email
                    try
                    {
                        notificationResponseModel.NotificationUserDetailModel.AdminUserIds = adminUsers.UserListForNotif;
                        _notificationViewModelService.SendReservationCancelNotification(notificationResponseModel);
                    
                        emailResponseModel.ReservationEmailModel.AdminUserIds = adminUsers.UserListForEmail;
                        emailResponseModel.ReservationEmailModel.AdminNotification = true;
                        emailResponseModel.ReservationEmailModel.UserNotification = true;
                        emailResponseModel.IsRefundCase = true;
                        emailResponseModel.ReservationPaymentEmailModel.CurrentRefundedAmount = inputModel.AmountToRefund;
                        string templateBody = CommonHelper.RenderPartial("~/Views/EmailTemplates/Reservation/ReservationCancel.cshtml", emailResponseModel);
                        _queuedEmailService.SendEmailForReservation(emailResponseModel, "ReservationCancel", templateBody, CommonHelper.PpnAdminBcc());
                    }
                    catch (Exception ex)
                    {
                        ErrorSignal.FromCurrentContext().Raise(ex);
                    }
                }
                else
                {
                    outputModel.IsError = true;
                    outputModel.Message = payment.Errors.Select(item => new KeyValue { Value = item }).ToList();
                    //rollback
                    _reservationService.ReservationCancelRollBack(refundModel.ReservationId, refundModel.IsSeriesRefund, refundModel.PaymentGuid);
                }
            }
            else
            {
                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Refund amount is greater than paid amount" } };
                //rollback
                _reservationService.ReservationCancelRollBack(refundModel.ReservationId, refundModel.IsSeriesRefund, refundModel.PaymentGuid);
            }
            return outputModel;
        }

    }
}