using System;
using System.Configuration;
using System.Linq;
using PPN.API.Helper;
using PPN.API.Plugins.Payments.AuthorizeNet;
using PPN.API.ViewModelService.Notification;
using PPN.Entities.StoredProcedures.Models;
using PPN.Entities.StoredProcedures.Models.License;
using PPN.Entities.StoredProcedures.Models.Payment;
using PPN.Service.Common;
using PPN.Service.License;
using PPN.Service.Payment;
using Quartz;

namespace PPN.API.Job
{

    [DisallowConcurrentExecution]
    public class OrgLicenseBillTobeRenewedJob : IJob
    {
        private readonly ILicenseService _orgLicenseService;
        private readonly ILicenseNotificationViewModelService _licenseNotificationViewModelService;
        public OrgLicenseBillTobeRenewedJob(ILicenseService orgLicenseService, ILicenseNotificationViewModelService licenseNotificationViewModelService)
        {
            _orgLicenseService = orgLicenseService;
            _licenseNotificationViewModelService = licenseNotificationViewModelService;
        }

        public void Execute(IJobExecutionContext context)
        {
            var enableQueuedEmailJob = ConfigurationManager.AppSettings["OrgLicenseBillJob"];
            if (enableQueuedEmailJob != "true")
            {
                return;
            }
            var licenseTobeRenewed = _orgLicenseService.GetOrgLicenseBillToBeRenewed();
            foreach (var item in licenseTobeRenewed)
            {
                var inputmodel = new OrgLicenseBillGenerateModel { OrgLicenseId = item.Id };
                _orgLicenseService.OrgLicenseBillGenerate(ref inputmodel);
                if (inputmodel.MsgType == "OK")
                {
                    var billId = Convert.ToInt32(inputmodel.ReturnPrimaryID);
                    var data = _orgLicenseService.OrgLicenseBillDetail(billId, null);
                    if (data != null)
                    {
                        _licenseNotificationViewModelService.OrgLicenseBillReadyNotify(data);
                    }
                    else
                    {
                        LogWriter.WriteLogToFile("OrgLicenseBillTobeRenewedJob_Error.txt", "Error Id" + item.Id + " MsgText:" + "Null data in get data from ReturnPrimaryId:" + inputmodel.ReturnPrimaryID);
                    }
                }
                else
                {
                    LogWriter.WriteLogToFile("OrgLicenseBillTobeRenewedJob_Error.txt", "Error Id" + item.Id + " MsgText:" + inputmodel.MsgText);
                }
            }
        }
    }

