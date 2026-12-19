using System.Collections.Generic;
using System.Threading;
using PPN.API.ViewModel;
using PPN.Entities.StoredProcedures.Models.Contract;
using PPN.Service.Contract;
using PPN.Service.User;
using PPN.API.Providers;
using System.Net.Http;
using System.IO;
using System.Web;
using System;
using Elmah;
using PPN.API.ViewModelService.Notification;
using PPN.Entities.StoredProcedures.Models.Org;
using PPN.API.Helper;

namespace PPN.API.ViewModelService
{
    public interface IPlayerContractViewModelService
    {
        CommonResponseModel UpdatePlayerContract(PlayerContractUpdateViewModel contract);
        CommonResponseModel GetPlayerContractList(int playerUserId, int organizationId, bool activeOnly = false);
        CommonResponseModel UpdatePlayerContractDoc(PlayerContractDocUpdateViewModel contractDoc);
        string GetUserContractFilePath(string code);
        string GetUserSignedContractFilePath(string code);
        CommonResponseModel GetContractDocHistory(int contractId);
        CommonResponseModel DelUserContract(int contractId);
        CommonResponseModel GetMyContracts(bool activeOnly, int? userId = 0);
        CommonResponseModel UploadContractDocFile(HttpContent httpContent);
    }

    public class PlayerContractViewModelService : IPlayerContractViewModelService
    {
        private readonly IPlayerContractService _playerContractService;
        private readonly IOrgMembershipNotificationViewModelService _organizationContractNotificationViewModelService;
        private readonly IUserInfoService _userInfoService;
        private readonly IFileUploadProvider _fileUploadProvider;
        private readonly IOrganizationInfoService _organizationInfoService;
        private readonly IUserLibraryService _userLibraryService;
        private readonly IOrgMembershipNotificationViewModelService _orgMembershipNotificationViewModelService;
        public PlayerContractViewModelService(IUserLibraryService userLibraryService, IPlayerContractService playerContractService, IUserInfoService userInfoService, IOrganizationInfoService organizationInfoService,
            IOrgMembershipNotificationViewModelService organizationContractNotificationViewModelService,
            IFileUploadProvider fileUploadProvider, IOrgMembershipNotificationViewModelService membershipNotificationViewModelService)
        {
            _playerContractService = playerContractService;
            _userInfoService = userInfoService;
            _organizationInfoService = organizationInfoService;
            _orgMembershipNotificationViewModelService = membershipNotificationViewModelService;
            _fileUploadProvider = fileUploadProvider;
            _userLibraryService = userLibraryService;
            _organizationContractNotificationViewModelService = organizationContractNotificationViewModelService;
        }
        public CommonResponseModel UpdatePlayerContract(PlayerContractUpdateViewModel contract)
        {
            var user = _userInfoService.GetUserByName(Thread.CurrentPrincipal.Identity.Name);

            var receiver = _userInfoService.GetUserById(contract.UserId);
            
            int getSportsId = 0;
            string orgName = "";
            _userLibraryService.GetSportsIdAndNameOfOrganization(contract.OrganizationId, ref getSportsId, ref orgName);
            var response = new CommonResponseModel();
            var pContract = new OrgPlayerContractStatus_UpdateInput()
            {
                ActionType = contract.OrgPlayerContractStatusId == 0 ? "ADD" : "UPDATE",
                ContractStatusId = contract.ContractStatusId,
                EffectiveDate = contract.EffectiveDate,
                EffectiveToDate = contract.EffectiveToDate,
                MsgType = "",
                MsgText = "",
                OrganizationId = contract.OrganizationId,
                OrgPlayerContractStatusId = contract.OrgPlayerContractStatusId,
                RequestingUserId = user.UserId,
                UserId = contract.UserId,
                ContractPrice = contract.ContractPrice,
                IsMonthlyPayment = contract.IsMonthlyPayment,
                Note = contract.Note,
                OrgContractTypeId = contract.OrgContractTypeId,
                RenewalDate = contract.RenewalDate,
                PaidAmount = contract.PaidAmount,
                ContractSignedDate = contract.ContractSignedDate,
                IsMembershipContract = contract.IsMembershipContract
            };

            _playerContractService.UpdatePlayerContract(ref pContract);
            if (pContract.MsgType == "OK")
            {
                //pContract.OrgContractTypeId
                //if (pContract.ActionType== "ADD")
                //{
                if (contract.SendContract ?? false)
                {
                    var destinationRelativePath = string.Empty;
                    if (pContract.OrgContractTypeId != null || pContract.OrgContractTypeId != 0)
                    {
                        string fileName = System.Guid.NewGuid().ToString();
                        string relativePath = "~/OrgContracts/{OrgId}/{UserId}/";
                        string contractType_MsgType = string.Empty, contractType_MsgText = string.Empty;
                        var contractTypeDetail = _organizationInfoService.GetOrgContractTypeDetail(pContract.OrgContractTypeId ?? 0, user.UserId, ref contractType_MsgType, ref contractType_MsgText);

                        if (contractTypeDetail != null && !string.IsNullOrEmpty(contractTypeDetail.ContractFile))
                        {
                            var contractTypeFile = System.Web.HttpContext.Current.Server.MapPath(contractTypeDetail.ContractFile);

                            relativePath = relativePath.Replace("{OrgId}", (pContract.OrganizationId ?? 0).ToString()).Replace("{UserId}", (contract.UserId).ToString());
                            var destinationFileName = fileName + Path.GetExtension(contractTypeFile);
                            destinationRelativePath = Path.Combine(relativePath, destinationFileName);
                            var destinationContractFile = System.Web.HttpContext.Current.Server.MapPath(destinationRelativePath);
                            var directory = Path.GetDirectoryName(destinationContractFile);
                            if (!Directory.Exists(directory))
                            {
                                Directory.CreateDirectory(directory);
                            }
                            File.Copy(contractTypeFile, destinationContractFile);
                        }
                    }

                    var docUpdateModel = new PlayerContractDocUpdateViewModel()
                    {
                        ActionType = "ADD",
                        ContractFile = destinationRelativePath,
                        Notes = contract.ContractDocNote,
                        OrgPlayerContractStatusId = int.Parse(pContract.ReturnPrimaryID),
                        RequestingUserId = user.UserId
                    };

                    var docUpdateResponse = this.UpdatePlayerContractDoc(docUpdateModel);
                    if (docUpdateResponse.IsError)
                    {
                        response = docUpdateResponse;
                    }
                }
                //}
                else
                {
                    response.IsError = false;
                    response.Message = new List<KeyValue>();
                    response.Data = pContract.ReturnPrimaryID;
                }

                if(contract.SendContract == true)
                {
                    try
                    {
                        ContractUpdatedNotificationModel notificationModel = new ContractUpdatedNotificationModel();
                        //var newMember = input.UserIds.Split(',').Select(x => int.Parse(x));
                        //notificationModel.Receivers = newMember.ToList();
                        notificationModel.OrgName = orgName;
                        notificationModel.OrgId = Convert.ToInt32(contract.OrganizationId);
                        notificationModel.Receivers = new List<int>();
                        notificationModel.Receivers.Add(contract.UserId);
                        notificationModel.UserId = contract.UserId;
                        notificationModel.PlayerEmail = receiver.UserEmail;
                        notificationModel.PlayerName = receiver.FirstName + " " + receiver.LastName;
                        //         _contractNotificationService.ContractUpdatedNotification(notificationModel);
                        _organizationContractNotificationViewModelService.ContractUpdatedNotification(notificationModel);
                    }
                    catch (Exception ex)
                    {

                    }
                }
            }
            else
            {
                response.IsError = true;
                response.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = pContract.MsgText } };
                response.Data = null;
            }

