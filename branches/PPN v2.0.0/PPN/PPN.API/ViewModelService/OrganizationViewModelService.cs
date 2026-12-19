using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;
using System.Threading;
using System.Web.Configuration;
using Elmah;
using Microsoft.AspNet.Identity;
using Newtonsoft.Json;
using PPN.API.Helper;
using PPN.API.ViewModel;
using PPN.API.ViewModel.Organization;
using PPN.Entities.StoredProcedures.Models;
using PPN.Entities.StoredProcedures.Models.License;
using PPN.Entities.StoredProcedures.Models.Org;
using PPN.Entities.StoredProcedures.Models.Payment;
using PPN.Service.License;
using PPN.Service.Organization;
using PPN.Service.Payment;
using System.IO;
using System.Web;
using PPN.Entities.StoredProcedures.Models.Message;
using PPN.Service.User;

namespace PPN.API.ViewModelService
{
    public interface IOrganizationViewModelService
    {
        CommonResponseModel GetOrganizationApp(int orgId);
        CommonResponseModel GetPlayerOrganizationApp(int userId);
        CommonResponseModel SaveOrganizationApp(OrganizationAppInput model);
        CommonResponseModel DeleteOrganizationApp(int OrganizationAppId);
        CommonResponseModel GetCoachApp(int userId);
        CommonResponseModel SaveCoachApp(CoachAppInput model);
        CommonResponseModel DeleteCoachApp(int coachAppId);
        List<int> OrgAdminCoachListGet(int organizationId);
        List<int> OrgAdminCoachListGetByCode(int organizationId);
        CommonResponseModel SearchOrg_Player_Coach(SearchViewModel model);
        CommonResponseModel GetPPNTransactionFee(int orgId);

        CommonResponseModel UpdateOrgOwner(int orgId, int assignedOwnerUserId, ref string msgType, ref string msgText);
        CommonResponseModel GetBankAccountList(int orgId);
        CommonResponseModel GetBankAccountById(int bankAccountId);
        CommonResponseModel UpdateBankAccount(BankAccount_UpdateInputViewModel model);
        CommonResponseModel DeleteBankAccountById(int bankAccountId);
        CommonResponseModel OrgSetupWizard(OrganizationSetupWizardViewModel model);
        CommonResponseModel SaveOrgSharedFile(OrgSharedFileViewModel model);
        CommonResponseModel DeleteOrgSharedFile(OrgSharedFileDeleteViewModel model);

        CommonResponseModel DeleteOrgUploadedDocForPlayer(int? UserId = 0, int? OrgId = 0, int? UserDocId = 0);

        CommonResponseModel GetOrgSharedFiles(int orgId, int? userId = 0);

        CommonResponseModel GetOrgSharedFileById(int fileId, int orgId, int? userId = 0);



        CommonResponseModel GetMessageSnippetList(int orgId);
        CommonResponseModel UpdateMessageSnippet(MessageSnippet_UpdateViewModel model);
        CommonResponseModel DeleteMessageSnippet(int snippetId, int? orgId);
        CommonResponseModel GetOrgAccessToken(int orgId, bool isNewToken);
        CommonResponseModel OrgAccessTokenUpdate(OrgAccessToken_UpdateViewModel model);
        OrgTokenValidate_GetModel ValidateOrgToken(string tokenGuid);

        CommonResponseModel GetAllOrgsWithAdminPermission(int? orgId = 0, int? requestingUserid = 0, bool isSportsWise = false);

        CommonResponseModel GetPlayerDocAndOrgPlayerDocViewModelkSrvV2(OrgPlayerDocsViewModel model);
        CommonResponseModel GetRecruitingCoaches(RecruitingCoachInputViewModel model);

    }
    public class OrganizationViewModelService : IOrganizationViewModelService
    {
        private readonly IOrganizationService _organizationService;
        private readonly IOrganizationCoachService _organizationCoachService;
        private readonly CustomUserManager _userManager;
        private readonly ILicenseService _licenseService;
        private readonly IBillPaymentViewModelService _billPaymentViewModelService;
        private readonly IQueuedEmailViewModelService _queuedEmailViewModelService;
        private readonly IBillPaymentService _billPaymentService;

        private readonly IDocSharedWithService _docSharedWithService;

