using Elmah;
using Newtonsoft.Json;
using PPN.API.Helper;
using PPN.API.ViewModel;
using PPN.API.ViewModel.Parent;
using PPN.Entities.StoredProcedures.Models;
using PPN.Entities.StoredProcedures.Models.EmailScheduler;
using PPN.Service.Common;
using PPN.Service.Notification;
using PPN.Service.Parent;
using PPN.Service.User;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Web;

namespace PPN.API.ViewModelService.Parent
{

    public interface IParentViewModelService
    {
        CommonResponseModel ParentPlayerMap(ParentPlayerMapViewModel model);
        CommonResponseModel GetListParentPlayerMaped(string requestedBy);
        CommonResponseModel ParentPlayerMapCancel(int mapId);
        CommonResponseModel SendRequestToParentByPlayer(RequestToParentByPlayerModel model);
        CommonResponseModel PlayerParentMapAcceptVm(string guid);

        CommonResponseModel RemoveParentMappedByPlayer(string emailId);
        CommonResponseModel ParentPlayerMapJoinVm(int requestingUserId = 0);
        CommonResponseModel ParentPlayersGetJsonGet();
    }

    public class ParentViewModelService : IParentViewModelService
    {

        private readonly Repository.Pattern.UnitOfWork.IUnitOfWorkAsync _unitOfWorkAsync;
        private readonly IParentServices _parentService;
        private readonly CustomUserManager _userManager;
        private readonly IQueuedEmailSpService _queuedEmailService;
        private readonly ICommonSystemAndJobService _commonSystemAndJobService;
        private readonly IUserInfoService _userInfoService;
        private readonly PPN.Service.User.IFamilyInfoService _familyInfoService;

        public ParentViewModelService(Repository.Pattern.UnitOfWork.IUnitOfWorkAsync unitOfWorkAsync, IParentServices parentService, IQueuedEmailSpService queuedEmailSpService, ICommonSystemAndJobService commonSystemAndJobService, PPN.Service.User.IFamilyInfoService familyInfoService,
            IUserInfoService userInfoService)
        {
            _unitOfWorkAsync = unitOfWorkAsync;
            _parentService = parentService;
            _userManager = Startup.UserManagerFactory();
            _queuedEmailService = queuedEmailSpService;
            _commonSystemAndJobService = commonSystemAndJobService;
            _familyInfoService = familyInfoService;
            _userInfoService = userInfoService;
        }
        public CommonResponseModel ParentPlayerMap(ParentPlayerMapViewModel model)
        {
            var returnModel = new CommonResponseModel();
            try
            {

                //  var user=_userManager.FindByEmailAsync
                var user = _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name).Result;
                //var parentPlayerMapModel = new ParentPlayerMapModel()
                //{
                //    FirstName = model.FirstName,
                //    LastName = model.LastName,
                //    DateOfBirth = Convert.ToDateTime(model.DateOfBirth),
                //    Gender = model.Gender,
                //    SportsId = Convert.ToInt32(model.SportsId),
                //    RequestingUserId = user.UserId,
                //    UserEmail = model.UserEmail,
                //};
                var parentPlayerMapRequestModel = new ParentPlayerMapRequestModel()
                {
                    FirstName = model.FirstName,
                    LastName = model.LastName,
                    DateOfBirth = Convert.ToDateTime(model.DateOfBirth),
                    Gender = model.Gender,
                    SportsId = Convert.ToInt32(model.SportsId),
                    RequestingUserId = user.UserId,
                    UserEmail = model.UserEmail,
                    RequestFrom = "Parent"
                };

                _parentService.ParentPlayerMap(ref parentPlayerMapRequestModel);

                try
                {
                    var familyInfo = new PPN.Entities.Models.User.FamilyInfo()
                    {
                        CreatedBy = user.UserId,
                        CreatedDate = DateTime.UtcNow,
                        Email = user.UserEmail.ToLower().Trim(),
                        FirstName = user.FirstName,
                        IsActive = true,
                        IsEmergerncyContact = true,
                        LastName = user.LastName,
                        MiddleName = string.Empty,
                        ReceiveNotification = true,
                        RelationId = model.RelationId ?? 0,
                        UserId = parentPlayerMapRequestModel.OutUserId ?? 0,
                        AllowManageProfile = true,
                        UseAsGuardian = true,
                        CountryId = model.CountryId ?? 1
                    };
                    _familyInfoService.Insert(familyInfo);
                    _unitOfWorkAsync.SaveChanges();
                }
                catch (Exception ex)
                {

                }
                if (parentPlayerMapRequestModel.MsgType == "OK")
                {
                    // var template = _commonSystemAndJobService.GetMessageTemplateByName("RequestToParentByPlayer");

                    var template = _commonSystemAndJobService.GetMessageTemplateByName("RequestToPlayerByParent");

                    if (template != null)
                    {
                        var templateModel = new PlayerParentMapRequestEmailViewModel
                        {
                            Guid = parentPlayerMapRequestModel.RequestGUID,
                            Email = parentPlayerMapRequestModel.UserEmail,
                            FirstName = parentPlayerMapRequestModel.FirstName,
                            LastName = parentPlayerMapRequestModel.LastName,
                            RequestFromName = user.FullName
                        };
                        string templateBody = CommonHelper.RenderPartial("~/Views/EmailTemplates/ParentPlayer/ParentToPlayerMapRequest.cshtml", templateModel);
                        template.Subject = template.Subject;
                        var emailToSend = new QueuedEmail_UpdateInput()
                        {
                            ActionType = "ADD",
                            Priority = 20,
                            CreatedOnUtc = DateTime.UtcNow,
                            SentOnUtc = DateTime.UtcNow,
                            Subject = template.Subject,
                            Body = templateBody,
                            EmailAccountId = template.EmailAccountId,
                            From = template.Email,
                            FromName = template.EmailAccountName,
                            Bcc = "",
                            CC = "",
                            To = model.UserEmail,
                            ToName = model.FirstName
                        };
                        _queuedEmailService.UpdateQueuedEmail(ref emailToSend);
                    }
                    returnModel.IsError = false;
                    returnModel.Message.Add(new KeyValue { Key = "", Value = "OK" });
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

        public CommonResponseModel GetListParentPlayerMaped(string requestedBy)
        {
            var returnModel = new CommonResponseModel();
            try
            {
                var user = _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name).Result;
                returnModel.Data = _parentService.ListOfParentPlayerMap(user.UserId, requestedBy);
                returnModel.IsError = false;
                returnModel.MsgCode = "Ok";
            }
            catch (Exception ex)
            {
                returnModel.IsError = true;
                returnModel.Message.Add(new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() });
                ErrorSignal.FromCurrentContext().Raise(ex);
            }
            return returnModel;
        }