            return response;
        }

        public CommonResponseModel GetPlayerContractList(int playerUserId, int organizationId, bool activeOnly = false)
        {
            var user = _userInfoService.GetUserByName(Thread.CurrentPrincipal.Identity.Name);

            var returnData = _playerContractService.GetUserContracts(playerUserId, organizationId, user.UserId, activeOnly);

            var response = new CommonResponseModel()
            {
                IsError = false,
                Message = new List<KeyValue>(),
                Data = returnData
            };
            return response;
        }

        public CommonResponseModel UpdatePlayerContractDoc(PlayerContractDocUpdateViewModel contractDoc)
        {
            var user = _userInfoService.GetUserByName(Thread.CurrentPrincipal.Identity.Name);

            var response = new CommonResponseModel();
            var pContractDoc = new OrgPlayerContractDoc_UpdateInput()
            {
                ActionType = contractDoc.ActionType,
                ContractDocCode = contractDoc.ContractDocCode ?? System.Guid.NewGuid().ToString(),
                ContractFile = contractDoc.ContractFile,
                MsgType = "",
                MsgText = "",
                Notes = contractDoc.Notes,
                SignedNotes = contractDoc.Notes,
                OrgPlayerContractDocId = contractDoc.OrgPlayerContractDocId,
                OrgPlayerContractStatusId = contractDoc.OrgPlayerContractStatusId,
                RequestingUserId = user.UserId,
                ReturnPrimaryID = ""
            };
            if (pContractDoc.ActionType == "ADD")
            {
                pContractDoc.SignedNotes = null;
            }
            else
            {
                pContractDoc.Notes = null;
            }

            _playerContractService.UpdatePlayerContractDoc(ref pContractDoc);
            if (pContractDoc.MsgType == "OK")
            {
                response.IsError = false;
                response.Message = new List<KeyValue>();
                response.Data = pContractDoc.ReturnPrimaryID;
            }
            else
            {
                response.IsError = true;
                response.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = pContractDoc.MsgText } };
                response.Data = null;
            }

            return response;
        }

        public string GetUserContractFilePath(string code)
        {
            var user = _userInfoService.GetUserByName(Thread.CurrentPrincipal.Identity.Name ?? string.Empty);
            var userId = user == null ? 0 : user.UserId;
            var filePath = _playerContractService.GetContractDocByCode(code, userId);
            if (!string.IsNullOrEmpty(filePath))
            {
                try
                {
                    return HttpContext.Current.Server.MapPath(filePath);
                }
                catch (Exception ex)
                {
                    ErrorSignal.FromCurrentContext().Raise(ex);
                    return string.Empty;
                }
            }
            else
            {
                return string.Empty;
            }
        }

        public string GetUserSignedContractFilePath(string code)
        {
            var user = _userInfoService.GetUserByName(Thread.CurrentPrincipal.Identity.Name);

            var filePath = _playerContractService.GetSignedContractDocByCode(code, user.UserId);
            if (!string.IsNullOrEmpty(filePath))
            {
                try
                {
                    return HttpContext.Current.Server.MapPath(filePath);
                }
                catch (Exception ex)
                {
                    ErrorSignal.FromCurrentContext().Raise(ex);
                    return string.Empty;
                }
            }
            else
            {
                return string.Empty;
            }
        }

        public CommonResponseModel GetContractDocHistory(int contractId)
        {
            var user = _userInfoService.GetUserByName(Thread.CurrentPrincipal.Identity.Name);

            string msgType = string.Empty, msgText = string.Empty;
            var returnData = _playerContractService.GetContractDocHistory(contractId, user.UserId, ref msgType, ref msgText);

            if (msgType == "OK")
            {
                var response = new CommonResponseModel()
                {
                    IsError = false,
                    Message = new List<KeyValue>(),
                    Data = returnData
                };
                return response;
            }
            else
            {
                var errorResponse = new CommonResponseModel()
                {
                    IsError = true,
                    Message = new List<KeyValue> { new KeyValue() { Key = "", Value = msgText } },
                    Data = returnData
                };
                return errorResponse;
            }
        }

        public CommonResponseModel DelUserContract(int contractId)
        {
            var user = _userInfoService.GetUserByName(Thread.CurrentPrincipal.Identity.Name);

            var response = new CommonResponseModel();
            var pContract = new OrgPlayerContractStatus_UpdateInput()
            {
                ActionType = "DELETE",
                MsgType = "",
                MsgText = "",
                OrgPlayerContractStatusId = contractId,
                RequestingUserId = user.UserId,
                ReturnPrimaryID = "",
                UserId = 0
            };

            _playerContractService.UpdatePlayerContract(ref pContract);
            if (pContract.MsgType == "OK")
            {
                response.IsError = false;
                response.Message = new List<KeyValue>();
                response.Data = pContract.ReturnPrimaryID;
            }
            else
            {
                response.IsError = true;
                response.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = pContract.MsgText } };
                response.Data = null;
            }

            return response;
        }

        public CommonResponseModel GetMyContracts(bool activeOnly, int? userId = 0)
        {
            var user = _userInfoService.GetUserByName(Thread.CurrentPrincipal.Identity.Name);
            var _userId = user.UserId;
            if (userId > 0)
            {
                _userId = userId ?? 0;
            }
            var returnData = _playerContractService.GetMyContracts(0, _userId, activeOnly);
            var response = new CommonResponseModel()
            {
                IsError = false,
                Message = new List<KeyValue>(),
                Data = returnData
            };
            return response;
        }

        public CommonResponseModel UploadContractDocFile(HttpContent httpContent)
        {
            var outputModel = new CommonResponseModel() { IsError = false };

            var uploadedFilePath = string.Empty;
            var actualDocPath = string.Empty;
            var tempPath = "~/temp";
            var relativePath = "~/OrgContracts/{OrgId}/{UserId}/";
            var allowedExtensions = new string[] { ".pdf" };
            var model = new ContractDocUploadViewModel();
            var tempContractFile = string.Empty;
            var destinationContractFile = string.Empty;

            var user = _userInfoService.GetUserByName(Thread.CurrentPrincipal.Identity.Name);

            try
            {
                string fileName = System.Guid.NewGuid().ToString();

                var errorList = _fileUploadProvider.MultiPartContentParser(tempPath, fileName, allowedExtensions, httpContent, ref model, out fileName);
                if (errorList == null)
                {
                    var contractDetail = _playerContractService.GetUserContractDetail(user.UserId, model.ContractId);
                    if (contractDetail != null)
                    {
                        tempContractFile = HttpContext.Current.Server.MapPath(Path.Combine(tempPath, fileName));
                        var destinationRelativePath = string.Empty;
                        relativePath = relativePath.Replace("{OrgId}", contractDetail.OrganizationId.ToString()).Replace("{UserId}", contractDetail.UserId.ToString());
                        destinationRelativePath = Path.Combine(relativePath, fileName);
                        destinationContractFile = HttpContext.Current.Server.MapPath(destinationRelativePath);

                        var directory = Path.GetDirectoryName(destinationContractFile);
                        if (!Directory.Exists(directory))
                        {
                            Directory.CreateDirectory(directory);
                        }
                        File.Move(tempContractFile, destinationContractFile);

                        var docUpdateModel = new PlayerContractDocUpdateViewModel()
                        {
                            ActionType = "UPDATE",
                            ContractFile = destinationRelativePath,
                            Notes = model.Notes,
                            OrgPlayerContractStatusId = model.ContractId,
                            RequestingUserId = user.UserId,
                        };

                        var docUpdateResponse = this.UpdatePlayerContractDoc(docUpdateModel);
                        if (docUpdateResponse.IsError)
                        {
                            File.Delete(destinationContractFile);
                            outputModel = docUpdateResponse;
                        }

                        // Send notification to the contract sender that contract has been acknowledged
                        if(!docUpdateResponse.IsError)
                        {
                            try
                            {
                                ContractAcknowledgedNotificationModel notificationModel = new ContractAcknowledgedNotificationModel();
                                notificationModel.OrgName = contractDetail.OrganizationName;
                                notificationModel.OrganizationId = Convert.ToInt32(contractDetail.OrganizationId);
                                notificationModel.Receivers = new List<int>();
                                notificationModel.OrganizationName = contractDetail.OrganizationName;
                                notificationModel.UserFullName = user.FirstName + " " + user.LastName;
                                // _contractNotificationService.ContractAcknowledgedNotification(notificationModel);
                                _organizationContractNotificationViewModelService.ContractAcknowledgedNotification(notificationModel);
                            }
                            catch (Exception ex)
                            {
                            }
                        }
                    }
                    else
                    {
                        outputModel.IsError = true;
                        outputModel.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Contract not found." } };
                    }

                }
                else
                {
                    outputModel.IsError = true;
                    outputModel.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Error occurred while file processing." } };
                }

                return outputModel;
            }
            catch (Exception ex)
            {
                if (File.Exists(tempContractFile))
                {
                    File.Delete(tempContractFile);
                }
                if (File.Exists(destinationContractFile))
                {
                    File.Delete(destinationContractFile);
                }
                ErrorSignal.FromCurrentContext().Raise(ex);
                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Error occurred while processing." } };
                return outputModel;
            }
        }
    }
}