using System;
using System.Configuration;
using System.Dynamic;
using System.Linq;
using PPN.API.Helper;
using PPN.API.Plugins.Payments.AuthorizeNet;
using PPN.API.ViewModelService.Notification;
using PPN.Entities.StoredProcedures.Models;
using PPN.Entities.StoredProcedures.Models.Org;
using PPN.Entities.StoredProcedures.Models.Payment;
using PPN.Service.Common;
using PPN.Service.Organization;
using PPN.Service.Payment;
using Quartz;

namespace PPN.API.Job
{
    [DisallowConcurrentExecution]
    public class OrgMembershipBillTobeGeneratedJob : IJob
    {
        private readonly IOrgMembershipService _orgMembershipService;
        private readonly IOrgMembershipNotificationViewModelService _membershipNotificationViewModelService;
        public OrgMembershipBillTobeGeneratedJob(IOrgMembershipService membershipService, IOrgMembershipNotificationViewModelService orgMembershipNotificationViewModelService)
        {
            _orgMembershipService = membershipService;
            _membershipNotificationViewModelService = orgMembershipNotificationViewModelService;
        }

        public void Execute(IJobExecutionContext context)
        {
            var enableQueuedEmailJob = ConfigurationManager.AppSettings["OrgMembershipBillJob"];
            if (enableQueuedEmailJob != "true")
            {
                return;
            }
            var licenseTobeRenewed = _orgMembershipService.OrgMembershipBillTobeGenerated();
            foreach (var item in licenseTobeRenewed)
            {
                var inputmodel = new OrgMembershipBillGenerateInputModel { OrgMembershipRegistrationId = item.Id };
                _orgMembershipService.OrgMembershipBillGenerate(ref inputmodel);
                //Send Email Notification to organization
                if (inputmodel.MsgType == "OK")
                {
                    var billid = Convert.ToInt32(inputmodel.ReturnPrimaryID);
                    var data = _orgMembershipService.OrgMembershipBillDetail(billid, null);
                    if (data != null)
                    {
                        //Send Email & notificaiton
                        _membershipNotificationViewModelService.OrgMembershipBillReadyNotify(data);
                    }
                    else
                    {
                        LogWriter.WriteLogToFile("OrgMembershipBillTobeGeneratedJob_Error.txt", "Error Id" + item.Id + " MsgText:" + "Null data in get data from ReturnPrimaryId:" + inputmodel.ReturnPrimaryID);
                    }

                }
                else
                {
                    LogWriter.WriteLogToFile("OrgMembershipBillTobeGeneratedJob_Error.txt", "Error Id" + item.Id + " MsgText:" + inputmodel.MsgText);
                }
            }
        }
    }
    [DisallowConcurrentExecution]
    public class OrgMembershipBillAutoCaptureAndDueNotify : IJob
    {
        private readonly IOrgMembershipService _orgMembershipService;
        private readonly IOrgMembershipNotificationViewModelService _membershipNotificationViewModelService;
        private readonly ICommonService _commonService;
        private readonly AuthorizeNetPaymentProcessorV2 _authorizeNetPaymentProcessorV2;
        public OrgMembershipBillAutoCaptureAndDueNotify(IOrgMembershipService membershipService,
            IOrgMembershipNotificationViewModelService orgMembershipNotificationViewModelService, ICommonService commonService)
        {
            _orgMembershipService = membershipService;
            _membershipNotificationViewModelService = orgMembershipNotificationViewModelService;
            _commonService = commonService;
            _authorizeNetPaymentProcessorV2 = new AuthorizeNetPaymentProcessorV2();
        }
        public void Execute(IJobExecutionContext context)
        {
            var enableQueuedEmailJob = ConfigurationManager.AppSettings["OrgMembershipAutoCaptureAndDueNotify"];
            if (enableQueuedEmailJob != "true")
            {
                return;
            }
            var membershipTobePaid = _orgMembershipService.OrgMembershipBillTobePaid();
            foreach (var item in membershipTobePaid)
            {
                if (item.HasCreditCard == false && item.EnableAutoPayment == true)
                {
                    var data = _orgMembershipService.OrgMembershipBillDetail(item.Id, null);
                    _membershipNotificationViewModelService.OrgMembershipBillDueNotify(data);
                    _orgMembershipService.OrgMembershipBillNotifyUpdate(item.Id, true);
                }
                else if (item.HasCreditCard == true && item.EnableAutoPayment == true)
                {
                    #region AutoPaymentandNotificaiton
                    var data = _orgMembershipService.OrgMembershipBillDetail(item.Id, null);
                    if (data != null)
                    {
                        var input = new CardNumber_GetInput { UserId = data.UserId, IsSystemRequest = true };
                        var currentCard = _commonService.GetCardNumber(ref input);
                        if (currentCard != null)
                        {

                            var totalamount = data.BillTotalAmt;
                            if (totalamount > 0 && data.TCandCCPaidByPlayer)
                            {
                                totalamount = totalamount + data.CreditCardFee + data.TransactionFee;
                            }
                            var orgMembershipPayment = new OrgMembershipPayment_SpInputModel
                            {
                                CardType = currentCard.CardType,
                                CardName = currentCard.CardName,
                                MaskedCreditCardNumber = currentCard.MaskedCreditCardNumber,
                                PaymentMethodSystemName = "CreditCard",
                                CardNumber = currentCard.CardNumber,
                                CardCvv2 = currentCard.CardCvv2,
                                CardExpirationMonth = currentCard.CardExpirationMonth,
                                CardExpirationYear = currentCard.CardExpirationYear,
                                PaidAmount = totalamount,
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
                                _orgMembershipService.OrgMembershipPaymentUpdate(ref orgMembershipPayment);
                            }
                            catch (Exception ex)
                            {
                                LogWriter.WriteLogToFile("OrgMembershipBillAutoCaptureAndDueNotify_Error.txt", "Error Id" + item.Id + " OrgMembershipPaymentUpdateError:" + ex.Message + ex.StackTrace);
                                continue;
                            }

                            if (orgMembershipPayment.MsgType == "ERROR")
                            {
                                LogWriter.WriteLogToFile("OrgMembershipBillAutoCaptureAndDueNotify_Error.txt", "Error Id" + item.Id + " OrgMembershipPaymentUpdateError:" + orgMembershipPayment.MsgText);
                                continue;
                            }
                            if (orgMembershipPayment.PaidAmount > 0)
                            {
                                var creditcarddetails = _orgMembershipService.OrgMembershipPaymentCardDetail(Convert.ToInt32(orgMembershipPayment.ReturnPrimaryID), orgMembershipPayment.PaymentGUID);
                                if (creditcarddetails == null)
                                {
                                    LogWriter.WriteLogToFile("OrgMembershipBillAutoCaptureAndDueNotify_Error.txt", "Error Id" + item.Id + " OrgMembershipPaymentUpdateError:creditcarddetails == null" + orgMembershipPayment.MsgText);
                                    continue;
                                }

                                var payment = _authorizeNetPaymentProcessorV2.ProcessPayment(creditcarddetails);
                                if (payment.Success)
                                {
                                    orgMembershipPayment.OrgMembershipPaymentId = Convert.ToInt32(orgMembershipPayment.ReturnPrimaryID);
                                    orgMembershipPayment.AuthorizationTransactionCode = payment.AuthorizationTransactionCode ?? payment.CaptureTransactionId;
                                    orgMembershipPayment.AuthorizationTransactionId = payment.AuthorizationTransactionId;
                                    orgMembershipPayment.PaymentStatusId = (int)PaymentStatus.Paid;
                                    _orgMembershipService.OrgMembershipPaymentUpdate(ref orgMembershipPayment);

                                    var notificationModel = new PaymentCommonEmailAndPushNotificationModel
                                    {
                                        FullName = data.PlayerName,
                                        PaidDate = (orgMembershipPayment.PaidDate != null) ? Convert.ToDateTime(orgMembershipPayment.PaidDate).ToShortDateString() : "",
                                        PaidAmount = creditcarddetails.TotalAmount.ToString(),
                                        UserId = data.UserId,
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
                                    _membershipNotificationViewModelService.OrgMembershipPaymentSuccessNotification(notificationModel);
                                }

                                else
                                {
                                    var errortxt = "Payment Error!";
                                    if (payment.Errors != null && payment.Errors.Any())
                                        errortxt = string.Join(",", payment.Errors.ToArray());
                                    try
                                    {
                                        _orgMembershipService.OrgMembershipPaymentErrorLog(Convert.ToInt32(orgMembershipPayment.ReturnPrimaryID), errortxt, data.UserId);
                                    }
                                    catch (Exception ex)
                                    {
                                        LogWriter.WriteLogToFile("OrgMembershipBillAutoCaptureAndDueNotify_Error.txt", "Error Id" + item + " Message:" + ex.InnerException.Message.ToString());
                                    }

                                    _membershipNotificationViewModelService.OrgMembershipBillPaymentFailedNotify(data);
                                    //   if(data.BillDueDate<=)
                                    _orgMembershipService.OrgMembershipBillNotifyUpdate(item.Id, true);
                                }
                            }
                        }
                        else
                        {
                            LogWriter.WriteLogToFile("OrgMembershipBillAutoCaptureAndDueNotify_Error.txt", "Error Id" + item.Id + " MsgText:" + "cardNumber not found in getdetail but in list");
                        }
                    }
                    else
                    {
                        LogWriter.WriteLogToFile("OrgMembershipBillAutoCaptureAndDueNotify_Error.txt", "Error Id" + item.Id + " MsgText:" + "Membership not found in getdetail but in list");
                    }
                    #endregion
                }
            }
        }
    }
}