    [DisallowConcurrentExecution]
    public class OrgLicenseBillAutoCaptureAndDueNotifyJob : IJob
    {
        private readonly ILicenseService _orgLicenseService;
        private readonly ILicenseNotificationViewModelService _licenseNotificationViewModelService;
        private readonly ICommonService _commonService;
        private readonly AuthorizeNetPaymentProcessorV2 _authorizeNetPaymentProcessorV2;
        public OrgLicenseBillAutoCaptureAndDueNotifyJob(ILicenseService orgLicenseService,
            ILicenseNotificationViewModelService licenseNotificationViewModelService,
            ICommonService commonService)
        {
            _orgLicenseService = orgLicenseService;
            _licenseNotificationViewModelService = licenseNotificationViewModelService;
            _commonService = commonService;
            _authorizeNetPaymentProcessorV2 = new AuthorizeNetPaymentProcessorV2();
        }
        public void Execute(IJobExecutionContext context)
        {
            var enableQueuedEmailJob = ConfigurationManager.AppSettings["OrgLicenseBillJob"];

            LogWriter.WriteLogToFile("OrgLicenseBillAutoCaptureAndDueNotify_Log.txt", "billToBePaid Id"+ DateTime.UtcNow);
            if (enableQueuedEmailJob != "true")
            {
                return;
            }
            var billToBePaid = _orgLicenseService.OrgLicenseBillTobePaid();
            foreach (var item in billToBePaid)
            {
                LogWriter.WriteLogToFile("OrgLicenseBillAutoCaptureAndDueNotify_Log.txt", "billToBePaid Id" + item.Id + " HasCreditCard" + item.HasCreditCard + " --" + DateTime.UtcNow);
                if (item.HasCreditCard == false)
                {
                    var data = _orgLicenseService.OrgLicenseBillDetail(item.Id, null);
                    _licenseNotificationViewModelService.OrgLicenseBillDueNotify(data);
                    _orgLicenseService.OrgLicenseBillNotifyUpdate(item.Id, true);
                }
                else
                {
                    #region AutoPaymentandNotificaiton
                    var data = _orgLicenseService.OrgLicenseBillDetail(item.Id, null);
                    if (data != null)
                    {
                        var input = new OrgCardNumber_GetInput { OrganizationId = data.OrgLicenseBillDetail.OrganizationId, IsSystemRequest = true, ShowPrimaryOnly = true };

                        var currentCard = _commonService.GetOrgCardNumber(ref input); ;
                        if (currentCard != null)
                        {
                            OrgLicensePaymentSpModel orgLicensePayment;
                            try
                            {
                                orgLicensePayment = new OrgLicensePaymentSpModel
                                {
                                    OrganizationId = data.OrgLicenseBillDetail.OrganizationId,
                                    CardType = currentCard.CardType,
                                    CardName = currentCard.CardName,
                                    MaskedCreditCardNumber = currentCard.MaskedCreditCardNumber,
                                    PaymentMethodSystemName = "CreditCard",
                                    CardNumber = currentCard.CardNumber,
                                    CardCvv2 = currentCard.CardCvv2,
                                    CardExpirationMonth = currentCard.CardExpirationMonth,
                                    CardExpirationYear = currentCard.CardExpirationYear,
                                    BillTotal = data.OrgLicenseBillDetail.TotalAmount,
                                    PaidBy = data.OrgLicenseBillDetail.OrgOwnerId,
                                    Remarks = "",
                                    PaymentStatusId = (int)PaymentStatus.Pending,
                                    PaidDate = DateTime.UtcNow,
                                    BillingAddressId = currentCard.BillingAddressId,
                                    OrgLicenseBillIds = item.Id.ToString(),
                                    PaymentGUID = string.Empty,
                                    ReturnPrimaryID = string.Empty,
                                    MsgText = string.Empty,
                                    MsgType = string.Empty
                                };

                                _orgLicenseService.OrgLicensePaymentUpdate(ref orgLicensePayment);
                            }
                            catch (Exception ex)
                            {
                                _orgLicenseService.RollBackOrgLicensePayment(item.Id);
                                LogWriter.WriteLogToFile("OrgLicenseBillAutoCaptureAndDueNotify_Error.txt", "Error Id" + item.Id + " OrgMembershipPaymentUpdateError:" + ex.Message??"" + ex.StackTrace??"");
                                continue;
                            }

                            if (orgLicensePayment.MsgType == "ERROR")
                            {
                                LogWriter.WriteLogToFile("OrgLicenseBillAutoCaptureAndDueNotify_Error.txt", "Error Id" + item.Id + " OrgLicensePaymentUpdateError:" + orgLicensePayment.MsgText);
                                continue;
                            }
                            if (orgLicensePayment.BillTotal > 0)
                            {
                                var creditcarddetails = _orgLicenseService.OrgLicensePaymentCardDetail(Convert.ToInt32(orgLicensePayment.ReturnPrimaryID), orgLicensePayment.PaymentGUID);
                                if (creditcarddetails == null)
                                {
                                    LogWriter.WriteLogToFile("OrgLicenseBillAutoCaptureAndDueNotify_Error.txt", "Error Id" + item.Id + " OrgLicensePaymentUpdateError:creditcarddetails == null" + orgLicensePayment.MsgText);
                                    continue;
                                }

                                var payment = _authorizeNetPaymentProcessorV2.ProcessPayment(creditcarddetails);
                                if (payment.Success)
                                {
                                    orgLicensePayment.OrgLicensePaymentId = Convert.ToInt32(orgLicensePayment.ReturnPrimaryID);

                                    if (!string.IsNullOrEmpty(payment.AuthorizationTransactionCode))
                                        orgLicensePayment.AuthorizationTransactionCode = payment.AuthorizationTransactionCode;
                                    else
                                        orgLicensePayment.AuthorizationTransactionCode = payment.CaptureTransactionId;

                                    orgLicensePayment.PaymentStatusId = (int)PaymentStatus.Paid;
                                    _orgLicenseService.OrgLicensePaymentUpdate(ref orgLicensePayment);

                                    var notificationModel = new PaymentCommonEmailAndPushNotificationModel
                                    {
                                        FullName = data.OrgLicenseBillDetail.FullName,
                                        PaidDate = (orgLicensePayment.PaidDate != null) ? Convert.ToDateTime(orgLicensePayment.PaidDate).ToShortDateString() : "",
                                        PaidAmount = CommonHelper.GetUsdAmount(creditcarddetails.TotalAmount),
                                        UserId = data.OrgLicenseBillDetail.OrgOwnerId,
                                        Email = data.OrgLicenseBillDetail.OrgEmail,
                                        ConfirmationCode = (!string.IsNullOrEmpty(payment.AuthorizationTransactionCode)) ? payment.AuthorizationTransactionCode : payment.CaptureTransactionId,
                                        MaskedCreditCardNumber = orgLicensePayment.MaskedCreditCardNumber,
                                        Title = creditcarddetails.Title,
                                        AdminNotification = true,
                                        // CardType = creditcarddetails.
                                        Parms = data,//new ExpandoObject(),
                                        OrgId = data.OrgLicenseBillDetail.OrganizationId,
                                        OrganizationName = data.OrgLicenseBillDetail.OrganizationName
                                    };
                                    _licenseNotificationViewModelService.OrgLicensePaymentSuccessNotification(notificationModel);

                                }
                                else
                                {
                                    _licenseNotificationViewModelService.OrgLicenseBillPaymentFailedNotify(data);
                                    _orgLicenseService.OrgLicenseBillNotifyUpdate(item.Id, true);
                                    _orgLicenseService.RollBackOrgLicensePayment(item.Id);
                                }
                            }

                        }
                        else
                        {
                            LogWriter.WriteLogToFile("OrgLicenseBillAutoCaptureAndDueNotify_Error.txt", "Error Id" + item.Id + " MsgText:" + "cardNumber not found in getdetail but in list " + DateTime.UtcNow);
                        }
                    }
                    else
                    {
                        LogWriter.WriteLogToFile("OrgLicenseBillAutoCaptureAndDueNotify_Error.txt", "Error Id" + item.Id + " MsgText:" + "License not found in getdetail but in list" + DateTime.UtcNow);
                    }
                    #endregion
                }
            }
        }
    }

