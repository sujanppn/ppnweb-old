using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Web.Configuration;
using Microsoft.AspNet.Identity;
using PPN.API.ViewModel;
using PPN.Entities.StoredProcedures.Models.User;
using PPN.Service.Organization;
using PPN.Service.User;

namespace PPN.API.ViewModelService
{
    public interface IProfileViewModelService
    {
        CommonResponseModel PlayerPublicProfile(PlayerProfileGetInputModel model);
        CommonResponseModel PlayerOrganizationsGet(int? userId = 0);
        CommonResponseModel UserProfileInactivate(int? userId = 0);
    }
    public class ProfileViewModelService : IProfileViewModelService
    {
        private readonly CustomUserManager _userManager;
        private readonly IOrgPlayerService _orgPlayerService;
        private readonly IOrganizationCoachService _organizationCoachService;
        private readonly IUserProfileService _userProfileService;
        private readonly IFamilyInfoService _familyInfoService;
        public ProfileViewModelService(IOrgPlayerService orgPlayerService, IOrganizationCoachService organizationCoachService, IUserProfileService userProfileService, IFamilyInfoService familyInfoService)
        {
            _orgPlayerService = orgPlayerService;
            _organizationCoachService = organizationCoachService;
            _userManager = Startup.UserManagerFactory();
            _userProfileService = userProfileService;
            _familyInfoService = familyInfoService;
        }

        public CommonResponseModel PlayerPublicProfile(PlayerProfileGetInputModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var userId = user.UserId;
            if (model.UserId.HasValue && model.UserId > 0)
            {
                userId = model.UserId ?? 0;
            }

            var inputmodel = new PlayerPublicProfileGetInputModel();
            inputmodel.OrganizationId = model.OrgId;
            inputmodel.UserId = model.UserId ?? user.UserId;
            inputmodel.SportsId = model.SportsId;
            inputmodel.RequestingUserId = user.UserId;
            inputmodel.RootUrl = WebConfigurationManager.AppSettings["ApiURL"];
            var data = _userProfileService.GetPlayerPublicProfile(inputmodel);

            data.Guardian = _familyInfoService.Query(x => x.UserId == userId && x.UseAsGuardian == true && x.DeletedDate == null)
                    .Select(x => new GuardianModel()
                    {
                        GuardianEmail = x.Email,
                        GuardianName = x.FirstName + " " + x.LastName,
                        GuardianId = x.FamilyInfoId,
                        ReceiveNotification = x.ReceiveNotification,
                        UserId = x.UserId,
                        Relation = x.Relation.RelationShip
                    }).ToList();

            var inputmodel2 = new UserUnavailableInputGetModel
            {
                SportsId = model.SportsId,
                OrganizationId = model.OrgId,
                RequestingUserId = user.UserId,
                UserId = model.UserId ?? user.UserId,
                TimeZoneIdentifier = model.UserTimezone
            };
            data.UserUnavailable = _userProfileService.UserUnavailableGet(inputmodel2);
            var returnModel = new CommonResponseModel
            {
                Data = data,
                Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } }
            };
            return returnModel;

        }

        public CommonResponseModel PlayerOrganizationsGet(int? userId = 0)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var _userId = user.UserId;
            if (userId > 0)
            {
                _userId = userId ?? 0;
            }
            var data = _orgPlayerService.PlayerOrganizationsGet(_userId, user.UserId, WebConfigurationManager.AppSettings["ApiURL"]);
            var returnModel = new CommonResponseModel
            {
                Data = data,
                Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } }
            };
            return returnModel;

        }

        public CommonResponseModel UserProfileInactivate(int? userId = 0)
        {
            var msgType = "";
            var msgText = "";
            var returnModel = new CommonResponseModel();
            try
            {
                var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
                var _userId = user.UserId;
                if (userId > 0)
                {
                    _userId = userId ?? 0;
                }
                _userProfileService.UserProfileInactivate(_userId, user.UserId, ref msgType, ref msgText);
                if (msgType != "OK")
                {
                    returnModel.IsError = true;
                    returnModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = msgText } };
                }
            }
            catch (Exception ex)
            {
                returnModel.IsError = true;
                returnModel.Message = new List<KeyValue> { new KeyValue { Key = "Exception", Value = ex.InnerException.Message.ToString() } };
            }

            return returnModel;
        }

    }
}