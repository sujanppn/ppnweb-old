using PPN.API.Helper;
using PPN.API.ViewModel;
using PPN.API.ViewModel.Organization;
using PPN.Entities.StoredProcedures.Models.OrgLeaderBoard;
using PPN.Service.Organization;
using System.Collections.Generic;
using System.Threading;

namespace PPN.API.ViewModelService
{
    public interface IOrgLeaderBoardViewModelService
    {
        CommonResponseModel GameStatLookupGet(int organizationId = 0, int sportsId = 0);
        CommonResponseModel OrgLeaderBoardSettingUpdate(OrgLeaderBoardSettingInputViewModel model, bool Delete = false);
        CommonResponseModel OrgLeaderBoardSettingGet(int organizationId = 0, int seasonTeamId = 0);
        CommonResponseModel OrgLeaderBoardGet(OrgLeaderBoardGetInputModel model, string rootUrl);
        CommonResponseModel OrgLeaderBoardGetByType(OrgLeaderBoardGetByTypeInputModel model);

    }
    public class OrgLeaderBoardViewModelService : IOrgLeaderBoardViewModelService
    {
        private readonly CustomUserManager _userManager;
        private readonly IOrgLeaderBoardService _orgLeaderBoardService;
        public OrgLeaderBoardViewModelService(IOrgLeaderBoardService orgLeaderBoardService)
        {
            _orgLeaderBoardService = orgLeaderBoardService;
             _userManager = Startup.UserManagerFactory();
        }
        public CommonResponseModel GameStatLookupGet(int organizationId = 0, int sportsId = 0)
        {
            var data = _orgLeaderBoardService.GameStatLookupGet(organizationId,sportsId);
            var returnModel = new CommonResponseModel
            {
                Data = data,
                Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } }
            };
            return returnModel;
        }
        public CommonResponseModel OrgLeaderBoardGet(OrgLeaderBoardGetInputModel model, string rootUrl="")
        {
            var input = new OrgLeaderBoardGetModel();
            input.ShowAll = model.ShowAll;
            input.OrganizationId = model.OrganizationId;
            input.SeasonId = model.SeasonId;
            input.SeasonTeamId = model.SeasonTeamId;
            input.PageNumber = model.PageNumber??1;
            input.PageSize = model.PageSize ?? 10;
            input.ItemId = model.ItemId;
            input.IsActivityOrStat = model.IsActivityOrStat;
            input.RequestingUserId = CommonHelper.ReqUserId();
            input.RootURL = rootUrl;
            //input.OrgLeaderBoardSettingId = model.OrgLeaderBoardSettingId;
            var data = _orgLeaderBoardService.OrgLeaderBoardGet(input);
            var returnModel = new CommonResponseModel
            {
                Data = data,
                Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } }
            };
            return returnModel;
          
        }

        public CommonResponseModel OrgLeaderBoardGetByType(OrgLeaderBoardGetByTypeInputModel model)
        {
            var input = new OrgLeaderBoardGetByTypeModel();
            input.ShowAll = model.ShowAll;
            input.OrganizationId = model.OrganizationId;
            input.SeasonId = model.SeasonId;
            input.SeasonTeamId = model.SeasonTeamId;
            input.PageSize = model.PageSize ?? 10;
            input.IsActivityOrStat = model.IsActivityOrStat;
            input.RequestingUserId = CommonHelper.ReqUserId();
            input.RootURL = CommonHelper.GetApiRootUrl();
            var data = _orgLeaderBoardService.OrgLeaderBoardGetByType(input);
            var returnModel = new CommonResponseModel
            {
                Data = data,
                Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } }
            };
            return returnModel;
        }

        public CommonResponseModel OrgLeaderBoardSettingGet(int organizationId = 0, int seasonTeamId = 0)
        {
            var userId = CommonHelper.ReqUserId();  //_userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var data = _orgLeaderBoardService.OrgLeaderBoardSettingGet(organizationId, userId, seasonTeamId);
            var returnModel = new CommonResponseModel
            {
                Data = data,
                Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } }
            };
            return returnModel;
        }
        public CommonResponseModel OrgLeaderBoardSettingUpdate(OrgLeaderBoardSettingInputViewModel model,bool Delete=false)
        {
            var userId = CommonHelper.ReqUserId();
            var actionType = "ADD";
            if(model.OrgLeaderBoardSettingId.HasValue && model.OrgLeaderBoardSettingId > 0)
            {
                if(Delete)
                    actionType = "DELETE";
                else
                actionType = "UPDATE";
            }

            var input = new OrgLeaderBoardSettingUpdateModel
            {
                ActionType= actionType,
                IsActivityOrStat = model.IsActivityOrStat,
                OrganizationId = model.OrganizationId ?? 0,
                PBActivityId = model.PBActivityId,
                OrgLeaderBoardSettingId = model.OrgLeaderBoardSettingId,
                GameStatisticsId = model.GameStatisticsId,
                IsActive = true,
                RequestingUserId=userId
            };
           
            _orgLeaderBoardService.OrgLeaderBoardSettingUpdate(ref input);
            var returnModel = new CommonResponseModel
            {
                IsError=false,
                Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } }
            };
            if (input.MsgType!="OK")
            {
                returnModel.IsError = true;
                returnModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = input.MsgText } };
            }
            else
            {
                returnModel.Data = input.ReturnPrimaryID;
            }
            return returnModel;
        }
    }
}