    [DisallowConcurrentExecution]
    public class OrgLicenseDowngradeToBasicJob : IJob
    {
        private readonly ILicenseService _orgLicenseService;
        private readonly ILicenseNotificationViewModelService _licenseNotificationViewModelService;
        public OrgLicenseDowngradeToBasicJob(ILicenseService orgLicenseService, ILicenseNotificationViewModelService licenseNotificationViewModelService)
        {
            _orgLicenseService = orgLicenseService;
            _licenseNotificationViewModelService = licenseNotificationViewModelService;
        }

        public void Execute(IJobExecutionContext context)
        {
            var enableQueuedEmailJob = ConfigurationManager.AppSettings["OrgLicenseBillJob"];
            if (enableQueuedEmailJob != "true")
            {
                return;
            }

            var licenses = _orgLicenseService.OrgLicenseToBeDowngraded();
            if (licenses.Any())
            {
                foreach (var license in licenses)
                {
                    var inputModel = new OrgLicenseDowngradeModel()
                    {
                        OrganizationId = license.OrganizationId
                    };
                    _orgLicenseService.DowngradeToBasic(ref inputModel);
                    if (inputModel.MsgType == "OK")
                    {
                        _licenseNotificationViewModelService.OrgLicenseDowngradedNotify(license);
                    }
                    else
                    {
                        LogWriter.WriteLogToFile("OrgLicenseDowngrade.txt", inputModel.MsgText);
                    }
                }
            }
        }
    }
}