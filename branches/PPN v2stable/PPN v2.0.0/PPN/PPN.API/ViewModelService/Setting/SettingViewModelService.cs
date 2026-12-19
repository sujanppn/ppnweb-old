using Microsoft.AspNet.Identity;
using PPN.API.Helper;
//using Newtonsoft.Json;
//using PPN.API.Areas.Admin.Models;
//using PPN.API.Helper;
//using PPN.API.Models.Kendoui;
//using PPN.API.Plugins.Payments.AuthorizeNet;
//using PPN.API.Providers;
using PPN.API.ViewModel;
using PPN.API.ViewModel.Setting;
using PPN.Entities.StoredProcedures.Models.Setting;
using PPN.Service.Setting;
using System;
using System.Collections.Generic;
using System.Threading;

namespace PPN.API.ViewModelService.Setting
{

    public interface ISettingViewModelService
    {
        CommonResponseModel GetNotificationSettingList();
        CommonResponseModel NotificationSettingUpdate(NotificationSettingUpdateViewModel model);
        CommonResponseModel GetUserNotificationSettingList(int orgId);
        CommonResponseModel UserDefaultSettingUpdate(UserDefaultSettingInputModel model);
    }
    public class SettingViewModelService : ISettingViewModelService
    {
        private readonly CustomUserManager _userManager;
        private readonly ISettingServices _settingService;

        public SettingViewModelService(ISettingServices settingServices)
        {
            _userManager = Startup.UserManagerFactory();
            _settingService = settingServices;
        }

        public CommonResponseModel GetNotificationSettingList()
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            //var userType = user.GetType();
            var data = _settingService.GetNotificationSettingList("CO", user.UserId);
            var returnModel = new CommonResponseModel();
            returnModel.Data = data;
            returnModel.Message = new List<KeyValue> { new KeyValue { Key = "Ok", Value = "Success" } };
            return returnModel;
        }

        public CommonResponseModel GetUserNotificationSettingList(int orgId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = _settingService.GetUserNotificationSettingList(orgId, user.UserId, user.UserId);
            var returnModel = new CommonResponseModel();
            returnModel.Data = data;
            returnModel.Message = new List<KeyValue> { new KeyValue { Key = "Ok", Value = "Success" } };
            return returnModel;
        }

        public CommonResponseModel NotificationSettingUpdate(NotificationSettingUpdateViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

            var modelXml = "<ArrayOfModule>";

            if (model.ListNotificationSettingItemModel.Count > 0)
            {
                foreach (var item in model.ListNotificationSettingItemModel)
                {
                    modelXml += string.Format("<Modules><ModuleCode>{0}</ModuleCode><BlockPushNotification>{1}</BlockPushNotification><BlockEmail>{2}</BlockEmail></Modules>", item.ModuleCode, item.BlockPushNotification, item.BlockEmail);
                }
            }
            modelXml += "</ArrayOfModule>";

            var sendModel = new NotificationSettingUpdate()
            {
                ApplyToAllOrg = model.ApplyToAllOrg,
                ModuleXML = modelXml,
                UserId=user.UserId,
                RequestingUserId=user.UserId,
                OrganizationId=model.OrganizationId,
                MsgText="",
                MsgType=""
            };
            _settingService.UserNotificationUnsubscribeUpdate(ref sendModel);
            var returnModel = new CommonResponseModel();
            if (sendModel.MsgType=="Ok")
            returnModel.Data = sendModel;
            returnModel.Message = new List<KeyValue> { new KeyValue() { Key = "Success", Value = sendModel.MsgText } };
            return returnModel;
        }

        public CommonResponseModel UserDefaultSettingUpdate(UserDefaultSettingInputModel model)
        {
            var userId = CommonHelper.ReqUserId();
            var sendModel = new UserDefaultSettingUpdateModel()
            {
                ActionFor=model.ActionFor,
                DefaultCalendarView=model.DefaultCalendarView,
                DefaultSportsId=model.DefaultSportsId,
                UserId = userId,
                RequestingUserId = userId,
                DefaultOrganizationId = model.DefaultOrganizationId,
                MsgText = "",
                MsgType = ""
            };
            _settingService.UserDefaultSettingUpdate(ref sendModel);
            var returnModel = new CommonResponseModel();
            if (sendModel.MsgType == "Ok")
                returnModel.Data = sendModel;
            returnModel.Message = new List<KeyValue> { new KeyValue() { Key = "Success", Value = sendModel.MsgText } };
            return returnModel;
        }
    }
}