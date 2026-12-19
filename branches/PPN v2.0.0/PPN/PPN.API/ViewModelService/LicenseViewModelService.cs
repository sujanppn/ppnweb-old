using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Net;
using System.Threading;
using Elmah;
using Microsoft.AspNet.Identity;
using Newtonsoft.Json;
using PPN.API.Helper;
using PPN.API.Plugins.Payments.AuthorizeNet;
using PPN.API.ViewModel;
using PPN.API.ViewModel.License;
using PPN.Entities.Models;
using PPN.Entities.StoredProcedures.Models;
using PPN.Entities.StoredProcedures.Models.License;
using PPN.Entities.StoredProcedures.Models.Payment;
using PPN.Service;
using PPN.Service.Common;
using PPN.Service.License;
using PPN.Service.Notification;
using PPN.Service.Payment;
using PPN.API.ViewModelService.Notification;
using System.Net.Http;
using System.Net.Http.Headers;
using NReco.PdfGenerator;

namespace PPN.API.ViewModelService
{
    public interface ILicenseViewModelService
    {
        CommonResponseModel OrganizationActiveLicenseGet(int orgId, ref bool shouldBeSuspended, bool roleCheck = true);
        CommonResponseModel GetOrgLicenseBill(OrgLicenseBillGetInputViewModel model);
        CommonResponseModel GetOrgLicensePayment(OrgLicensePaymentGetInputViewModel model);
        CommonResponseModel OrgLicenseBillPayment(OrgLicenseBillPaymentInputViewModel model);
        CommonResponseModel GetLicenseType(string userType, int organizationId = 0);
        CommonResponseModel PPNPackageGet();
        CommonResponseModel SaveOrgLicenseWithPackage(OrganizationLicenseSetupWizardViewModel model);
        CommonResponseModel PlayerLicenseAdd(PlayerLicenseAddViewModel model);
        CommonResponseModel OrgActivePlayerCountGet(int orgId);
        CommonResponseModel UpdateLicense(OrgLicenseUpdateViewModel model);
        CommonResponseModel GetOrgLicenseList(string orgName = "", bool havingLicenseOnly = true);
        CommonResponseModel ViewLicenseHistory(int orgId);
        CommonResponseModel GetLicenseFee(int licenseTypeId = 0);
        CommonResponseModel UpdateLicenseFee(LicenseFee model);
        CommonResponseModel AssignLicenseToPlayer(AssignLicenseToPlayerViewModel model);
        CommonResponseModel PlayerLicenseGet();
        CommonResponseModel LinkLicenseToOrganization(LinkLicenseToOrganizationViewModel model);
        CommonResponseModel CancelLicense(int playerLicenseId);
        CommonResponseModel GetLicenseDetailByOrgId(int orgId, out bool isTeamLicense);
        CommonResponseModel ChangeLicenseType(OrgLicenseWithPackageGetModel model, bool isUpdateOnly);

        CommonResponseModel ChangeLicenseTypeAdvance(OrgLicenseWithPackageGetModel model, bool isUpdateOnly);



        CommonResponseModel OrgLicenseNextBillPrview(OrgLicenseNextBillPrviewInputViewModel model);
        CommonResponseModel OrgLicenseChangeUpgradePayment(OrgLicenseUpgradePaymentInputViewModel model);

        /// <summary>
        /// Generate Organization License Pending Bills
        /// </summary>
        /// <returns>Commo ResponseModel</returns>
        CommonResponseModel GetLicensePendingBills(string orgName);
        CommonResponseModel CancelOrgLicense(int licenseId, bool isSystemRequest = false);
        CommonResponseModel GetLicensePaidBills();
        CommonResponseModel PayBill(OrgLicensePendingBillPayViewModel model);
        //CommonResponseModel UpdatePaidBill(OrgLicenseUpdatePaidBillViewModel model);
        CommonResponseModel OrgLicenseBillInvoiceDetail(int orgLicenseBillId);
        HttpResponseMessage OrgLicenseBillInvoiceDownload(int orgLicenseBillId);
        CommonResponseModel ExtendTrial(OrgTrialLicenseExtendViewModel model);
        CommonResponseModel GetPlayerListHavingLicense(PlyerHaveLicenseGetViewModel model);

        CommonResponseModel GetAdvanceLicenseDetailByOrgId(int orgId);
    }
    public class LicenseViewModelService : ILicenseViewModelService
    {
        private readonly CustomUserManager _userManager;
        private readonly ILicenseService _licenseService;
        private readonly IAddressServiceSp _addressServiceSp;
        private readonly IBillPaymentViewModelService _billPaymentViewModelService;
        private readonly ICommonService _commonService;
        private readonly IBillPaymentService _billPaymentService;
        private readonly AuthorizeNetPaymentProcessorV2 _authorizeNetPaymentProcessor;
        private readonly IQueuedEmailSpService _queuedEmailService;
        private readonly INotificationViewModelService _notificationViewModelService;
        private readonly ILicenseNotificationViewModelService _licenseNotificationViewModelService;

        public LicenseViewModelService(ILicenseService licenseService, IAddressServiceSp addressServiceSp,
            IBillPaymentViewModelService billPaymentViewModelService, ICommonService commonService, IBillPaymentService billPaymentService,
            INotificationViewModelService notificationViewModelService, IQueuedEmailSpService queuedEmailService,
            ILicenseNotificationViewModelService licenseNotificationViewModelService)
        {
            _userManager = Startup.UserManagerFactory();
            _addressServiceSp = addressServiceSp;
            _licenseService = licenseService;
            _billPaymentViewModelService = billPaymentViewModelService;
            _commonService = commonService;
            _billPaymentService = billPaymentService;
            _authorizeNetPaymentProcessor = new AuthorizeNetPaymentProcessorV2();
            _queuedEmailService = queuedEmailService;
            _notificationViewModelService = notificationViewModelService;
            _licenseNotificationViewModelService = licenseNotificationViewModelService;
        }