        public CommonResponseModel ParentPlayerMapCancel(int mapId)
        {
            var returnModel = new CommonResponseModel();
            try
            {
                var user = _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name).Result;
                var model = new ParentPlayerMapCancelModel()
                {
                    MapId = mapId,
                    RequestingUserId = user.UserId,
                    MsgText = "",
                    MsgType = "",
                    Remarks = ""
                };
                _parentService.ParentPlayerMapCancel(user.UserId, mapId, ref model);
                if (model.MsgType == "OK")
                {
                    returnModel.MsgCode = "Ok";
                    returnModel.Message.Add(new KeyValue { Key = "Ok", Value = model.MsgText });
                }
                else
                {
                    returnModel.IsError = true;
                    returnModel.MsgCode = "";
                    returnModel.Message.Add(new KeyValue { Key = "", Value = model.MsgText });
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

        public CommonResponseModel SendRequestToParentByPlayer(RequestToParentByPlayerModel model)
        {

            ///save process if true send email
            ///var inputmodel=firm last,email, guid=guid.gui;
            ///link https://ppnsports.com/parentrequest/guid
            ///
            var returnModel = new CommonResponseModel();
            var user = _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name).Result;
            var parentPlayerMapRequestModel = new ParentPlayerMapRequestModel()
            {
                UserEmail = model.Email,
                FirstName = model.FirstName,
                LastName = model.LastName,
                RequestingUserId = user.UserId,
                RequestFrom = model.RequestFrom,
                MsgText = "",
                MsgType = "",
                OutUserId = 0
            };

            try
            {
                //  var parentUser = _userManager.FindByNameAsync(model.Email).Result;
                var parentUser = _userInfoService.GetUserByEmail(model.Email);

                string templateBody = "";

                _parentService.ParentToPlayerRequest(ref parentPlayerMapRequestModel);
                if (parentPlayerMapRequestModel.MsgType == "OK")
                {
                    var template = _commonSystemAndJobService.GetMessageTemplateByName("RequestToParentByPlayer");
                    if (template != null)
                    {
                        var templateModel = new PlayerParentMapRequestEmailViewModel
                        {
                            Guid = parentPlayerMapRequestModel.RequestGUID,
                            Email = parentPlayerMapRequestModel.UserEmail,
                            FirstName = parentPlayerMapRequestModel.FirstName,
                            LastName = parentPlayerMapRequestModel.LastName,
                            RequestFromName = user.FullName
                        };

                        if (parentUser == null)
                        {
                            templateBody = CommonHelper.RenderPartial("~/Views/EmailTemplates/ParentPlayer/PlayerParentMapRequest.cshtml", templateModel);
                        }
                        else
                        {
                            templateBody = CommonHelper.RenderPartial("~/Views/EmailTemplates/ParentPlayer/PlayerParentMapRequestUserFinded.cshtml", templateModel);
                        }

                        template.Subject = template.Subject;
                        var emailToSend = new QueuedEmail_UpdateInput()
                        {
                            ActionType = "ADD",
                            Priority = 20,
                            CreatedOnUtc = DateTime.UtcNow,
                            SentOnUtc = DateTime.UtcNow,
                            Subject = template.Subject,
                            Body = templateBody,
                            EmailAccountId = template.EmailAccountId,
                            From = template.Email,
                            FromName = template.EmailAccountName,
                            Bcc = "",
                            CC = "",
                            To = model.Email,
                            ToName = model.FirstName
                        };
                        _queuedEmailService.UpdateQueuedEmail(ref emailToSend);
                    }
                }
                else
                {
                    if (parentPlayerMapRequestModel.MsgType == "ERROR")
                    {
                        returnModel.IsError = true;
                        returnModel.MsgCode = parentPlayerMapRequestModel.MsgType;
                        returnModel.Message.Add(new KeyValue { Key = "", Value = parentPlayerMapRequestModel.MsgText });
                    }
                    else
                    {
                        returnModel.MsgCode = parentPlayerMapRequestModel.MsgType;
                        returnModel.Message.Add(new KeyValue { Key = "", Value = parentPlayerMapRequestModel.MsgText });
                    }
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

        public CommonResponseModel PlayerParentMapAcceptVm(string guid)
        {
            var returnModel = new CommonResponseModel();
            int? requestingUserid = null;
            try
            {
                var user = _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name).Result;
                if(user !=null){
                    requestingUserid = user.UserId;
                }
                else
                {
                   requestingUserid = null;
                }
            }catch(Exception e)
            {

            }

            try
            {
                var model = new PlayerParentMapAcceptModel
                {
                    RequestGUID = guid,
                    RequestingUserId = requestingUserid
                };
                _parentService.PlayerParentMapAccept(ref model);
                if (model.MsgType == "OK")
                {
                    returnModel.Data = model.RequestStatus;
                }
                else
                {
                    if (model.MsgType == "ERROR")
                    {
                        if (model.RequestStatus != null && model.RequestStatus != "")
                        {
                            returnModel.Data = model.RequestStatus;
                            returnModel.Message.Add(new KeyValue { Key = "", Value = model.MsgText });
                        }
                        else
                        {
                            returnModel.IsError = true;
                            returnModel.MsgCode = model.MsgType;
                            returnModel.Data = model.RequestStatus;
                            returnModel.Message.Add(new KeyValue { Key = "", Value = model.MsgText });
                        }
                    }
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


        public CommonResponseModel RemoveParentMappedByPlayer(string emailId)
        {

            var user = _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name).Result;

            var returnModel = new CommonResponseModel();
            try
            {
                var model = new RemoveParentMappedModel
                {
                    EmailId = emailId,
                    RequestingUserId = user.UserId
                };
                _parentService.RemoveParentMappedByPlayer(ref model);
                if (model.MsgType == "OK")
                {
                    returnModel.Data = null;
                    returnModel.Message = null;
                    returnModel.MsgCode = "OK";
                }
                else
                {
                    if (model.MsgType == "ERROR")
                    {
                        returnModel.IsError = true;
                        returnModel.MsgCode = model.MsgType;
                        returnModel.Data = null;
                        returnModel.Message.Add(new KeyValue { Key = "", Value = model.MsgText });
                    }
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


        public CommonResponseModel ParentPlayerMapJoinVm(int requestingUserId = 0)
        {
            var returnModel = new CommonResponseModel();
            try
            {
                if (requestingUserId == 0)
                {
                    var user = _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name).Result;
                    requestingUserId = user.UserId;
                }
                var parentPlayerMapJoin = new ParentPlayerMapJoin()
                {
                    RequestingUserId = requestingUserId,
                };
                _parentService.ParentPlayerMapJoin(ref parentPlayerMapJoin);
                if (parentPlayerMapJoin.MsgType == "OK")
                {
                    returnModel.MsgCode = "Ok";
                    returnModel.Message.Add(new KeyValue { Key = "", Value = parentPlayerMapJoin.MsgText });
                }
                else
                {
                    if (parentPlayerMapJoin.MsgType == "ERROR")
                    {
                        returnModel.IsError = true;
                        returnModel.MsgCode = parentPlayerMapJoin.MsgType;
                        returnModel.Message.Add(new KeyValue { Key = "", Value = parentPlayerMapJoin.MsgText });
                    }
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

        public CommonResponseModel ParentPlayersGetJsonGet()
        {
            var user = _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name).Result;
            var lookupJson = string.Empty;
            _parentService.ParentPlayersGetJson(user.UserId, ref lookupJson);
            var lookupJsonObj = JsonConvert.DeserializeObject(lookupJson);
            var returnModel = new CommonResponseModel();
            returnModel.Data = lookupJsonObj;
            return returnModel;
        }
    }
}