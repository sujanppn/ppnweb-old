using PPN.API.ViewModel;
using PPN.Service.Organization;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using Microsoft.AspNet.Identity;
using System.Threading;
using PPN.Entities.StoredProcedures.Models.Org;
using System.Web.Configuration;
using PPN.API.Helper;
using Elmah;

namespace PPN.API.ViewModelService
{
    public interface IOrgGroupViewModelService
    {
        CommonResponseModel GetOrgGroup(OrganizationViewModel model);
        CommonResponseModel GetOrgGroupMember(OrgGroupMemberViewModel model);
        CommonResponseModel SaveOrgGroup(OrgGroupInputViewModel model);
        CommonResponseModel OrgGroupGuidUpdate(OrgGroupGuidUpdateViewModel model, bool renewDate = false);
        CommonResponseModel DeleteOrgGroup(int OrgGroupId, int organizationId);
        CommonResponseModel PlayerToGroupUpdate(int userid, int groupid, int? seasonId = 0);
    }
    public class OrgGroupViewModelService : IOrgGroupViewModelService
    {
        private readonly IOrganizationService _organizationService;
        private readonly CustomUserManager _userManager;
        private readonly INotificationViewModelService _notificationViewModelService;
        private readonly IQueuedEmailViewModelService _queuedEmailViewModelService;

        public OrgGroupViewModelService(IOrganizationService organizationService, INotificationViewModelService notificationViewModelService,
            IQueuedEmailViewModelService queuedEmailViewModelService)
        {
            _organizationService = organizationService;
            _userManager = Startup.UserManagerFactory();
            _notificationViewModelService = notificationViewModelService;
            _queuedEmailViewModelService = queuedEmailViewModelService;
        }

