using System.Collections.Generic;
using System.Threading;
using Microsoft.AspNet.Identity;
using Newtonsoft.Json;
using PPN.API.Helper;
using PPN.API.ViewModel;
using PPN.Entities.StoredProcedures.Models.Kpm;
using PPN.Service.Kpm;

namespace PPN.API.ViewModelService
{
    public interface IKpmViewModelService
    {
        CommonResponseModel SaveKpm(KpmInputViewModel model);
        CommonResponseModel DeleteKpm(int kpmId,int? userId=0);
        CommonResponseModel GetKpmLookup(int typeId, int subtypeId, int sportsId, string lookupFor);
        CommonResponseModel GetKpm(KpmGetInputViewModel inputModel);
        CommonResponseModel BiometricsKpmReportGet(int kpmId, int userId, int kpmYear, int kpmMonth);
        CommonResponseModel ActivityKpmReportGet(int kpmId, int userId, int kpmYear, int kpmMonth);
        CommonResponseModel StatsKpmReportGet(int kpmId, int userId, int kpmYear, int kpmMonth);
        CommonResponseModel GetOrgKpmDetail(int kpmId);
        CommonResponseModel SaveOrgKpm(KpmInputViewModel model);
        CommonResponseModel GetAssignedOrgKpm(int orgId, int userId);
        CommonResponseModel GetOrgKpmList(KpmGetInputViewModel model);
        CommonResponseModel GetOrgKpmPlayerList(GetKpmPlayerParams model);
    }
    public class KpmViewModelService : IKpmViewModelService
    {
        private readonly CustomUserManager _userManager;
        private readonly IKpmService _kpmService;
        public KpmViewModelService(IKpmService kpmService)
        {
            _userManager = Startup.UserManagerFactory();
            _kpmService = kpmService;

        }