        public CommonResponseModel OrganizationActiveLicenseGet(int orgId, ref bool shouldBeSuspended, bool roleCheck = false)
        {
            var returnModel = new CommonResponseModel { Message = new List<KeyValue>(), IsError = false };
            var user = _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name).Result;
            returnModel.Data = _licenseService.OrganizationActiveLicenseGet(orgId, user.UserId, ref shouldBeSuspended, roleCheck);
            return returnModel;
        }
        public CommonResponseModel GetOrgLicenseBill(OrgLicenseBillGetInputViewModel model)
        {
            var returnModel = new CommonResponseModel { Message = new List<KeyValue>(), IsError = false };
            try
            {
                var user = _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name).Result;
                var data = new OrgLicenseBillGetInputModel
                {
                    OrganizationId = model.OrganizationId,
                    RequestingUserId = user.UserId,
                    PaidBillOnly = model.PaidBillOnly,
                    DueBillOnly = model.DueBillOnly,
                    PageNumber = model.PageNumber ?? 1,
                    PageSize = model.PageSize ?? 20,
                    ShowAll = model.ShowAll,
                    FromDate = model.FromDate,
                    ToDate = model.ToDate,
                    LicenseAmount = model.Amount
                };
                returnModel.Data = _licenseService.GetOrgLicenseBill(data);
            }
            catch (Exception ex)
            {
                returnModel.IsError = true;
                returnModel.Message.Add(new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() });
                ErrorSignal.FromCurrentContext().Raise(ex);
            }
            return returnModel;
        }

        public CommonResponseModel GetOrgLicensePayment(OrgLicensePaymentGetInputViewModel model)
        {
            var returnModel = new CommonResponseModel { Message = new List<KeyValue>(), IsError = false };
            try
            {
                var user = _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name).Result;
                var data = new OrgLicensePaymentGetInputModel
                {
                    OrganizationId = model.OrganizationId,
                    RequestingUserId = user.UserId,
                    IncludePendingPayment = model.IncludePendingPayment,
                    PageNumber = model.PageNumber ?? 1,
                    PageSize = model.PageSize ?? 20,
                    ShowAll = model.ShowAll,
                    FromDate = model.FromDate,
                    ToDate = model.ToDate,
                    LicenseAmount = model.Amount
                };
                returnModel.Data = _licenseService.GetOrgLicensePayment(data);
            }
            catch (Exception ex)
            {
                returnModel.IsError = true;
                returnModel.Message.Add(new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() });
                ErrorSignal.FromCurrentContext().Raise(ex);
            }
            return returnModel;
        }

        public CommonResponseModel OrgLicenseBillPayment(OrgLicenseBillPaymentInputViewModel model)
        {
            var outputModel = new CommonResponseModel();
            var user = _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name).Result;
            var setupSuccessModel = new OrgSetupWizardSuccessModel();

            var billids = model.OrgLicenseBillIds;
            var billinput = new OrgLicenseBillTotalGetInputModel
            {
                RequestingUserId = user.UserId,
                PaymentMethodSystemName = "CreditCard",
                OrgLicenseBillIds = billids
            };

            var cardInput = new OrgCardNumber_GetInput();
            //cardInput.UserId = user.UserId;
            cardInput.RequestingUserId = user.UserId;
            cardInput.CardId = model.CardId;
            cardInput.OrganizationId = model.OrganizationId;
            CardNumberModel cardNumberOutput = null;

            if (model.CardId != null && model.CardId > 0)
            {
                if(model.IsTeamLicenseBillPayment != true)
                {
                    cardNumberOutput = _billPaymentService.GetOrgCardNumber(ref cardInput).FirstOrDefault();
                }
                else
                {
                    var data = new CardNumber_GetInput { UserId = user.UserId, RequestingUserId = user.UserId };
                    cardNumberOutput = _billPaymentService.GetCardNumber(ref data);
                }

                if (cardNumberOutput == null || string.IsNullOrEmpty(cardNumberOutput.CardNumber))
                {
                    outputModel.IsError = true;
                    outputModel.Message.Add(new KeyValue()
                    {
                        Key = "",
                        Value = "Invalid Card Details"
                    });
                    return outputModel;
                }
                model.BillingAddressId = cardNumberOutput.BillingAddressId;
            }
            var billdetail = _licenseService.OrgLicenseBillTotalGet(ref billinput);
            if (billdetail != null && billdetail.BillTotal > 0)
            {
                if (model.BillingAddressId == null || model.BillingAddressId <= 0)
                {
                    model.BillingAddressId = billdetail.BillingAddressId;
                }
                OrgLicensePaymentCardInputViewModel paymentModel = null;
                if (cardNumberOutput == null)
                {
                    paymentModel = new OrgLicensePaymentCardInputViewModel
                    {
                        CreditCardNumber = model.CreditCardNumber,
                        CardExpirationMonth = model.CardExpirationMonth,
                        CardExpirationYear = model.CardExpirationYear,
                        CardCvv2 = model.CardCvv2,
                        BillingAddressId = model.BillingAddressId,
                        CardName = model.CardName,
                        PaymentMethodSystemName = "CreditCard",
                        BillTotal = billdetail.CheckOutPrice,
                        OrganizationId = model.OrganizationId,
                        OrgLicenseBillIds = billids,
                        OrgLicensePaymentId = billdetail.OrgLicensePaymentId,
                        SaveCreditCard = model.SaveCreditCard,
                        CardType = CreditCardUtility.GetCardTypeFromNumber(model.CreditCardNumber).ToString()
                    };
                }
                else
                {
                    paymentModel = new OrgLicensePaymentCardInputViewModel
                    {
                        CreditCardNumber = EncryptionHelper.Decrypt(cardNumberOutput.CardNumber),
                        CardExpirationMonth = EncryptionHelper.Decrypt(cardNumberOutput.CardExpirationMonth),
                        CardExpirationYear = EncryptionHelper.Decrypt(cardNumberOutput.CardExpirationYear),
                        CardCvv2 = EncryptionHelper.Decrypt(cardNumberOutput.CardCvv2),
                        BillingAddressId = model.BillingAddressId,
                        CardName = cardNumberOutput.CardName,
                        CardType = cardNumberOutput.CardType,
                        PaymentMethodSystemName = "CreditCard",
                        BillTotal = billdetail.CheckOutPrice,
                        OrganizationId = model.OrganizationId,
                        OrgLicenseBillIds = billids,
                        OrgLicensePaymentId = billdetail.OrgLicensePaymentId
                    };
                }
                var paymentResponse = _billPaymentViewModelService.OrgLicensePaymentUpdate(paymentModel);
                if (paymentResponse.IsError == false)
                {
                    outputModel.IsError = false;
                    setupSuccessModel.PaymentSuccess = true;
                    PaymentCommonEmailAndPushNotificationModel paymentOutput = null;
                    if (paymentResponse.Data != null)
                    {
                        try
                        {
                            paymentOutput = (PaymentCommonEmailAndPushNotificationModel)paymentResponse.Data;
                        }
                        catch (Exception ex)
                        {
                            ErrorSignal.FromCurrentContext().Raise(ex);
                        }
                    }
                    if (paymentOutput != null)
                    {
                        setupSuccessModel.MaskedCreditCardNumber = paymentOutput.MaskedCreditCardNumber;
                        setupSuccessModel.PaidDateString = paymentOutput.PaidDate;
                        setupSuccessModel.CardType = paymentOutput.CardType;
                        setupSuccessModel.ConfirmationNumber = paymentOutput.ConfirmationCode;
                        setupSuccessModel.PaidAmount = paymentOutput.PaidAmount;

                    }
                    ////PaymentCommonEmailAndPushNotificationModel
                    //setupSuccessModel.MaskedCreditCardNumber =CreditCardUtility.GetMaskedCreditCardNumber(paymentModel.CreditCardNumber);
                    //setupSuccessModel.PaidDate = DateTime.Now;
                    //setupSuccessModel.CardType = CreditCardUtility.GetCardTypeFromNumber(paymentModel.CreditCardNumber).ToString();
                    //setupSuccessModel.PaidAmount = "$" + Decimal.Round(Convert.ToDecimal(billdetail.CheckOutPrice), 2).ToString(CultureInfo.InvariantCulture);
                    outputModel.Data = setupSuccessModel;
                    return outputModel; ;
                }
                paymentResponse.Data = setupSuccessModel;
                return paymentResponse;
            }
            outputModel.IsError = true;
            outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() } };
            return outputModel;

        }

        public CommonResponseModel GetLicenseType(string userType, int organizationId = 0)
        {
            var returnModel = new CommonResponseModel();
            try
            {
                userType = userType.ToLower();
                var data = _licenseService.GetLicenseType(userType, organizationId);
                returnModel.Data = data;
                returnModel.IsError = false;
                returnModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } };
            }
            catch (Exception ex)
            {
                returnModel.Data = null;
                returnModel.IsError = true;
                returnModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() } };
            }
            return returnModel;
        }

        public CommonResponseModel PPNPackageGet()
        {
            var returnModel = new CommonResponseModel();
            try
            {
                var input = new PPNPackageGetInputModel { IsActive = true };
                var data = _commonService.PPNPackageGet(input);
                returnModel.Data = data;
                returnModel.IsError = false;
                returnModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } };
            }
            catch (Exception ex)
            {
                returnModel.Data = null;
                returnModel.IsError = true;
                returnModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() } };
            }
            return returnModel;
        }

        public CommonResponseModel SaveOrgLicenseWithPackage(OrganizationLicenseSetupWizardViewModel model)
        {
            var setupSuccessModel = new OrgSetupWizardSuccessModel();
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var returnModel = new CommonResponseModel { Message = new List<KeyValue>(), IsError = true };
            CardNumberModel cardNumberOutput = null;
            if (model.CardId != null && model.CardId > 0 && model.OrganizationId > 0)
            {
                var cardInput = new OrgCardNumber_GetInput { RequestingUserId = user.UserId, OrganizationId = model.OrganizationId, CardId = model.CardId };
                cardNumberOutput = _billPaymentService.GetOrgCardNumber(ref cardInput).FirstOrDefault();

                if (cardNumberOutput == null || string.IsNullOrEmpty(cardNumberOutput.CardNumber))
                {
                    returnModel.IsError = true;
                    returnModel.Message.Add(new KeyValue() { Key = "", Value = "Invalid Card Details" });
                    return returnModel;
                }
                model.BillingAddressId = cardNumberOutput.BillingAddressId;
            }

            if (model.OrgLicenseId == null || model.OrgLicenseId <= 0)
            {
                var inputmodel = new OrgLicenseUpdateInputModel
                {
                    ActionType = "ADD",
                    PaymentFrequency = model.PaymentFrequency,
                    IsDirectDeposit = model.IsDirectDeposit,
                    IsPaymentusingPPN = model.IsPaymentusingPPN,
                    OrganizationId = model.OrganizationId,
                    LicenseAmount = model.LicenseAmount,
                    LicenseTypeId = model.LicenseTypeId,
                    NumberOfPlayers = model.NumberOfPlayers,
                    PPNPackageIds = model.PPNPackageIds,
                    RequestingUserId = user.UserId
                };
                _licenseService.OrgLicenseUpdate(ref inputmodel);
                if (inputmodel.MsgType != "OK")
                {
                    try
                    {
                        setupSuccessModel.OrgLicenseId = Convert.ToInt32(inputmodel.ReturnPrimaryId);
                        if (setupSuccessModel.OrgLicenseId > 0)
                            setupSuccessModel.AlreadyHaveOrgLicense = true;
                    }
                    catch (Exception ex)
                    {
                        ErrorSignal.FromCurrentContext().Raise(ex);
                    }
                    returnModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = inputmodel.MsgText } };
                    returnModel.IsError = true;
                    returnModel.Data = setupSuccessModel;
                    return returnModel;
                }
                setupSuccessModel.OrgLicenseId = Convert.ToInt32(inputmodel.ReturnPrimaryId);
            }
            else
            {
                setupSuccessModel.OrganizationLicenseSuccess = true;
                setupSuccessModel.OrgLicenseId = model.OrgLicenseId;
            }
            if (model.BillingAddressId == null || model.BillingAddressId <= 0)
            {
                var address = new Address_UpdateInput
                {
                    ActionType = "ADD",
                    OrganizationId = model.OrganizationId,
                    StateId = model.BillingStateId,
                    CountryId = model.BillingCountryId ?? 1,
                    Address1 = model.BillingApartmentSuite,
                    AddressType = (int)CommonEnums.AddressType.Billing,
                    City = model.BillingCity,
                    FirstName = model.BillingFirstName,
                    LastName = model.BillingLastName,
                    ZipCode = model.BillingZipCode,
                    CreatedBy = user.UserId,
                    CreatedDate = DateTime.UtcNow,
                    UserId = user.UserId,
                    IsActive = true
                };
                _addressServiceSp.UpdateAddress(ref address);
                if (address.MsgType != "OK")
                {
                    returnModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = address.MsgText } };
                    returnModel.IsError = true;
                    returnModel.Data = setupSuccessModel;
                    return returnModel;
                }
                if (address.MsgType == "OK")
                {
                    model.BillingAddressId = Convert.ToInt32(address.ReturnPrimaryID);
                    setupSuccessModel.BillingAddressId = model.BillingAddressId;
                    setupSuccessModel.AddressSuccess = true;
                }
            }
            else
            {
                setupSuccessModel.AddressSuccess = true;
                setupSuccessModel.BillingAddressId = model.BillingAddressId;
            }
            var data = new OrgLicenseBillGetInputModel
            {
                OrganizationId = model.OrganizationId,
                RequestingUserId = user.UserId,
                DueBillOnly = true,
                ShowAll = 1
            };
            var bills = _licenseService.GetOrgLicenseBill(data);
            if (bills.OrgLicenseBillModel != null && bills.OrgLicenseBillModel.Any())
            {
                var billids = string.Join(",", bills.OrgLicenseBillModel.Select(x => x.BillId).Select(n => n.ToString()).ToArray());
                var billinput = new OrgLicenseBillTotalGetInputModel
                {
                    RequestingUserId = user.UserId,
                    PaymentMethodSystemName = "CreditCard",
                    OrgLicenseBillIds = billids
                };
                var billdetail = _licenseService.OrgLicenseBillTotalGet(ref billinput);
                if (billdetail != null)
                {
                    if (!CommonHelper.NotNullGreaterThanZero(model.BillingAddressId))
                    {
                        model.BillingAddressId = billdetail.BillingAddressId;
                    }
                    var paymentModel = new OrgLicensePaymentCardInputViewModel
                    {
                        CreditCardNumber = cardNumberOutput == null ? model.CreditCardNumber : EncryptionHelper.Decrypt(cardNumberOutput.CardNumber),
                        CardExpirationMonth = cardNumberOutput == null ? model.CardExpirationMonth : EncryptionHelper.Decrypt(cardNumberOutput.CardExpirationMonth),
                        CardExpirationYear = cardNumberOutput == null ? model.CardExpirationYear : EncryptionHelper.Decrypt(cardNumberOutput.CardExpirationYear),
                        CardCvv2 = cardNumberOutput == null ? model.CardCvv2 : EncryptionHelper.Decrypt(cardNumberOutput.CardCvv2),
                        BillingAddressId = model.BillingAddressId,
                        CardName = cardNumberOutput == null ? model.CardName : cardNumberOutput.CardName,
                        CardType = cardNumberOutput == null ? CreditCardUtility.GetCardTypeFromNumber(model.CreditCardNumber).ToString() : cardNumberOutput.CardType,
                        PaymentMethodSystemName = "CreditCard",
                        BillTotal = billdetail.CheckOutPrice,
                        OrganizationId = model.OrganizationId,

                        OrgLicenseBillIds = billids,
                        SaveCreditCard = model.SaveCreditCard,
                        OrgLicensePaymentId = billdetail.OrgLicensePaymentId
                    };
                    if (cardNumberOutput == null)
                    {
                        paymentModel.SaveCreditCard = model.SaveCreditCard;
                    }
                    var paymentResponse = _billPaymentViewModelService.OrgLicensePaymentUpdate(paymentModel);
                    if (paymentResponse.IsError == false)
                    {
                        returnModel.IsError = false;
                        setupSuccessModel.PaymentSuccess = true;
                        setupSuccessModel.PaidAmount = CommonHelper.GetUsdAmount(billdetail.CheckOutPrice);
                    }
                    else
                    {
                        paymentResponse.Data = setupSuccessModel;
                        return paymentResponse;
                    }
                }
            }
            returnModel.Data = setupSuccessModel;
            returnModel.Message = returnModel.IsError == false ? new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } } : new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() } };
            return returnModel;
        }

        public CommonResponseModel PlayerLicenseAdd(PlayerLicenseAddViewModel model)
        {
            var outputModel = new CommonResponseModel();
            var playerLicenseId = 0;
            var playerLicenseBillId = 0;
            ProcessPaymentResult payment = null;
            try
            {
                var user = _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name).Result;
                var inputModel = new PlayerLicenseAddInputModel
                {
                    ActionType = model.PlayerLicenseId > 0 ? "UPDATE" : "ADD",
                    PlayerLicenseId = model.PlayerLicenseId,
                    LicenseTypeId = model.LicenseTypeId,
                    UserId = user.UserId,
                    PaymentFrequency = model.PaymentFrequency,
                    ForOrganizationId = model.ForOrganizationId > 0 ? model.ForOrganizationId : null,
                    IsTrial = model.IsTrial,
                    RequestingUserId = user.UserId,
                };
                _licenseService.PlayerLicenseAdd(ref inputModel);

                if (inputModel.MsgType != "OK")
                {
                    _licenseService.RollBackTransaction(playerLicenseId);
                    outputModel.IsError = true;
                    outputModel.Message.Add(new KeyValue()
                    {
                        Key = "",
                        Value = inputModel.MsgText
                    });
                    return outputModel;
                }
                else
                {
                    playerLicenseId = Convert.ToInt32(inputModel.ReturnPrimaryID);
                    playerLicenseBillId = Convert.ToInt32(inputModel.ReturnPrimaryID2);
                }

                var paymentSummary = new LicensePayableAmountGetModel();
                paymentSummary = _licenseService.GetPayableAmount(playerLicenseBillId);

                var inputPayment = new PlayerLicensePaymentModel
                {
                    PlayerLicenseBillIds = string.Format("{0}", playerLicenseBillId),
                    CardId = model.CardId,
                    BillingAddressId = model.BillingAddressId,
                    CardHolderName = model.CardHolderName,
                    CardNumber = EncryptionHelper.Encrypt(model.CardNumber),
                    CardType = CreditCardUtility.GetCardTypeFromNumber(model.CardNumber).ToString(),
                    CardCvv2 = EncryptionHelper.Encrypt(model.CardCvv2),
                    CardExpirationMonth = EncryptionHelper.Encrypt(model.CardExpirationMonth),
                    CardExpirationYear = EncryptionHelper.Encrypt(model.CardExpirationYear),
                    MaskedCreditCardNumber = CreditCardUtility.GetMaskedCreditCardNumber(model.CardNumber),
                    PaymentGuid = Convert.ToString(Guid.NewGuid()),
                    LicenseAmount = paymentSummary.LicenseAmount,
                    CreditCardFee = paymentSummary.CreditCardFee,
                    TotalAmount = paymentSummary.TotalAmount
                };


                var creditCardDetails = _commonService.GetCardDetails(Convert.ToInt32(model.BillingAddressId));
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
                    try
                    {
                        if (paymentSummary.TotalAmount > 0)
                        {
                            payment = _authorizeNetPaymentProcessor.ProcessPayment(creditCardDetails);
                            if (!payment.Success)
                            {
                                _licenseService.RollBackTransaction(playerLicenseId);

                                if (payment.Errors.Any())
                                {
                                    foreach (var item in payment.Errors)
                                    {
                                        outputModel.Message.Add(new KeyValue() { Key = item.Split(':')[0], Value = item.Split(':')[1] });
                                    }
                                }
                                else
                                {
                                    LogWriter.WriteLogToFile("LicensePayment.txt", string.Format("Module: Player License Payment processing done on {0}", DateTime.UtcNow));
                                }
                                // Send Payment Failure Email and notification
                                // See on ReservationViewModelService
                                return outputModel;
                            }
                            else
                            {
                                inputPayment.AuthorizationTransactionId = payment.AuthorizationTransactionId;
                                inputPayment.AuthorizationTransactionResult = payment.AuthorizationTransactionResult;
                                inputPayment.AuthorizationTransactionCode = payment.AuthorizationTransactionCode;
                                inputPayment.CaptureTransactionId = payment.CaptureTransactionId;
                                inputPayment.CaptureTransactionResult = payment.CaptureTransactionResult;

                                inputPayment.PaymentStatusId = (int)PaymentStatus.Paid;
                                inputPayment.PaymentMethodSystemName = "CreditCard";
                                inputPayment.PaidBy = user.UserId;
                                inputPayment.RequestingUserId = user.UserId;
                                _licenseService.LicensePaymentUpdate(ref inputPayment);

                                if (inputPayment.MsgType == "OK")
                                {
                                    outputModel.IsError = false;
                                    outputModel.Message.Add(new KeyValue() { Key = "", Value = inputPayment.MsgText });

                                    var emailResponse = new PlayerLicenseEmailResponse
                                    {
                                        UserId = user.UserId,
                                        Username = string.Format("{0} {1}", user.FirstName, user.LastName),
                                        UserEmail = user.UserEmail,
                                        LicenseId = playerLicenseId,
                                        PaymentFrequency = model.PaymentFrequency,
                                        LicenseType = model.LicenseTypeName,
                                        TotalAmount = paymentSummary.TotalAmount,
                                        ConfirmationCode = inputPayment.CaptureTransactionId,
                                        MaskedCreditCardNumber = inputPayment.MaskedCreditCardNumber,
                                        CardType = inputPayment.CardType,
                                        IsPaid = true,
                                        PaymentDate = DateTime.UtcNow
                                    };
                                    var templateBody = CommonHelper.RenderPartial("~/Views/EmailTemplates/PlayerLicense/_LicensePaymentSuccess.cshtml", emailResponse);
                                    _queuedEmailService.SendEmailForLicense(emailResponse, "LicensePaymentSuccess", templateBody, CommonHelper.PpnAdminBcc());
                                    _notificationViewModelService.SendPlayerLicensePaymentNotification(emailResponse);
                                    outputModel.Data = emailResponse;
                                    return outputModel;
                                }
                                else if (inputPayment.MsgType == "ERROR")
                                {
                                    outputModel.IsError = true;
                                    outputModel.Message.Add(new KeyValue() { Key = "", Value = string.Format("{0}: {1}", inputPayment.MsgType, inputPayment.MsgText) });
                                    return outputModel;
                                }
                            }
                        }
                        else
                        {
                            _licenseService.RollBackTransaction(playerLicenseId);
                            outputModel.IsError = true;
                            outputModel.Message.Add(new KeyValue() { Key = "", Value = "Not a valid amount." });
                            return outputModel;
                        }
                    }
                    catch (Exception ex)
                    {
                        outputModel.IsError = true;
                        outputModel.Message.Add(new KeyValue { Key = "", Value = "Unknown error occured." });
                    }
                    #endregion Payment
                }
                else
                {
                    outputModel.IsError = true;
                    outputModel.Message.Add(new KeyValue { Key = "", Value = "Could not find Billing Information." });
                }
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                outputModel.IsError = true;
                outputModel.Message.Add(new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() });
            }
            return outputModel;
        }

        public CommonResponseModel OrgActivePlayerCountGet(int orgId)
        {
            var returnModel = new CommonResponseModel { Message = new List<KeyValue>(), IsError = false };
            try
            {
                var user = _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name).Result;
                var model = new OrgActivePlayerCountModel
                {
                    OrganizationId = orgId,
                    PlayerCheckDate = DateTime.Now,
                    RequestingUserId = user.UserId
                };
                _licenseService.GetOrgActivePlayerCount(model);

                returnModel.Data = model;
            }
            catch (Exception ex)
            {
                returnModel.IsError = true;
                returnModel.Message.Add(new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() });
                ErrorSignal.FromCurrentContext().Raise(ex);
            }
            return returnModel;
        }

        public CommonResponseModel UpdateLicense(OrgLicenseUpdateViewModel model)
        {
            var user = _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name).Result;
            var returnModel = new CommonResponseModel();

            var inputModel = new OrgLicenseUpdateInputModel
            {
                PaymentFrequency = model.PaymentFrequency,
                IsPaymentusingPPN = model.PaymentThroughPPN,
                NumberOfPlayers = model.NumberOfPlayers,
                NumberOfPlayerLicense = model.NumberOfPlayerLicense,
                OrganizationId = model.OrganizationId,
                LicenseTypeId = model.LicenseTypeId,
                LicenseAmount = model.LicensePrice,
                ActionType = model.OrgLicenseId > 0 ? "UPDATE" : "ADD",
                RequestingUserId = user.UserId,
                PPNPackageIds = model.PackageIds,
                IsDirectDeposit = false,
                OrgLicenseId = model.OrgLicenseId,
                IsSystemUser = true,
                IsTrial = false
            };
            _licenseService.OrgLicenseUpdate(ref inputModel);
            if (inputModel.MsgType != "OK")
            {
                returnModel.IsError = true;
                returnModel.Message.Add(new KeyValue() { Key = "Error", Value = inputModel.MsgText });
                return returnModel;
            }

            var billId = Convert.ToInt32(inputModel.ReturnPrimaryId);
            // Get Details for notification and Email
            var data = _licenseService.OrgLicenseBillDetail(billId, null);
            // Send Eamil and Notification
            if (data != null)
            {
                _licenseNotificationViewModelService.OrgLicenseBillReadyNotify(data);
            }
            else
            {
                LogWriter.WriteLogToFile("LicenseViewModelService: UpdateLicense", string.Format("Notification failed for billId: {0}. The object (data) is null", billId));
            }
            returnModel.Data = inputModel;
            return returnModel;
        }

        public CommonResponseModel GetOrgLicenseList(string orgName = "", bool havingLicenseOnly = true)
        {
            var returnModel = new CommonResponseModel { Message = new List<KeyValue>(), IsError = false };
            try
            {
                returnModel.Data = _licenseService.GetOrgLicenseList(orgName, havingLicenseOnly);
            }
            catch (Exception ex)
            {
                returnModel.IsError = true;
                returnModel.Message.Add(new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() });
                ErrorSignal.FromCurrentContext().Raise(ex);
            }

            return returnModel;
        }
        public CommonResponseModel ViewLicenseHistory(int orgId)
        {
            var returnModel = new CommonResponseModel { Message = new List<KeyValue>(), IsError = false };
            try
            {
                returnModel.Data = _licenseService.ViewLicenseHistory(orgId);
            }
            catch (Exception ex)
            {
                returnModel.IsError = true;
                returnModel.Message.Add(new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() });
                ErrorSignal.FromCurrentContext().Raise(ex);
            }
            return returnModel;
        }

        public CommonResponseModel GetLicenseFee(int licenseTypeId = 0)
        {
            var returnModel = new CommonResponseModel { Message = new List<KeyValue>(), IsError = false };
            try
            {
                returnModel.Data = _licenseService.GetLicenseFee(licenseTypeId);
            }
            catch (Exception ex)
            {
                returnModel.IsError = true;
                returnModel.Message.Add(new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() });
                ErrorSignal.FromCurrentContext().Raise(ex);
            }

            return returnModel;
        }

        public CommonResponseModel UpdateLicenseFee(LicenseFee model)
        {
            var returnModel = new CommonResponseModel { Message = new List<KeyValue>(), IsError = false };
            try
            {
                var inputModel = new LicenseFeeUpdateModel
                {
                    LicenseTypeId = model.LicenseTypeId,
                    LicenseTypeName = model.LicenseTypeName,
                    LicenseDescription = model.LicenseDescription,
                    IsFree = model.IsFree,
                    IsIntroductory = model.IsIntroductory,
                    IntroductoryMonthlyFee = model.IntroductoryMonthlyFee,
                    IntroductoryYearlyFee = model.IntroductoryYearlyFee,
                    PlayerMonthlyFee = model.PlayerMonthlyFee,
                    YearlyFeePerPlayer = model.YearlyFeePerPlayer,
                    PricePerAdditionPlayer = model.PricePerAdditionPlayer,
                    CutOffDays = model.CutOffDays,
                    EffectiveDate = model.EffectiveDate
                };
                _licenseService.UpdateLicenseFee(ref inputModel);
                if (inputModel.MsgType != "OK")
                {
                    returnModel.IsError = true;
                    returnModel.Message.Add(new KeyValue() { Key = "", Value = inputModel.MsgText });
                    return returnModel;
                }

            }
            catch (Exception ex)
            {
                returnModel.IsError = true;
                returnModel.Message.Add(new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() });
                ErrorSignal.FromCurrentContext().Raise(ex);
            }

            return returnModel;
        }

        public CommonResponseModel AssignLicenseToPlayer(AssignLicenseToPlayerViewModel model)
        {
            var returnModel = new CommonResponseModel { Message = new List<KeyValue>(), IsError = true };
            try
            {
                var user = _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name).Result;

                var data = new AssignLicenseToPlayerModel
                {
                    ActionType = "ISSUE",
                    PlayerLicenseId = model.PlayerLicenseId ?? 0,
                    //OrgLicenseId = model.OrgLicenseId,
                    OrganizationId = model.OrganizationId,
                    UserIdCsv = model.UserIdCsv,
                    RequestingUserId = user.UserId
                };
                _licenseService.AssignLicenseToPlayer(ref data);
                if (data.MsgType == "OK")
                {
                    returnModel.IsError = false;
                    returnModel.Data = data.ReturnPrimaryId;
                }
                else
                {
                    returnModel.Message.Add(new KeyValue { Key = "", Value = data.MsgText });
                }
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(model)));
                returnModel.Message.Add(new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() });
            }
            return returnModel;
        }
        public CommonResponseModel PlayerLicenseGet()
        {
            var returnModel = new CommonResponseModel();
            try
            {
                var user = _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name).Result;
                var data = _licenseService.PlayerLicenseGet(user.UserId);
                returnModel.IsError = false;
                returnModel.Data = data;
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                returnModel.IsError = true;
                returnModel.Message.Add(new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() });
            }
            return returnModel;
        }

        public CommonResponseModel LinkLicenseToOrganization(LinkLicenseToOrganizationViewModel model)
        {
            var user = _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name).Result;
            var returnModel = new CommonResponseModel();

            var inputModel = new LinkLicenseToOrganizationModel
            {
                PlayerLicenseId = model.PlayerLicenseId,
                OrganizationId = model.OrganizationId,
                RequestingUserId = user.UserId
            };
            _licenseService.LinkLicenseToOrganization(ref inputModel);
            if (inputModel.MsgType != "OK")
            {
                returnModel.IsError = true;
                returnModel.Message.Add(new KeyValue() { Key = "Error", Value = inputModel.MsgText });
                return returnModel;
            }
            returnModel.Data = inputModel;
            return returnModel;
        }

        public CommonResponseModel CancelLicense(int playerLicenseId)
        {
            var user = _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name).Result;
            var returnModel = new CommonResponseModel();

            var inputModel = new PlayerLicenseCancelModel
            {
                PlayerLicenseId = playerLicenseId,
                RequestingUserId = user.UserId
            };
            _licenseService.CancelLicense(ref inputModel);
            if (inputModel.MsgType != "OK")
            {
                returnModel.IsError = true;
                returnModel.Message.Add(new KeyValue() { Key = "Error", Value = inputModel.MsgText });
                return returnModel;
            }
            returnModel.Data = inputModel;
            return returnModel;
        }

        public CommonResponseModel GetLicenseDetailByOrgId(int orgId, out bool isTeamLicense)
        {
            isTeamLicense = false;
            var returnModel = new CommonResponseModel();
            try
            {
                var response = _licenseService.GetLicenseDetailByOrgId(orgId);
                response.OrgLicense.SelectedPackageIds = string.Join(", ", response.PPNPackageList.Select(i => i.PPNPackageId.ToString()).ToArray());
                returnModel.IsError = false;
                returnModel.Data = response;
                if (response.OrgLicense.IsTeamLicense == true)
                    isTeamLicense = true;
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                returnModel.IsError = true;
                returnModel.Message.Add(new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() });
            }
            return returnModel;
        }

        public CommonResponseModel GetAdvanceLicenseDetailByOrgId(int orgId)
        {
            var returnModel = new CommonResponseModel();
            try
            {
                var response = _licenseService.GetAdvanceLicenseDetailByOrgId(orgId);
                if (response.OrgAdvLicenseDtlModel != null && response.OrgAdvLicenseDtlModel.OrgLicenseAdvanceId > 0)
                {
                    response.OrgLicense.OrgLicenseAdvanceId = response.OrgAdvLicenseDtlModel.OrgLicenseAdvanceId;
                    response.OrgAdvLicenseDtlModel.PrevLicensePrice = response.OrgAdvLicenseDtlModel.LicensePrice;
                }
                response.OrgLicense.SelectedPackageIds = string.Join(", ", response.PPNPackageList.Select(i => i.PPNPackageId.ToString()).ToArray());
                returnModel.IsError = false;
                returnModel.Data = response;
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                returnModel.IsError = true;
                returnModel.Message.Add(new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() });
            }
            return returnModel;
        }


        public CommonResponseModel ChangeLicenseType(OrgLicenseWithPackageGetModel model, bool isUpdateOnly)
        {
            var user = _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name).Result;
            var returnModel = new CommonResponseModel();

            var inputModel = new OrganizationLicenseUpdateInputModel
            {
                PaymentFrequency = model.OrgLicense.PaymentFrequency,
                IsPaymentusingPPN = model.OrgLicense.PaymentThroughPPN,
                NumberOfPlayers = model.OrgLicense.NumberOfPlayers,
                NumberOfPlayerLicense = model.OrgLicense.NumberOfPlayerLicense,
                OrganizationId = model.OrgLicense.OrganizationId,
                LicenseTypeId = model.OrgLicense.LicenseTypeId,
                LicenseAmount = model.OrgLicense.LicensePrice,
                ActionType = isUpdateOnly ? "UpdateOnly" : "UpdateAndGenerate", //model.OrgLicense.OrgLicenseId > 0 ? "UPDATE" : "ADD",
                RequestingUserId = user.UserId,
                PPNPackageIds = model.OrgLicense.SelectedPackageIds,
                IsDirectDeposit = false,
                OrgLicenseId = model.OrgLicense.OrgLicenseId,
                IsSystemUser = true,
                WithUnlimitedStorage = model.OrgLicense.WithUnlimitedStorage,
                ChargePerPlayer = model.OrgLicense.ChargePerPlayer
            };
            _licenseService.ChangeLicense(ref inputModel);
            if (inputModel.MsgType != "OK")
            {
                returnModel.IsError = true;
                returnModel.Message.Add(new KeyValue() { Key = "Error", Value = inputModel.MsgText });
                return returnModel;
            }
            // Send notification if bill is generated.
            if (!isUpdateOnly)
            {
                // Todo: Send Email and notification 
                var billId = Convert.ToInt32(inputModel.ReturnPrimaryId);

                // Get Details for notification and Email
                var data = _licenseService.OrgLicenseBillDetail(billId, null);
                // Send Eamil and Notification
                if (data != null)
                {
                    _licenseNotificationViewModelService.OrgLicenseBillReadyNotify(data);
                }
                else
                {
                    LogWriter.WriteLogToFile("LicenseViewModelService: ChangeLicenseType", string.Format("Notification failed for billId: {0}. The object (data) is null", billId));
                }
            }
            returnModel.Data = inputModel;
            return returnModel;
        }

        public CommonResponseModel ChangeLicenseTypeAdvance(OrgLicenseWithPackageGetModel model, bool isreNewOnly)
        {
            var user = _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name).Result;
            var returnModel = new CommonResponseModel();

            var inputModel = new OrganizationLicenseAdvanceUpdateInputModel
            {
                OrgLicenseAdvanceId = model.OrgAdvLicenseDtlModel.OrgLicenseAdvanceId,
                PaymentFrequency = model.OrgAdvLicenseDtlModel.PaymentFrequency,
                IsPaymentusingPPN = model.OrgAdvLicenseDtlModel.PaymentThroughPPN,
                NumberOfPlayers = model.OrgAdvLicenseDtlModel.NumberOfPlayers,
                NumberOfPlayerLicense = model.OrgAdvLicenseDtlModel.NumberOfPlayerLicense,
                //OrganizationId = model.OrgAdvLicenseDtlModel.OrganizationId,
                LicenseTypeId = model.OrgAdvLicenseDtlModel.LicenseTypeId,
                LicenseAmount = model.OrgAdvLicenseDtlModel.LicensePrice,
                ActionType = isreNewOnly ? "UPDATE" : "ADD",
                RequestingUserId = user.UserId,
                PPNPackageIds = model.OrgAdvLicenseDtlModel.SelectedPackageIds,
                IsDirectDeposit = false,
                OrgLicenseId = model.OrgLicense.OrgLicenseId,
                IsSystemUser = true,
                EffectiveDate = Convert.ToDateTime(model.OrgAdvLicenseDtlModel.EffectiveDate),
                WithUnlimitedStorage = model.OrgAdvLicenseDtlModel.WithUnlimitedStorage,
                ChargePerPlayer = model.OrgAdvLicenseDtlModel.ChargePerPlayer
            };
            _licenseService.ChangeLicenseAdvance(ref inputModel);
            if (inputModel.MsgType != "OK")
            {
                returnModel.IsError = true;
                returnModel.Message.Add(new KeyValue() { Key = "Error", Value = inputModel.MsgText });
                return returnModel;
            }
            // Send notification if bill is generated.

            try
            {
                // Todo: Send Email and notification 
                var billId = Convert.ToInt32(inputModel.BillId);
                // Get Details for notification and Email
                var data = _licenseService.OrgLicenseBillDetail(billId, null);
                // Send Eamil and Notification
                if (data != null)
                {
                    if (inputModel.ActionType == "ADD")
                    {
                        _licenseNotificationViewModelService.OrgAdvanceLicenseBillReadyNotify(data);
                    }
                    else if (inputModel.ActionType == "UPDATE")
                    {
                        if (model.OrgAdvLicenseDtlModel.PrevLicensePrice > 0 && model.OrgAdvLicenseDtlModel.LicensePrice != model.OrgAdvLicenseDtlModel.PrevLicensePrice)
                        {
                            _licenseNotificationViewModelService.OrgAdvanceLicenseBillUpdateNotify(data);
                        }
                    }
                }
                else
                {
                    LogWriter.WriteLogToFile("LicenseViewModelService: ChangeLicenseType", string.Format("Notification failed for billId: {0}. The object (data) is null", billId));
                }
            }
            catch (Exception ex)
            {
            }

            returnModel.Data = inputModel;
            return returnModel;
        }


        public CommonResponseModel OrgLicenseChangeUpgradePayment(OrgLicenseUpgradePaymentInputViewModel model)
        {
            var user = _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name).Result;
            var returnModel = new CommonResponseModel();

            var orgLicenseBillIds = "";
            if (model.OrgLicenseBillId == null || model.OrgLicenseBillId <= 0)
            {
                var changeInput = new OrgLicenseChangeUpgradeInputModel
                {
                    OrgLicenseId = model.OrgLicenseId,
                    RequestingUserId = user.UserId,
                    PPNPackageIds = model.PPNPackageIds,
                    NumberOfPlayers = model.NumberOfPlayers
                };
                _licenseService.OrgLicenseUpgradeChange(ref changeInput);
                if (changeInput.MsgType != "OK")
                {
                    returnModel.IsError = true;
                    returnModel.Message.Add(new KeyValue() { Key = "Error", Value = changeInput.MsgText });
                    return returnModel;

                }
                if (string.IsNullOrEmpty(changeInput.ReturnPrimaryID) || changeInput.ReturnPrimaryID == "0")
                {
                    returnModel.IsError = false;
                    return returnModel;
                }
                orgLicenseBillIds = changeInput.ReturnPrimaryID;
            }
            else
            {
                orgLicenseBillIds = model.OrgLicenseBillId.ToString();

            }
            ////billcheck
            //{

            //         var billinput = new OrgLicenseBillTotalGetInputModel
            //        {
            //            RequestingUserId = user.UserId,
            //            PaymentMethodSystemName = "CreditCard",
            //            OrgLicenseBillIds = orgLicenseBillIds
            //        };
            //            var billdetail = _licenseService.OrgLicenseBillTotalGet(ref billinput);
            //            if (billdetail.CheckOutPrice == null || billdetail.CheckOutPrice <= 0)
            //            {
            //                returnModel.IsError = false;
            //                return returnModel;
            //            }

            //}


            var billpaymentModel = new OrgLicenseBillPaymentInputViewModel();
            billpaymentModel.BillingAddressId = model.BillingAddressId;
            billpaymentModel.OrgLicenseBillIds = orgLicenseBillIds;
            billpaymentModel.CreditCardNumber = model.CreditCardNumber;
            billpaymentModel.CardCvv2 = model.CardCvv2;
            billpaymentModel.CardExpirationMonth = model.CardExpirationMonth;
            billpaymentModel.CardExpirationYear = model.CardExpirationYear;
            billpaymentModel.CardName = model.CardName;
            billpaymentModel.OrganizationId = model.OrganizationId;
            billpaymentModel.SaveCreditCard = model.SaveCreditCard;
            billpaymentModel.CardId = model.CardId;


            var output = OrgLicenseBillPayment(billpaymentModel);
            if (output.IsError)
            {
                output.Data = orgLicenseBillIds;
                output.MsgCode = "PAYMENTFAIL";
            }
            return output;

        }

        /// <summary>
        /// Implementation for OrgLicense Pending Bills
        /// </summary>
        /// <returns></returns>
        public CommonResponseModel GetLicensePendingBills(string orgName)
        {
            var returnModel = new CommonResponseModel();
            try
            {
                var response = _licenseService.GetLicensePendingBills(orgName);
                returnModel.IsError = false;
                returnModel.Data = response;
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                returnModel.IsError = true;
                returnModel.Message.Add(new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() });
            }
            return returnModel;
        }
        public CommonResponseModel OrgLicenseNextBillPrview(OrgLicenseNextBillPrviewInputViewModel model)
        {
            var user = _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name).Result;
            var returnModel = new CommonResponseModel();
            var inputModel = new OrgLicenseNextBillPrviewInputModel
            {
                OrgLicenseId = model.OrgLicenseId ?? 0,
                RequestingUserId = user.UserId,
                PPNPackageIds = model.PPNPackageIds,
                NumberOfPlayers = model.NumberOfPlayers
            };
            var data = _licenseService.OrgLicenseNextBillPrview(ref inputModel);
            if (inputModel.MsgType != "OK")
            {
                returnModel.IsError = true;
                returnModel.Message.Add(new KeyValue() { Key = "Error", Value = inputModel.MsgText });
                return returnModel;
            }
            returnModel.Data = data;
            return returnModel;

        }

        public CommonResponseModel CancelOrgLicense(int licenseId, bool isSystemRequest = false)
        {
            var user = _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name).Result;
            var returnModel = new CommonResponseModel();

            var inputModel = new OrgLicenseCancelModel
            {
                OrgLicenseId = licenseId,
                RequestingUserId = user.UserId,
                IsSystemRequest = isSystemRequest
            };
            _licenseService.CancelOrgLicense(ref inputModel);
            if (inputModel.MsgType != "OK")
            {
                returnModel.IsError = true;
                returnModel.Message.Add(new KeyValue() { Key = "Error", Value = inputModel.MsgText });
                return returnModel;
            }
            else
            {
                var data = _licenseService.OrgLicenseCancelGetNotificationDetail(licenseId);
                if (data != null)
                {
                    _licenseNotificationViewModelService.OrgLicenseCancelNotify(data);
                }
                else
                {
                    returnModel.IsError = true;
                    LogWriter.WriteLogToFile("LicenseViewModelService: CancelOrgLicense", string.Format("Notification failed for LicenseId: {0}. The object (data) is null", licenseId));
                }
            }

            returnModel.Data = inputModel;
            return returnModel;
        }

        public CommonResponseModel GetLicensePaidBills()
        {
            var returnModel = new CommonResponseModel();
            try
            {
                var response = _licenseService.GetLicensePaidBills();
                returnModel.IsError = false;
                returnModel.Data = response;
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                returnModel.IsError = true;
                returnModel.Message.Add(new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() });
            }
            return returnModel;
        }

        public CommonResponseModel PayBill(OrgLicensePendingBillPayViewModel model)
        {
            var user = _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name).Result;
            var returnModel = new CommonResponseModel();

            var inputModel = new OrgLicensePendingBillPayModel()
            {
                BillId = model.BillId,
                OrganizationId = model.OrganizationId,
                PaymentGuid = Guid.NewGuid().ToString(),
                PaymentMethod = model.PaymentMethod,
                ChequeNumber = model.PaymentMethod == "CashCheck" ? model.ChequeNumber : model.ConfirmationNumber,
                BillTotal = model.BillTotal,
                Remarks = model.Remarks,
                RequestingUserId = user.UserId,
                IsSystemRequest = true,
                PaymentStatusId = (int)PaymentStatus.Paid
            };

            _licenseService.PayBill(ref inputModel);
            if (inputModel.MsgType != "OK")
            {
                returnModel.IsError = true;
            }
            returnModel.Message.Add(new KeyValue() { Key = "", Value = inputModel.MsgText });
            return returnModel;
        }

        //public CommonResponseModel UpdatePaidBill(OrgLicenseUpdatePaidBillViewModel model)
        //{
        //    var user = _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name).Result;
        //    var returnModel = new CommonResponseModel();

        //    var inputModel = new OrgLicenseUpdatePaidBill
        //    {
        //        LicensePaymentId = model.Id,
        //        PaymentType = model.PaymentType,
        //        ChequeNumber = model.ChequeNumber,
        //        ChequeAmount = model.ChequeAmount,
        //        CreditCardNumber = model.CreditCardNumber,
        //        CreditCardAmount = model.CreditCardAmount
        //    };
        //    //_licenseService.CancelOrgLicense(ref inputModel);
        //    //if (inputModel.MsgType != "OK")
        //    //{
        //    //    returnModel.IsError = true;
        //    //    returnModel.Message.Add(new KeyValue() { Key = "Error", Value = inputModel.MsgText });
        //    //    return returnModel;
        //    //}
        //    //else
        //    //{
        //    //    var data = _licenseService.OrgLicenseCancelGetNotificationDetail(licenseId);
        //    //    if (data != null)
        //    //    {
        //    //        if (data.InactivatedDate != null)
        //    //        {
        //    //            _licenseNotificationViewModelService.OrgLicenseCancelNotify(data);
        //    //        }
        //    //        else
        //    //        {
        //    //            returnModel.IsError = true;
        //    //            LogWriter.WriteLogToFile("LicenseViewModelService: CancelOrgLicense", string.Format("Notification failed for LicenseId: {0}. The property InactivatedDate is null. Bill is not genereated.", licenseId));
        //    //        }
        //    //    }
        //    //    else
        //    //    {
        //    //        returnModel.IsError = true;
        //    //        LogWriter.WriteLogToFile("LicenseViewModelService: CancelOrgLicense", string.Format("Notification failed for LicenseId: {0}. The object (data) is null", licenseId));
        //    //    }
        //    //}

        //    returnModel.Data = inputModel;
        //    return returnModel;
        //}

        public CommonResponseModel OrgLicenseBillInvoiceDetail(int orgLicenseBillId)
        {
            var user = _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name).Result;
            var returnModel = new CommonResponseModel();
            try
            {
                var data = _licenseService.OrgLicenseBillDetail(orgLicenseBillId, user.UserId);
                if (data != null && data.OrgLicenseBillDetail != null)
                {
                    if (!string.IsNullOrEmpty(data.OrgLicenseBillDetail.OrgLogo))
                        data.OrgLicenseBillDetail.OrgLogo = CommonHelper.GetApiRootUrl() + data.OrgLicenseBillDetail.OrgLogo;
                }
                returnModel.IsError = false;
                returnModel.Data = data;
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                returnModel.IsError = true;
                returnModel.Message.Add(new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() });
            }
            return returnModel;
        }

        public HttpResponseMessage OrgLicenseBillInvoiceDownload(int orgLicenseBillId)
        {
            var user = _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name).Result;
            var returnModel = new CommonResponseModel();
            string pdfHtml = "";
            try
            {
                var data = _licenseService.OrgLicenseBillDetail(orgLicenseBillId, user.UserId);
                if (data != null && data.OrgLicenseBillDetail != null)
                {
                    if (!string.IsNullOrEmpty(data.OrgLicenseBillDetail.OrgLogo))
                        data.OrgLicenseBillDetail.OrgLogo = CommonHelper.GetApiRootUrl() + data.OrgLicenseBillDetail.OrgLogo;
                }

                pdfHtml = CommonHelper.RenderPartial("~/Views/EmailTemplates/OrgLicense/InvoicePdf.cshtml", data);
                returnModel.IsError = false;
                returnModel.Data = data;
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                returnModel.IsError = true;
                returnModel.Message.Add(new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() });
            }

            var guid = Guid.NewGuid();
            var fileName = string.Format("Invoice_{0}.pdf", guid);
            var filePath = "~/Content/files/ExportFiles/" + fileName;
            var filePathServer = CommonHelper.MapPath(filePath);
            try
            {
                var htmlToPdf = new HtmlToPdfConverter();
                var file = htmlToPdf.GeneratePdf(pdfHtml, null);
                using (var fileStream = new FileStream(filePathServer, FileMode.Create, FileAccess.Write))
                {
                    fileStream.Write(file, 0, file.Length);
                }
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
            }


            var path = System.Web.HttpContext.Current.Server.MapPath(filePath);
            HttpResponseMessage result = new HttpResponseMessage(HttpStatusCode.OK);
            var stream = new FileStream(path, FileMode.Open);
            result.Content = new StreamContent(stream);
            result.Content.Headers.ContentDisposition = new ContentDispositionHeaderValue("attachment");
            result.Content.Headers.ContentDisposition.FileName = Path.GetFileName(path);
            result.Content.Headers.ContentType = new MediaTypeHeaderValue("application/octet-stream");
            result.Content.Headers.ContentLength = stream.Length;
            return result;
        }

        public CommonResponseModel ExtendTrial(OrgTrialLicenseExtendViewModel model)
        {
            var outputModel = new CommonResponseModel();

            var inputModel = new OrgTrialLicenseExtendModel()
            {
                LicenseId = model.LicenseId,
                ExtendedTill = model.ExtendTillDate
            };

            _licenseService.ExtendTrial(ref inputModel);

            if (inputModel.MsgType != "OK")
            {
                outputModel.IsError = true;
            }

            outputModel.Message.Add(new KeyValue() { Key = "", Value = inputModel.MsgText });
            return outputModel;
        }

        public CommonResponseModel GetPlayerListHavingLicense(PlyerHaveLicenseGetViewModel model)
        {
            var returnModel = new CommonResponseModel();
            try
            {
                var data = _licenseService.GetPlayerListHavingLicense(model.OrganizationId, model.ShowAll, model.PageSize, model.PageNumber);
                returnModel.IsError = false;
                returnModel.Data = data;
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                returnModel.IsError = true;
                returnModel.Message.Add(new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() });
            }
            return returnModel;
        }
    }
}