        public CommonResponseModel GetOrgGroup(OrganizationViewModel model)
        {
            var input = new OrgGroup_GetInput
            {
                OrganizationId = model.OrganizationId,
                PageNumber = model.PageNumber,
                PageSize = model.PageSize,
                ShowAll = model.ShowAll,
                SearchText = model.SearchText,
                Field = model.Field,
                Dir = model.Dir
            };
            var data = _organizationService.GetOrgGroup(input);
            var returnModel = new CommonResponseModel();
            returnModel.Data = data;
            returnModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } };
            return returnModel;
        }

        public CommonResponseModel GetOrgGroupMember(OrgGroupMemberViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var input = new OrgGroupMember_GetInput
            {
                OrgGroupId = model.OrgGroupId,
                PageNumber = model.PageNumber,
                PageSize = model.PageSize,
                ShowAll = model.ShowAll,
                RequestingUserId = user.UserId,
                RootURL = WebConfigurationManager.AppSettings["ApiURL"]
            };

            var data = _organizationService.GetOrgGroupMember(input);
            var returnModel = new CommonResponseModel();
            returnModel.Data = data;
            returnModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } };
            return returnModel;
        }

        public CommonResponseModel SaveOrgGroup(OrgGroupInputViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var input = new OrgGroup_UpdateInput
            {
                OrgGroupId = model.OrgGroupId,
                ActionType = model.OrgGroupId == 0 ? "ADD" : "UPDATE",
                OrganizationId = model.OrganizationId,
                Name = model.Name,
                ShortName = model.ShortName,
                UserIds = string.Join(",", model.UserIds),
                CreatedBy = user.UserId,
                CreatedDate = DateTime.UtcNow,
                DeletedBy = null,
                DeletedDate = null,
                RequestingUserId = user.UserId,
                GroupGUID = model.GroupGUID,
                URLActiveFrom = model.URLActiveFrom,
                URLActiveTo = model.URLActiveTo,
                MsgText = "",
                MsgType = "",
                ReturnPrimaryID = ""
            };

            _organizationService.SaveOrgGroup(ref input);
            var returnmodel = new CommonResponseModel();
            if (input.MsgType != "OK")
                returnmodel.IsError = true;
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = input.MsgText } };
            returnmodel.Data = input.ReturnPrimaryID;
            return returnmodel;
        }

        public CommonResponseModel OrgGroupGuidUpdate(OrgGroupGuidUpdateViewModel model, bool renewDate = false)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var input = new OrgGroup_GetInput
            {
                OrgGroupId = model.OrgGroupId,
                RequestingUserId = user.UserId,
                OrganizationId=model.OrgId,
                ShowAll = 1,
                PageNumber=1,
                PageSize=1
            };

            var returnmodel = new CommonResponseModel();
            var data = _organizationService.GetOrgGroup(input);
            if (data == null || data.Groups == null || data.Groups.Count == 0)
            {
                returnmodel.IsError = true;
                returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Invalid group id" } };
                return returnmodel;
                //error herere
            }
            var group = data.Groups[0];
            if (group.GroupGUID == null)
            {
                group.GroupGUID = Guid.NewGuid();
                //group.URLActiveFrom = DateTime.UtcNow;
                //group.URLActiveTo = DateTime.UtcNow.AddMonths(1);
            }
            if (renewDate || model.RenewDate == true)
            {
                // group.URLActiveFrom = DateTime.UtcNow;
                group.URLActiveTo = model.URLActiveTo;
            }
            if (group.URLActiveFrom == null)
                group.URLActiveFrom = DateTime.UtcNow;

            var inputNew = new OrgGroup_UpdateInput
            {
                OrgGroupId = Convert.ToInt32(model.OrgGroupId),
                ActionType = "URLUPDATE",
                RequestingUserId = user.UserId,
                OrganizationId = group.OrganizationId,
                GroupGUID = group.GroupGUID,
                URLActiveFrom = group.URLActiveFrom,
                URLActiveTo = group.URLActiveTo,
                MsgText = "",
                MsgType = "",
                ReturnPrimaryID = ""
            };
            _organizationService.SaveOrgGroup(ref inputNew);
            if (inputNew.MsgType != "OK")
                returnmodel.IsError = true;
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = inputNew.MsgText } };
            returnmodel.Data = group;
            return returnmodel;



        }

        public CommonResponseModel DeleteOrgGroup(int OrgGroupId, int organizationId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var input = new OrgGroup_UpdateInput
            {
                OrgGroupId = OrgGroupId,
                OrganizationId = organizationId,
                ActionType = "DELETE",
                DeletedBy = user.UserId,
                DeletedDate = DateTime.UtcNow,
                RequestingUserId = user.UserId,
                MsgText = "",
                MsgType = "",
                ReturnPrimaryID = ""
            };

            _organizationService.SaveOrgGroup(ref input);
            var returnmodel = new CommonResponseModel();
            if (input.MsgType != "OK")
                returnmodel.IsError = true;
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = input.MsgText } };
            returnmodel.Data = input.ReturnPrimaryID;
            return returnmodel;
        }

        public CommonResponseModel PlayerToGroupUpdate(int userid, int groupid, int? seasonId = 0)
        {

            var input = new PlayerToGroupUpdateModel
            {
                OrgGroupId = groupid,
                SeasonId = seasonId,
                RequestingUserId = userid,
                MsgText = "",
                MsgType = "",
            };
            _organizationService.PlayerToGroupUpdate(ref input);
            var returnmodel = new CommonResponseModel();
            if (input.MsgType != "OK")
            {
                returnmodel.IsError = true;
            }
            else
            {
                // Send notifications and emails
                var emailNotifModel = _organizationService.GetOrgGroupEmailNotifModel(groupid, userid.ToString(), "GRP001");

                try
                {
                    _notificationViewModelService.SendOrgGroupJoinNotificationToOrgAdmins(emailNotifModel);
                }
                catch (Exception ex)
                {
                    ErrorSignal.FromCurrentContext().Raise(ex);
                }

                try
                {
                    string templateBody = CommonHelper.RenderPartial("~/Views/EmailTemplates/OrgGroup/JoinGroupSuccess.cshtml", emailNotifModel);
                    string templateBodyAdmin = CommonHelper.RenderPartial("~/Views/EmailTemplates/OrgGroup/JoinGroupSuccessAdmin.cshtml", emailNotifModel);
                    _queuedEmailViewModelService.SendEmailForOrgGroupJoinFromPublicUrl(emailNotifModel, "JoinGroupSuccess", templateBody, templateBodyAdmin);
                }
                catch (Exception ex)
                {
                    ErrorSignal.FromCurrentContext().Raise(ex);
                }
            }

            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = input.MsgText } };
            return returnmodel;
        }
    }
}