        public CommonResponseModel SaveKpm(KpmInputViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var userId = user.UserId;
            if (model.UserId.HasValue && model.UserId > 0)
            {
                userId = model.UserId ?? 0;
            }
            var input = new KpmUpdateInputModel
            {
                ActionType = (model.KpmId == 0) ? "ADD" : "UPDATE",
                KpmId = model.KpmId,
                RequestingUserId = user.UserId,
                SportsId = model.SportsId,
                KpmName = model.KpmName,
                IsActive = model.IsActive,
                KpmOf = model.KpmOf,
                KpmSubTypeId = model.KpmSubTypeId,
                OwnerOrganizationId = model.OwnerOrganizationId,
                KpmTypeId = model.KpmTypeId,
                ReturnPrimaryID = "",
                MsgType = "",
                MsgText = "",
                UserId = userId
            };
            _kpmService.KpmUpdate(ref input);
            if (input.MsgType == "ERROR")
            {
                var returndata = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = input.MsgType } }, IsError = true };
                return returndata;
            }
            var outputModel = new CommonResponseModel();
            return outputModel;
        }

        public CommonResponseModel DeleteKpm(int kpmId, int? userId = 0)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var _userId = user.UserId;
            if (userId > 0)
            {
                _userId = userId ?? 0;
            }
            var input = new KpmUpdateInputModel
            {
                ActionType = "DELETE",
                KpmId = kpmId,
                RequestingUserId = user.UserId,
                ReturnPrimaryID = "",
                MsgType = "",
                MsgText = "",
                UserId = _userId
            };
            _kpmService.KpmUpdate(ref input);

            if (input.MsgType == "ERROR")
            {
                var returndata = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = input.MsgType } }, IsError = true };
                return returndata;
            }
            var outputModel = new CommonResponseModel();
            return outputModel;
        }

        public CommonResponseModel GetKpmLookup(int typeId, int subtypeId, int sportsId, string lookupFor)
        {
            var lookupJson = "";
            _kpmService.KpmLookupJSON(typeId, subtypeId, sportsId, lookupJSON: ref lookupJson, lookupFor: lookupFor);
            var jsonObj = JsonConvert.DeserializeObject(lookupJson);
            var outputModel = new CommonResponseModel();
            outputModel.Data = jsonObj;
            return outputModel;

        }

        public CommonResponseModel GetKpm(KpmGetInputViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

            var userId = user.UserId;

            if (model.UserId.HasValue && model.UserId > 0)
            {
                userId = model.UserId ?? 0;
            }

            if (model.OwnerUserId <= 0)
                model.OwnerUserId = userId;

            var input = new KpmGetInputModel
            {

                RequestingUserId = user.UserId,
                KpmName = model.KpmName,
                SportsId = model.SportsId,
                OwnerOrganizationId = model.OwnerOrganizationId,
                OwnerUserId = model.OwnerUserId,
                PageNumber = model.PageNumber,
                PageSize = model.PageSize

            };
            var data = _kpmService.KpmGet(input);
            var returnmodel = new CommonResponseModel();
            returnmodel.Message = new List<KeyValue>() { new KeyValue { Key = "", Value = "Success" } };
            returnmodel.Data = data;
            return returnmodel;
        }

        public CommonResponseModel BiometricsKpmReportGet(int kpmId, int userId, int kpmYear, int kpmMonth)
        {
            string msgType = "";
            string msgText = "";
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            if (userId == 0)
                userId = user.UserId;
            var data = _kpmService.BiometricsKpmReportGet(kpmId, userId, kpmYear, kpmMonth, user.UserId, ref msgType, ref msgText);
            var returnmodel = new CommonResponseModel();
            returnmodel.Message = new List<KeyValue>() { new KeyValue { Key = "", Value = "Success" } };
            returnmodel.Data = data;
            return returnmodel;
        }

        public CommonResponseModel ActivityKpmReportGet(int kpmId, int userId, int kpmYear, int kpmMonth)
        {
            string msgType = "";
            string msgText = "";
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            if (userId == 0)
                userId = user.UserId;
            var data = _kpmService.ActivityKpmReportGet(kpmId, userId, kpmYear, kpmMonth, user.UserId, ref msgType, ref msgText);

            var returnmodel = new CommonResponseModel() { IsError = false };
            if (msgType == "OK")
            {
                returnmodel.Message = new List<KeyValue>() { new KeyValue { Key = "", Value = "Success" } };
                returnmodel.Data = data;
            }
            else
            {
                returnmodel.IsError = true;
                returnmodel.Message = new List<KeyValue>() { new KeyValue { Key = "", Value = msgText } };
            }
            return returnmodel;
        }

        public CommonResponseModel StatsKpmReportGet(int kpmId, int userId, int kpmYear, int kpmMonth)
        {
            string msgType = "";
            string msgText = "";
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

            if (userId == 0)
                userId = user.UserId;

            var sports = _kpmService.SportsTypeFromKpmGet(kpmId);

            var returnmodel = new CommonResponseModel() { IsError = false };

            if (sports == null)
            {
                returnmodel.IsError = true;
                returnmodel.Message = new List<KeyValue>() { new KeyValue { Key = "", Value = "An Internal error occured" } };

                return returnmodel;
            }

            StatsKpmReportModel data = new StatsKpmReportModel();

            switch (sports.sportsType)
            {
                case "baseball":
                    data = _kpmService.BaseballStatsKpmReportGet(kpmId, userId, kpmYear, kpmMonth, user.UserId, ref msgType, ref msgText);
                    break;
                case "soccer":
                    data = _kpmService.SoccerStatsKpmReportGet(kpmId, userId, kpmYear, kpmMonth, user.UserId, ref msgType, ref msgText);
                    break;
                default:
                    break;
            }

            if (msgType == "OK")
            {
                returnmodel.Message = new List<KeyValue>() { new KeyValue { Key = "", Value = "Success" } };
                returnmodel.Data = data;
            }
            else
            {
                returnmodel.IsError = true;
                returnmodel.Message = new List<KeyValue>() { new KeyValue { Key = "", Value = msgText } };
            }
            return returnmodel;
        }

        public CommonResponseModel GetOrgKpmDetail(int kpmId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

            var input = new OrgKpmGetInputModel
            {

                RequestingUserId = user.UserId,
                KpmId = kpmId
            };
            var data = _kpmService.KpmOrgGetDetail(input);
            var returnmodel = new CommonResponseModel();
            returnmodel.Message = new List<KeyValue>() { new KeyValue { Key = "", Value = "Success" } };
            returnmodel.Data = data;
            return returnmodel;
        }

        public CommonResponseModel GetOrgKpmList(KpmGetInputViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

            if (model.OwnerUserId <= 0)
                model.OwnerUserId = user.UserId;
            var input = new OrgKpmGetListInputModel
            {
                RequestingUserId = user.UserId,
                OrganizationId = model.OwnerOrganizationId,
                PageNumber = model.PageNumber,
                PageSize = model.PageSize
            };
            var data = _kpmService.KpmOrgGetList(input);
            var returnmodel = new CommonResponseModel();
            returnmodel.Message = new List<KeyValue>() { new KeyValue { Key = "", Value = "Success" } };
            returnmodel.Data = data;
            return returnmodel;
        }

        public CommonResponseModel SaveOrgKpm(KpmInputViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var input = new OrgKpmUpdateInputModel
            {
                ActionType = (model.KpmId == 0) ? "ADD" : "UPDATE",
                KpmId = model.KpmId,
                RequestingUserId = user.UserId,
                SportsId = model.SportsId,
                KpmName = model.KpmName,
                IsActive = model.IsActive,
                KpmOf = model.KpmOf,
                KpmSubTypeId = model.KpmSubTypeId,
                OwnerOrganizationId = model.OwnerOrganizationId,
                KpmTypeId = model.KpmTypeId,
                KpmInvitees = model.KpmInviteesXml,
                ReturnPrimaryID = "",
                MsgType = "",
                MsgText = ""
            };

            _kpmService.OrgKpmUpdate(ref input);

            if (input.MsgType == "ERROR")
            {
                var returndata = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = input.MsgType } }, IsError = true };
                return returndata;
            }
            var outputModel = new CommonResponseModel();
            return outputModel;

        }

        public CommonResponseModel GetAssignedOrgKpm(int orgId, int userId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

            var data = _kpmService.OrgAssignedKpmGet(orgId, user.UserId, userId);
            var returnmodel = new CommonResponseModel();
            returnmodel.Message = new List<KeyValue>() { new KeyValue { Key = "", Value = "Success" } };
            returnmodel.Data = data;
            return returnmodel;
        }

        public CommonResponseModel GetOrgKpmPlayerList(GetKpmPlayerParams model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

            var input = new OrgKpmGetPlayersInputModel
            {
                KpmId = model.KpmId,
                RequestingUserId = user.UserId,
                PageNumber = model.Page,
                PageSize = model.PageSize,
                ShowAll = model.ShowAll,
                RootURL = CommonHelper.GetApiRootUrl()

            };
            var data = _kpmService.KpmOrgGetPlayerList(input);
            var returnmodel = new CommonResponseModel();
            returnmodel.Message = new List<KeyValue>() { new KeyValue { Key = "", Value = "Success" } };
            returnmodel.Data = data;
            return returnmodel;
        }
    }
}