        public OrganizationViewModelService(IOrganizationService organizationService, IOrganizationCoachService organizationCoachService, ILicenseService licenseService,
            IBillPaymentViewModelService billPaymentViewModelService, IQueuedEmailViewModelService queuedEmailViewModelService, IBillPaymentService billPaymentService, IDocSharedWithService docSharedWithService)
        {
            _organizationService = organizationService;
            _organizationCoachService = organizationCoachService;
            _licenseService = licenseService;
            _billPaymentViewModelService = billPaymentViewModelService;
            _queuedEmailViewModelService = queuedEmailViewModelService;
            _billPaymentService = billPaymentService;
            _userManager = Startup.UserManagerFactory();
            _docSharedWithService = docSharedWithService;
        }
        public CommonResponseModel GetOrganizationApp(int orgId)
        {
            var userid = CommonHelper.ReqUserId();
            var data = _organizationService.GetOrganizationApp(userid, orgId);
            var returnModel = new CommonResponseModel
            {
                Data = data,
                Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } }
            };
            return returnModel;
        }

        public CommonResponseModel GetPlayerOrganizationApp(int userId)
        {

            var data = _organizationService.GetPlayerOrganizationApp(userId);
            var returnModel = new CommonResponseModel
            {
                Data = data,
                Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } }
            };
            return returnModel;
        }
        public CommonResponseModel SaveOrganizationApp(OrganizationAppInput model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var input = new OrganizationApp_UpdateInput
            {
                OrganizationAppId = model.OrganizationAppId,
                ActionType = model.OrganizationAppId == 0 ? "ADD" : "UPDATE",
                Name = model.Name,
                URL = model.URL,
                DisplayInChildOrg = model.DisplayInChildOrg ?? false,
                ImageURL = model.ImageURL,
                OrganizationId = model.OrganizationId,
                CreatedBy = user.UserId,
                CreatedOnUTC = DateTime.UtcNow,
                MsgText = "",
                MsgType = "",
                ReturnPrimaryID = ""
            };

            _organizationService.SaveOrganizationApp(ref input);
            var returnmodel = new CommonResponseModel();
            if (input.MsgType != "OK")
                returnmodel.IsError = true;
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = input.MsgText } };
            returnmodel.Data = input.ReturnPrimaryID;
            return returnmodel;
        }

        public CommonResponseModel DeleteOrganizationApp(int OrganizationAppId)
        {
            var input = new OrganizationApp_UpdateInput
            {
                ActionType = "DELETE",
                OrganizationAppId = OrganizationAppId
            };
            _organizationService.DeleteOrganizationApp(ref input);
            var returnmodel = new CommonResponseModel();
            if (input.MsgType != "OK")
                returnmodel.IsError = true;
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = input.MsgText } };
            returnmodel.Data = input.ReturnPrimaryID;
            return returnmodel;
        }

        public CommonResponseModel GetCoachApp(int userId)
        {
            var data = _organizationService.GetCoachApp(userId);
            var returnModel = new CommonResponseModel
            {
                Data = data,
                Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } }
            };
            return returnModel;
        }

        public CommonResponseModel SaveCoachApp(CoachAppInput model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var input = new CoachApp_UpdateInput
            {
                CoachAppId = model.CoachAppId,
                ActionType = model.CoachAppId == 0 ? "ADD" : "UPDATE",
                Name = model.Name,
                URL = model.URL,
                ImageURL = model.ImageURL,
                UserId = model.UserId,
                CreatedBy = user.UserId,
                CreatedOnUTC = model.CreatedOnUTC,
                MsgText = "",
                MsgType = "",
                ReturnPrimaryID = ""
            };

            _organizationService.SaveCoachApp(ref input);
            var returnmodel = new CommonResponseModel();
            if (input.MsgType != "OK")
                returnmodel.IsError = true;
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = input.MsgText } };
            returnmodel.Data = input.ReturnPrimaryID;
            return returnmodel;
        }

        public CommonResponseModel DeleteCoachApp(int coachAppId)
        {
            var input = new CoachApp_UpdateInput
            {
                ActionType = "DELETE",
                CoachAppId = coachAppId
            };
            _organizationService.DeleteCoachApp(ref input);
            var returnmodel = new CommonResponseModel();
            if (input.MsgType != "OK")
                returnmodel.IsError = true;
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = input.MsgText } };
            returnmodel.Data = input.ReturnPrimaryID;
            return returnmodel;
        }

        public List<int> OrgAdminCoachListGet(int organizationId)
        {
            var data = _organizationCoachService.OrgAdminCoachListGet(organizationId);
            return data.Select(x => x.UserId).ToList();
        }

        public List<int> OrgAdminCoachListGetByCode(int organizationId)
        {
            return _organizationCoachService.OrgAdminCoachListGetByCode(organizationId);
        }

        public CommonResponseModel SearchOrg_Player_Coach(SearchViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var input = new OrgSearchModel { Name = model.Name };
            if (model.Name.Contains(" "))
            {
                var temp = model.Name.Split(' ');
                if (temp.Any())
                {
                    input.FirstName = temp[0];
                    input.LastName = temp[1];
                }
            }
            else
            {
                input.FirstName = model.Name;
                input.LastName = "";
            }
            input.PlayerSearch = model.PlayerSearch;
            input.OrganizationId = model.OrganizationId;
            input.OrganizationSearch = model.OrganizationSearch;
            input.CoachSearch = model.CoachSearch;
            input.Requestinguser = user.UserId;
            input.PageNumber = model.PageNumber;
            input.PageSize = model.PageSize;
            input.ShowAll = model.ShowAll;

            var data = _organizationService.SearchOrg_Player_Coach(input);
            foreach (var item in data.SearchOutputModels)
            {
                item.Image = !string.IsNullOrEmpty(item.Image) ? WebConfigurationManager.AppSettings["ApiURL"] + item.Image : null;
            }

            var returnModel = new CommonResponseModel
            {
                Data = data,
                Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } }
            };
            return returnModel;
        }

        public CommonResponseModel GetRecruitingCoaches(RecruitingCoachInputViewModel model)
        {
            var input = new GetRecruitingCoachInputModel()
            {
                OrganizationId = model.OrganizationId ?? 0,
                GetFromAllOrganization = model.GetFromAllOrganization ?? false,
                PageNumber = model.PageNumber ?? 1,
                PageSize = model.PageSize ?? 20,
                ShowAll = model.ShowAll,
                Field = model.Field,
                Dir = model.Dir,
                SearchText = model.SearchText
            };

            var data = _organizationService.GetRecruitingCoaches(input);

            var returnModel = new CommonResponseModel
            {
                Data = new RecruitingCoachOutputModel_Pagination
                {
                    RecruitingCoachList = data.RecruitingCoachList,
                    Pagination = data.Pagination
                },
                Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } }
            };
            return returnModel;
        }

        public CommonResponseModel GetPPNTransactionFee(int orgId)
        {
            var data = _organizationService.GetPPNTransactionFee(orgId, null);
            var returnModel = new CommonResponseModel();
            returnModel.Data = data;
            returnModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } };
            return returnModel;
        }

        public CommonResponseModel UpdateOrgOwner(int orgId, int assignedOwnerUserId, ref string msgType, ref string msgText)
        {
            var returnModel = new CommonResponseModel();

            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            try
            {
                _organizationCoachService.OrgCoachOwnerUpdate(orgId, assignedOwnerUserId, user.UserId, ref msgType, ref msgText);

                if (msgType != "OK")
                {
                    returnModel.IsError = true;
                    returnModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = msgText } };
                    return returnModel;
                }
                returnModel.Message = new List<KeyValue> { new KeyValue { Key = "Success", Value = msgText } };
                return returnModel;
            }
            catch (Exception ex)
            {
                returnModel.IsError = true;
                returnModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = ex.Message } };
                return returnModel;
            }


        }

        #region BankAccount

        public CommonResponseModel GetBankAccountList(int orgId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var returnModel = new CommonResponseModel();
            try
            {
                var data = _organizationService.GetBankAccountList(orgId, user.UserId);
                returnModel.Data = data;
                returnModel.IsError = false;
                returnModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } };
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                returnModel.IsError = true;
                returnModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() } };
            }
            return returnModel;
        }

        public CommonResponseModel GetBankAccountById(int bankAccountId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = _organizationService.GetBankAccountById(bankAccountId, user.UserId);
            var returnModel = new CommonResponseModel();
            returnModel.Data = data;
            returnModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } };
            return returnModel;
        }

        public CommonResponseModel UpdateBankAccount(BankAccount_UpdateInputViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var returnModel = new CommonResponseModel();

            try
            {
                var spModel = new BankAccount_UpdateInput();
                spModel.BankAccountId = model.BankAccountId ?? 0;
                spModel.ActionType = (spModel.BankAccountId > 0) ? "UPDATE" : "ADD";
                spModel.AccountName = model.AccountName;
                spModel.AccountNumber = model.AccountNumber;
                spModel.BankName = model.BankName;
                spModel.Address = model.Address;
                spModel.CountryId = model.CountryId;
                spModel.StateId = model.StateId;
                spModel.City = model.City;
                spModel.ZipCode = model.ZipCode;
                spModel.PhoneNumber = model.PhoneNumber;
                spModel.RoutingNumber = model.RoutingNumber;
                spModel.OrganizationId = model.OrganizationId;
                spModel.RequestingUserId = user.UserId;

                _organizationService.BankAccountUpdate(ref spModel);

                if (spModel.MsgType != "OK")
                {
                    returnModel.IsError = true;
                    returnModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = spModel.MsgText } };
                    return returnModel;
                }
                returnModel.IsError = false;
                returnModel.Message = new List<KeyValue> { new KeyValue { Key = "Success", Value = spModel.MsgText } };
                return returnModel;
            }
            catch (Exception ex)
            {
                returnModel.IsError = true;
                returnModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = ex.Message } };
                return returnModel;
            }
        }

        public CommonResponseModel DeleteBankAccountById(int bankAccountId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var returnModel = new CommonResponseModel();

            try
            {
                var spModel = new BankAccount_UpdateInput();
                spModel.BankAccountId = bankAccountId;
                spModel.ActionType = "DELETE";
                spModel.RequestingUserId = user.UserId;

                _organizationService.BankAccountUpdate(ref spModel);

                if (spModel.MsgType != "OK")
                {
                    returnModel.IsError = true;
                    returnModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = spModel.MsgText } };
                    return returnModel;
                }
                returnModel.IsError = false;
                returnModel.Message = new List<KeyValue> { new KeyValue { Key = "Success", Value = spModel.MsgText } };
                return returnModel;
            }
            catch (Exception ex)
            {
                returnModel.IsError = true;
                returnModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = ex.Message } };
                return returnModel;
            }
        }

        public CommonResponseModel OrgSetupWizard(OrganizationSetupWizardViewModel model)
        {
            var setupSuccessModel = new OrgSetupWizardSuccessModel();
            var outputModel = new CommonResponseModel();
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

            var licenseLookupName = _licenseService.GetLicenseTypeForDdl().Where(x => x.LicensceTypeId == model.LicenseTypeId).FirstOrDefault().LookupName;
            if (licenseLookupName.ToLower() == "premium" && model.NumberOfTeamLicense > 0)
            {
                outputModel.IsError = true;
                outputModel.MsgCode = "Invalid data";
                return outputModel;
            }
            else if (licenseLookupName.ToLower() == "teamlicense" && (model.NumberOfTeamLicense < 0 || model.NumberOfTeamLicense == null))
            {
                outputModel.IsError = true;
                outputModel.MsgCode = "Number of Team License must be at least 1";
                return outputModel;
            }

            var orgSetup = new OrganizationSetupWizard
            {
                //org ingo
                OrganizationTypeId = model.OrganizationTypeId ?? 0,
                OrganizationName = model.OrganizationName,
                PPNDomain = model.PPNDomain,
                RequestingUserId = user.UserId,
                Website = model.Website,
                League = model.League,
                GoverningOrganization = model.GoverningOrganization,
                ParentId = model.ParentId,
                OrgEmailAddress = model.OrgEmailAddress,
                OrgSportsId = model.OrgSportsId,
                OrgAddress1 = model.OrgAddress1,
                OrgAddress2 = model.OrgAddress2,
                OrgCity = model.OrgCity,
                OrgStateId = model.OrgStateId,
                OrgCountryId = model.OrgCountryId,
                OrgZipCode = model.OrgZipCode,
                TimeZone = model.TimeZone,
                //License 
                LicenseTypeId = model.LicenseTypeId,
                NumberOfPlayers = model.NumberOfPlayers,
                NumberOfTeamLicense = model.NumberOfTeamLicense,
                IsTeamLicense = model.NumberOfTeamLicense > 0 ? true : false,
                IsPaymentusingPPN = model.IsPaymentusingPPN,
                IsDirectDeposit = model.IsDirectDeposit,
                PaymentFrequency = model.PaymentFrequency,
                PPNPackageIds = model.PPNPackageIds,
                IsTrial = model.IsTrial,
                LicenseAmount = model.LicenseAmount,
                // parameter for Mailing address
                MailingAddressType = model.MailingAddressType,
                MailingAddress1 = model.MailingAddress1,
                MailingAddress2 = model.MailingAddress2,
                MailingCity = model.MailingCity,
                MailingCountryId = model.MailingCountryId,
                MailingStateId = model.MailingStateId,
                MailingZipCode = model.MailingZipCode,
                MailingApartmentSuite = model.MailingApartmentSuite,
                //Parameter for Bank
                AccountName = model.AccountName,
                AccountNumber = model.AccountNumber,
                RoutingNumber = model.RoutingNumber,
                BankName = model.BankName,
                BankAddress = model.BankAddress,
                BillingCountryId = model.BillingCountryId,
                BillingStateId = model.BillingCountryId,
                BillingCity = model.BillingCity,
                BillingZipCode = model.BillingZipCode,
                BillingFirstName = model.BillingFirstName,
                BillingLastName = model.BillingLastName,
                BillingApartmentSuite = model.BillingApartmentSuite,
                MsgType = "",
                MsgText = ""
            };
            if (orgSetup.IsDirectDeposit != true)
            {
                orgSetup.MailingAddressType = (int)CommonEnums.AddressType.Mailing;
            }
            orgSetup.BillingAddressType = (int)CommonEnums.AddressType.Billing;
            //ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(orgSetup)));
            if (model.OrganizationId == null || model.OrganizationId <= 0)
            {
                _organizationService.SetupOrganizationWizard(ref orgSetup);
                if (orgSetup.MsgType == "OK")
                {
                    _queuedEmailViewModelService.NewOrganizationRegistration(Convert.ToInt32(orgSetup.ReturnPrimaryId), user);
                    setupSuccessModel.OrgSetupSuccess = true;
                    setupSuccessModel.OrgId = orgSetup.ReturnPrimaryId;
                    setupSuccessModel.BillingAddressId = orgSetup.ReturnBillingAddressId;
                }
            }
            else
            {
                setupSuccessModel.OrgSetupSuccess = true;
                setupSuccessModel.OrgId = orgSetup.ReturnPrimaryId;
                orgSetup.MsgType = "OK";
                orgSetup.ReturnPrimaryId = model.OrganizationId;
            }
            if (orgSetup.MsgType == "OK" && orgSetup.IsTrial != true && orgSetup.ReturnPrimaryId != null && orgSetup.ReturnPrimaryId > 0)
            {
                var data = new OrgLicenseBillGetInputModel
                {
                    OrganizationId = orgSetup.ReturnPrimaryId,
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
                        if (model.BillingAddressId == null || model.BillingAddressId <= 0)
                        {
                            model.BillingAddressId = billdetail.BillingAddressId;
                        }
                        var paymentModel = new OrgLicensePaymentCardInputViewModel
                        {
                            CreditCardNumber = model.CreditCardNumber,
                            CardExpirationMonth = model.CardExpirationMonth,
                            CardExpirationYear = model.CardExpirationYear,
                            CardCvv2 = model.CardCvv2,
                            BillingAddressId = orgSetup.ReturnBillingAddressId ?? model.BillingAddressId,
                            CardName = model.CardName,
                            PaymentMethodSystemName = "CreditCard",
                            BillTotal = billdetail.CheckOutPrice,
                            OrganizationId = orgSetup.ReturnPrimaryId,
                            OrgLicenseBillIds = billids,
                            OrgLicensePaymentId = billdetail.OrgLicensePaymentId,
                            SaveCreditCard = model.SaveCreditCard
                        };
                        var paymentResponse = _billPaymentViewModelService.OrgLicensePaymentUpdate(paymentModel);
                        if (paymentResponse.IsError == false)
                        {
                            //Save Credit Card 
                            if (model.SaveCreditCard == true)
                            {
                                var cardNumberData = new OrgCardNumber_UpdateInput
                                {
                                    ActionType = "UPDATE",
                                    CardType = CreditCardUtility.GetCardTypeFromNumber(model.CreditCardNumber).ToString(),
                                    CardName = model.CardName,
                                    MaskedCreditCardNumber = CreditCardUtility.GetMaskedCreditCardNumber(model.CreditCardNumber),
                                    CardNumber = EncryptionHelper.Encrypt(model.CreditCardNumber),
                                    CardCvv2 = EncryptionHelper.Encrypt(model.CardCvv2),
                                    CardExpirationMonth = EncryptionHelper.Encrypt(model.CardExpirationMonth),
                                    CardExpirationYear = EncryptionHelper.Encrypt(model.CardExpirationYear),
                                    OrganizationId = data.OrganizationId,
                                    BillingAddressId = model.BillingAddressId,
                                    IsPrimary = true

                                };
                                cardNumberData.CardName = model.CardName;
                                cardNumberData.UserId = user.UserId;
                                try
                                {
                                    _billPaymentService.OrgCardNumberUpdate(ref cardNumberData);
                                }
                                catch (Exception ex)
                                {
                                    ErrorSignal.FromCurrentContext().Raise(ex);
                                    //throw;
                                }

                            }
                            setupSuccessModel.PaymentSuccess = true;
                            setupSuccessModel.PaidAmount = "$" + Decimal.Round(Convert.ToDecimal(billdetail.CheckOutPrice), 2).ToString(CultureInfo.InvariantCulture);
                        }
                        else
                        {
                            paymentResponse.Data = setupSuccessModel;
                            return paymentResponse;
                        }
                    }
                }
            }
            outputModel.Data = setupSuccessModel;
            outputModel.IsError = orgSetup.MsgType != "OK";
            outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = orgSetup.MsgText } };
            return outputModel;
        }

        public CommonResponseModel SaveOrgSharedFile(OrgSharedFileViewModel model)
        {
            var outputModel = new CommonResponseModel();

            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

            OrgSharedFileModel inputModel = new OrgSharedFileModel();
            inputModel.UploadedBy = user.UserId;
            inputModel.FileId = model.FileId ?? 0;
            inputModel.Filename = model.Filename;
            inputModel.FileLocation = model.FilePath;
            inputModel.FileExtension = Path.GetExtension(model.FileExtension);
            inputModel.OrganizationId = model.OrganizationId;
            inputModel.DocumentTypeId = model.DocumentTypeId;
            inputModel.ShareWith = model.ShareWith;

            _organizationService.SaveOrgSharedFile(inputModel);
            if (inputModel.MsgType != "OK")
            {
                outputModel.IsError = true;
            }
            outputModel.Message.Add(new KeyValue()
            {
                Key = "",
                Value = inputModel.MsgText
            });
            return outputModel;
        }

        public CommonResponseModel DeleteOrgSharedFile(OrgSharedFileDeleteViewModel model)
        {
            var outputModel = new CommonResponseModel();

            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            OrgSharedFileDeleteModel inputModel = new OrgSharedFileDeleteModel();
            inputModel.FileId = model.FileId;
            inputModel.OrganizationId = model.OrganizationId;
            inputModel.RequestingUserId = user.UserId;

            _organizationService.DeleteOrgSharedFile(inputModel);

            if (inputModel.MsgType != "OK")
            {
                outputModel.IsError = true;
            }
            else
            {
                //var data = _organizationService.GetOrgSharedFileDetail(inputModel.FileId, inputModel.OrganizationId, user.UserId).FirstOrDefault();
                if (!string.IsNullOrEmpty(inputModel.FilePath))
                {
                    var fileLocation = HttpContext.Current.Server.MapPath(inputModel.FilePath);
                    if (File.Exists(fileLocation))
                    {
                        File.Delete(fileLocation);
                    }
                }
            }
            outputModel.Message.Add(new KeyValue()
            {
                Key = "",
                Value = inputModel.MsgText
            });
            return outputModel;
        }


        public CommonResponseModel DeleteOrgUploadedDocForPlayer(int? UserId = 0, int? OrgId = 0, int? UserDocId = 0)
        {
            var outputModel = new CommonResponseModel();

            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            OrgUploadDocForPlayerDeleteModel inputModel = new OrgUploadDocForPlayerDeleteModel();

            inputModel.OrganizationId = OrgId ?? 0;
            inputModel.RequestingUserId = user.UserId;
            // inputModel.UserId = UserId ?? 0;
            inputModel.UserDocId = UserDocId ?? 0;
            _organizationService.DeleteOrgUploatedForPlayer(inputModel);

            if (inputModel.MsgType != "OK")
            {
                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = inputModel.MsgText } };
                return outputModel;
            }

            outputModel.Message.Add(new KeyValue()
            {
                Key = "",
                Value = inputModel.MsgText
            });
            return outputModel;
        }

        public CommonResponseModel GetOrgSharedFiles(int orgId, int? userId = 0)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var _userId = user.UserId;
            if (userId > 0)
                _userId = userId ?? 0;
            var rootUrl = CommonHelper.GetApiRootUrl();
            var data = _organizationService.GetOrgSharedFileDetail(0, orgId, _userId, rootUrl);
            var returnModel = new CommonResponseModel();
            try
            {
                var uri = HttpContext.Current.Request.Url.Scheme + "://" + HttpContext.Current.Request.Url.Authority + HttpContext.Current.Request.ApplicationPath;
                foreach (var item in data)
                {
                    var extension = Path.GetExtension(item.Filename);
                    string imagefile;
                    switch (extension)
                    {
                        case ".doc":
                        case ".docx":
                        case ".ppt":
                        case ".pptx":
                            imagefile = "doc.png";
                            break;
                        case ".xls":
                        case ".xlsx":
                            imagefile = "excel.png";
                            break;
                        case ".pdf":
                            imagefile = "pdf.png";
                            break;
                        case ".jpg":
                        case ".JPG":
                        case ".jpeg":
                        case ".png":
                        case ".PNG":
                            imagefile = "img.png";
                            break;
                        default:
                            imagefile = "doc.png";
                            break;
                    }
                    item.ThumbImagePath = uri + "Content/images/" + imagefile;
                }
            }
            catch (Exception e)
            {
                returnModel.IsError = true;
                returnModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = e.InnerException.ToString() } };
                return returnModel;
            }

            returnModel.Data = data;
            returnModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } };
            return returnModel;
        }



        public CommonResponseModel GetPlayerDocAndOrgPlayerDocViewModelkSrvV2(OrgPlayerDocsViewModel model)
        {
            var returnModel = new CommonResponseModel();
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var _userId = user.UserId;

            var inputModel = new OrgPlayerDocSpInputModel()
            {
                UserId = model.UserId,
                RequestingUserId = _userId,
                OrganizationId = model.OrgId,
                PlayerId = model.PlayerId,
                PageNumber = model.PageNumber,
                PageSize = model.PageSize,
                MsgText = "",
                MsgType = "",
                ShowAll = false,
                URL = model.Url,
            };
            try
            {
                var data = _docSharedWithService.GetOrgPlayerDocV2(inputModel);
                returnModel.IsError = false;
                returnModel.Data = data.Item1;
                returnModel.Pagination = data.Item2;
            }
            catch (Exception ex)
            {
                returnModel.IsError = true;
                returnModel.Message = new List<KeyValue>() { new KeyValue() { Key = "Exception", Value = ex.Message } };
            }

            return returnModel;
        }


        public CommonResponseModel GetOrgSharedFileById(int fileId, int orgId, int? userId = 0)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var _userId = user.UserId;
            if (userId > 0)
                _userId = userId ?? 0;
            var rootUrl = CommonHelper.GetApiRootUrl();
            var data = _organizationService.GetOrgSharedFileDetail(fileId, orgId, _userId, "");
            var returnModel = new CommonResponseModel();
            try
            {
                var uri = HttpContext.Current.Request.Url.Scheme + "://" + HttpContext.Current.Request.Url.Authority + HttpContext.Current.Request.ApplicationPath;
                foreach (var item in data)
                {
                    var extension = Path.GetExtension(item.Filename);
                    string imagefile;
                    switch (extension)
                    {
                        case ".doc":
                        case ".docx":
                        case ".ppt":
                        case ".pptx":
                        case ".xls":
                        case ".xlsx":
                            imagefile = "doc.png";
                            break;
                        case ".pdf":
                            imagefile = "pdf.png";
                            break;
                        case ".jpg":
                        case ".JPG":
                        case ".jpeg":
                        case ".png":
                        case ".PNG":
                            imagefile = "img.png";
                            break;
                        default:
                            imagefile = "doc.png";
                            break;
                    }
                    item.ThumbImagePath = uri + "Content/images/" + imagefile;
                }
            }
            catch (Exception e)
            {
                returnModel.IsError = true;
                returnModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = e.InnerException.ToString() } };
                return returnModel;
            }

            returnModel.Data = data.FirstOrDefault();
            returnModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } };
            return returnModel;
        }

        #endregion

        #region Message Snippet

        public CommonResponseModel GetMessageSnippetList(int orgId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var returnModel = new CommonResponseModel();
            try
            {
                var data = _organizationService.GetMessageSnippetList(orgId);
                returnModel.Data = data;
                returnModel.IsError = false;
                returnModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } };
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                returnModel.IsError = true;
                returnModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() } };
            }
            return returnModel;
        }

        public CommonResponseModel UpdateMessageSnippet(MessageSnippet_UpdateViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var returnModel = new CommonResponseModel();

            try
            {
                var spModel = new MessageSnippet_UpdateSpModel();
                spModel.SnippetId = model.SnippetId;
                spModel.ActionType = (spModel.SnippetId > 0) ? "UPDATE" : "ADD";
                spModel.Title = model.Title;
                spModel.Subject = model.Subject;
                spModel.Body = model.Body;
                spModel.RequestingUserId = user.UserId;
                spModel.OrganizationId = model.OrganizationId;

                _organizationService.MessageSnippetUpdate(ref spModel);

                if (spModel.MsgType != "OK")
                {
                    returnModel.IsError = true;
                    returnModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = spModel.MsgText } };
                    return returnModel;
                }
                returnModel.IsError = false;
                returnModel.Message = new List<KeyValue> { new KeyValue { Key = "Success", Value = spModel.MsgText } };
                return returnModel;
            }
            catch (Exception ex)
            {
                returnModel.IsError = true;
                returnModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = ex.Message } };
                return returnModel;
            }
        }

        public CommonResponseModel DeleteMessageSnippet(int snippetId, int? orgId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var returnModel = new CommonResponseModel();

            try
            {
                var spModel = new MessageSnippet_UpdateSpModel();
                spModel.SnippetId = snippetId;
                spModel.ActionType = "DELETE";
                spModel.RequestingUserId = user.UserId;
                spModel.OrganizationId = orgId;

                _organizationService.MessageSnippetUpdate(ref spModel);

                if (spModel.MsgType != "OK")
                {
                    returnModel.IsError = true;
                    returnModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = spModel.MsgText } };
                    return returnModel;
                }
                returnModel.IsError = false;
                returnModel.Message = new List<KeyValue> { new KeyValue { Key = "Success", Value = spModel.MsgText } };
                return returnModel;
            }
            catch (Exception ex)
            {
                returnModel.IsError = true;
                returnModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = ex.Message } };
                return returnModel;
            }
        }

        #endregion

        #region OrgAccessToken

        public CommonResponseModel GetOrgAccessToken(int orgId, bool isNewToken)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = _organizationService.GetOrgAccessToken(orgId, user.UserId);
            if (isNewToken)
            {
                data.TokenGUID = Convert.ToString(Guid.NewGuid());
            }

            var returnModel = new CommonResponseModel();
            returnModel.Data = data;
            returnModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } };
            return returnModel;
        }

        public CommonResponseModel OrgAccessTokenUpdate(OrgAccessToken_UpdateViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var input = new OrgAccessToken_SpUpdateModel
            {
                OrganizationId = model.OrganizationId,
                OrgAccessTokenId = model.OrgAccessTokenId,
                IPAddress = model.IpAddress,
                DomainName = model.DomainName,
                TokenGUID = model.TokenGUID,
                IsActive = model.IsActive,
                MsgText = "",
                MsgType = "",
                ReturnPrimaryID = "",
                Remarks = model.Remarks,
                RequestingUserId = user.UserId
            };

            var returnmodel = new CommonResponseModel();
            _organizationService.OrgAccessTokenUpdate(ref input);

            if (input.MsgType != "OK")
                returnmodel.IsError = true;
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = input.MsgText } };
            returnmodel.Data = input.ReturnPrimaryID;
            return returnmodel;
        }

        #endregion

        public OrgTokenValidate_GetModel ValidateOrgToken(string tokenGuid)
        {
            return _organizationService.ValidateOrgToken(tokenGuid);
        }

        public CommonResponseModel GetAllOrgsWithAdminPermission(int? orgId = 0, int? requestingUserid = 0, bool isSportsWise = false)
        {
            var returnModel = new CommonResponseModel();
            try
            {
                var spModel = new OrgGetAllWithAdminPermissionModel();
                spModel.OrganizationId = orgId;
                spModel.RequestingUserId = requestingUserid;
                spModel.SameSportsOnly = isSportsWise;
                spModel.MsgText = "";
                spModel.MsgType = "";
                var data = _organizationService.OrganizationGetAllWithAdminPermission(ref spModel);

                if (spModel.MsgType != "OK")
                {
                    returnModel.IsError = true;
                    returnModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = spModel.MsgText } };
                    return returnModel;
                }
                returnModel.IsError = false;
                returnModel.Data = data;
                returnModel.Message = new List<KeyValue> { new KeyValue { Key = "Success", Value = spModel.MsgText } };
                return returnModel;
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                returnModel.IsError = true;
                returnModel.Data = null;
                returnModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() } };
            }
            return returnModel;
        }
    }
}