using System;
using System.Collections.Generic;
using System.Threading;
using System.Web.Configuration;
using Microsoft.AspNet.Identity;
using PPN.API.ViewModel;
using PPN.Entities.StoredProcedures.Models.Org;
using PPN.Service.Organization;
using PPN.API.Helper;
using PPN.Service.User;
using System.Linq;
using System.Threading.Tasks;

namespace PPN.API.ViewModelService
{
    public interface IOrgPlayerViewModelService
    {
        CommonResponseModel Get(OrgPlayerInputViewModel input);

        CommonResponseModel GetNotes(int playerId);

        CommonResponseModel GetNotesByGuId(Guid? guid, int? orgId = 0);

        CommonResponseModel UpdateNote(OrgPlayerNoteInputViewModel model);
        CommonResponseModel DeleteNote(int noteId);
        CommonResponseModel CopyPlayersToSeason(OrgPlayerToSeasonViewModel input);
        CommonResponseModel RemovePlayersFromSeason(OrgPlayerToSeasonViewModel input);

        CommonResponseModel CopyPlayersToOrganization(OrgPlayerToChildOrgViewModel input);
        CommonResponseModel OrgPlayerStatusUpdate(OrgPlayerStatusUpdateViewModel input);

        CommonResponseModel SeasonPlayerRemove(int seasonId, int playerId);
        CommonResponseModel OrgPlayerNotesUpdate(int playerId, string notes);

        CommonResponseModel GetContractStatusWiseOrgPlayerCount(int orgId);

        CommonResponseModel PlayerInsertByCoach(InsertPlayerByCoachViewModel model);
        CommonResponseModel PlayerDetailsofTryout(Int64 eventMetaId, int userId);
        CommonResponseModel OrgPlayerUpdate(int orgId, int userId);
        OrgPlayerInvitedModel GetOrgPlayerByInviteId(string inviteGuid);
        CommonResponseModel OrgPlayerRankUpdate(OrgPlayerRankInputViewModel model);

        CommonResponseModel PlayerToSeasonTeam(string teamcode, int userId);

        Task<CommonResponseModel> OrgPlayerBulkInsert(OrgPlayerBulkInsertViewModel model);

        CommonResponseModel UnverifiedPlayerListGet(int orgId);

        CommonResponseModel UnverifiedPlayerDelete(int unverifiedPlayerId);

        CommonResponseModel OrgPlayerUpdateUnverifiedPlayer(string userName, int userId);

    }
    public class OrgPlayerViewModelService : IOrgPlayerViewModelService
    {
        private readonly CustomUserManager _userManager;
        private readonly IOrgPlayerService _orgPlayerService;
        private readonly IOrganizationCoachService _organizationCoachService;
        private readonly IUserInfoService _userInfoService;
        private readonly IOrgBioSettingsService _orgBioSettingsService;

        public OrgPlayerViewModelService(IOrgPlayerService orgPlayerService, IOrgBioSettingsService orgBioSettingsService, IOrganizationCoachService organizationCoachService, IUserInfoService userInfoService)
        {
            _orgPlayerService = orgPlayerService;
            _userInfoService = userInfoService;
            _organizationCoachService = organizationCoachService;
            _orgBioSettingsService = orgBioSettingsService;
            _userManager = Startup.UserManagerFactory();
        }

        public CommonResponseModel Get(OrgPlayerInputViewModel input)
        {
            string msgType = string.Empty, msgText = string.Empty;
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var model = new OrgPlayerInputModel();
            model.OrgId = Convert.ToInt32(input.OrgId);
            model.PageNumber = input.PageNumber;
            model.PageSize = input.PageSize;
            if (input.PlayerId != null && input.PlayerId > 0)
                model.PlayerId = Convert.ToInt32(input.PlayerId);
            if (input.GetPlayersFromSeasonId != null && input.GetPlayersFromSeasonId > 0)
                model.GetPlayersFromSeasonId = Convert.ToInt32(input.GetPlayersFromSeasonId);
            model.PlayerName = input.PlayerName;
            model.RequestingUserId = user.UserId;
            model.RootURL = WebConfigurationManager.AppSettings["ApiURL"];
            model.Field = input.Field;
            model.Dir = input.Dir;
            model.NonSeasonPlayerOnly = input.NonSeasonPlayerOnly;
            model.IsOrgMemberOnly = input.IsOrgMemberOnly;
            model.UserStatuses = input.UserStatuses;
            var data = _orgPlayerService.GetOrgPlayer(model);
            var returnmodel = new CommonResponseModel
            {
                Data = data,
                Message = new List<KeyValue> { new KeyValue { Key = "", Value = msgText } }
            };
            return returnmodel;
        }

        public CommonResponseModel GetNotes(int playerId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

            var inputmodel = new OrgPlayerNoteGetInputModel { PlayerId = playerId, ShowAll = 1, RequestingUserId = user.UserId };
            var data = _orgPlayerService.GetOrgPlayerNote(inputmodel);
            var returnmodel = new CommonResponseModel { Data = data };
            return returnmodel;
        }

        public CommonResponseModel GetNotesByGuId(Guid? guid, int? orgId = 0)
        {
            // var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var returnmodel = new CommonResponseModel();
            try
            {
                var user = _userInfoService.Query(x => x.UserCode == guid).Select().FirstOrDefault();
                var inputmodel = new OrgPlayerNoteGetInputModel { PlayerId = 0, ShowAll = 1, RequestingUserId = user.UserId, UserId = user.UserId, OrganizationId = orgId };
                var data = _orgPlayerService.GetOrgPlayerNote(inputmodel);
                returnmodel.Data = data;
                return returnmodel;
            }
            catch (Exception ex)
            {
                returnmodel.IsError = true;
                returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = ex.Message.ToString() } };
                return returnmodel;
            }

        }

        public CommonResponseModel UpdateNote(OrgPlayerNoteInputViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var inputmodel = new OrgPlayerNoteUpdateModel();
            inputmodel.PlayerId = model.PlayerId;
            inputmodel.Note = model.Note;
            inputmodel.RequestingUserId = user.UserId;
            inputmodel.MsgText = string.Empty;
            inputmodel.MsgType = string.Empty;
            inputmodel.ActionType = "ADD";
            _orgPlayerService.OrgPlayerNotesUpdate(ref inputmodel);
            var returnmodel = new CommonResponseModel();
            if (inputmodel.MsgType != "OK")
            {
                returnmodel.IsError = true;
                returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = inputmodel.MsgText } };
            }
            return returnmodel;
        }

        public CommonResponseModel DeleteNote(int noteId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var inputmodel = new OrgPlayerNoteUpdateModel();
            inputmodel.OrgPlayerNoteId = noteId;
            inputmodel.RequestingUserId = user.UserId;
            inputmodel.MsgText = string.Empty;
            inputmodel.MsgType = string.Empty;
            inputmodel.ActionType = "DELETE";
            _orgPlayerService.OrgPlayerNotesUpdate(ref inputmodel);
            var returnmodel = new CommonResponseModel();
            if (inputmodel.MsgType != "OK")
            {
                returnmodel.IsError = true;
                returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = inputmodel.MsgText } };
            }
            return returnmodel;

        }

        public CommonResponseModel CopyPlayersToSeason(OrgPlayerToSeasonViewModel input)
        {
            string msgType = string.Empty, msgText = string.Empty;

            int? userId = null;

            try
            {
                var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
                userId = user.UserId;
            }
            catch (Exception ex)
            {

            }

            var seasonId = Convert.ToInt32(input.SeasonId);
            var sb = "<Players>";
            foreach (var item in input.PlayerIds)
            {
                sb += "<Player> <PlayerId>" + item + "</PlayerId> </Player>";
            }
            sb += "</Players>";
            //var playerXml = (new XElement("Players", input.PlayerId.Select(x => new XElement("Player", x)))).ToString();
            _orgPlayerService.CopyPlayersToSeason(seasonId, sb, userId, ref msgType, ref msgText);
            var returnmodel = new CommonResponseModel();
            if (msgType != "OK")
                returnmodel.IsError = true;
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = msgText } };
            return returnmodel;

        }

        public CommonResponseModel RemovePlayersFromSeason(OrgPlayerToSeasonViewModel input)
        {
            string msgType = string.Empty, msgText = string.Empty;

            int? userId = null;

            try
            {
                var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
                userId = user.UserId;
            }
            catch (Exception ex)
            {

            }

            var seasonId = Convert.ToInt32(input.SeasonId);
            var sb = "<Players>";
            foreach (var item in input.PlayerIds)
            {
                sb += "<Player> <PlayerId>" + item + "</PlayerId> </Player>";
            }
            sb += "</Players>";
            //var playerXml = (new XElement("Players", input.PlayerId.Select(x => new XElement("Player", x)))).ToString();
            _orgPlayerService.RemovePlayersFromSeason(seasonId, sb, userId, ref msgType, ref msgText);
            var returnmodel = new CommonResponseModel();
            if (msgType != "OK")
                returnmodel.IsError = true;
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = msgText } };
            return returnmodel;

        }

        public CommonResponseModel CopyPlayersToOrganization(OrgPlayerToChildOrgViewModel input)
        {
            string msgType = string.Empty, msgText = string.Empty;
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

            var userIdString = "";
            if (input.UserIds.Length > 0)
            {
                userIdString = string.Join(",", input.UserIds);
            }
            _orgPlayerService.CopyPlayersToOrganization(input.FromOrgId, input.ToOrgId, userIdString, user.UserId, ref msgType, ref msgText);
            var returnmodel = new CommonResponseModel();
            if (msgType != "OK")
                returnmodel.IsError = true;
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = msgText } };
            return returnmodel;
        }

        public CommonResponseModel OrgPlayerStatusUpdate(OrgPlayerStatusUpdateViewModel input)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var inputmodel = new OrgPlayerStatusUpdateModel();
            inputmodel.PlayerId = input.PlayerId;
            inputmodel.UserStatusId = input.UserStatusId;
            inputmodel.RequestingUserId = user.UserId;
            inputmodel.MsgText = string.Empty;
            inputmodel.MsgType = string.Empty;
            _orgPlayerService.UpdateUserStatus(ref inputmodel);
            var returnmodel = new CommonResponseModel();
            if (inputmodel.MsgType != "OK")
            {
                returnmodel.IsError = true;
                returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = inputmodel.MsgText } };
            }
            return returnmodel;
        }

        public CommonResponseModel SeasonPlayerRemove(int seasonId, int playerId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var inputmodel = new SeasonPlayerRemoveModel();
            inputmodel.PlayerId = playerId;
            inputmodel.SeasonId = seasonId;
            inputmodel.RequestingUserId = user.UserId;
            inputmodel.MsgText = string.Empty;
            inputmodel.MsgType = string.Empty;
            _orgPlayerService.SeasonPlayerRemove(ref inputmodel);
            var returnmodel = new CommonResponseModel();
            if (inputmodel.MsgType != "OK")
            {
                returnmodel.IsError = true;
                returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = inputmodel.MsgText } };
            }
            return returnmodel;
        }

        public CommonResponseModel OrgPlayerNotesUpdate(int playerId, string notes)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var msgText = string.Empty;
            var msgType = string.Empty;
            _orgPlayerService.OrgPlayerNotesUpdate(playerId, notes, user.UserId, ref msgType, ref msgText);
            var returnmodel = new CommonResponseModel();
            if (msgType != "OK")
            {
                returnmodel.IsError = true;
                returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = msgText } };
            }
            return returnmodel;
        }

        public CommonResponseModel GetContractStatusWiseOrgPlayerCount(int orgId)
        {
            var result = new CommonResponseModel();
            try
            {
                var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
                var hasPermission = true; //_organizationCoachService.IfUserIsAdmin(orgId, user.UserId);

                if (hasPermission)
                {
                    result.Data = _orgPlayerService.GetContractStatusWiseOrgPlayerCount(orgId, user.UserId);
                }
                else
                {
                    result.IsError = true;
                    result.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "You don't have sufficient permission to do this action." } };
                }

            }
            catch (Exception ex)
            {
                result.IsError = true;
                result.Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() } };
            }
            return result;
        }

        #region Playerinsertbycoach
        public CommonResponseModel PlayerInsertByCoach(InsertPlayerByCoachViewModel model)
        {
            var returnmodel = new CommonResponseModel();
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            model.HeightInch = model.HeightInch ?? 0;
            var input = new InsertPlayerByCoachModel
            {
                RequestingUserId = user.UserId,
                OrganizationId = model.OrganizationId,
                SeasonId = model.SeasonId,
                FirstName = model.FirstName,
                LastName = model.LastName,
                UserName = model.UserName,
                PlayerEmail = model.PlayerEmail,
                Gender = model.Gender,
                Height = model.HeightFeet * 12 + model.HeightInch,
                Weight = model.Weight,
                WeightUnitId = model.WeightUnitId,
                PhoneNumber = model.PhoneNumber,
                ParentEmail1 = model.ParentEmail1,
                ParentEmail2 = model.ParentEmail2,
                DateofBirth = model.DateofBirth,
                UserStatusId = model.UserStatusId,
                OrgGroupId = model.OrgGroupId,
                JoinDate = DateTime.UtcNow,
                HighSchoolGraduation = model.Graduation,
                DontSendEmail = model.DontSendEmail ?? false

            };
            _orgPlayerService.PlayerInsertByCoach(ref input);
            if (input.MsgType == "OK")
            {
                returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } };
                returnmodel.Data = null;
                returnmodel.IsError = false;
            }
            else
            {
                returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = input.MsgText } };
                returnmodel.Data = null;
                returnmodel.IsError = true;
            }
            return returnmodel;
        }
        #endregion

        #region PlayerDetailsofTryout
        public CommonResponseModel PlayerDetailsofTryout(Int64 eventMetaId, int userId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            int requestingUserid = user.UserId;
            if (userId <= 0)
                userId = user.UserId;
            var data = _orgPlayerService.PlayerDetailsofTryout(eventMetaId, userId, requestingUserid);
            if (data != null)
            {
                data.ProfileImage = !string.IsNullOrEmpty(data.ProfileImage) ? WebConfigurationManager.AppSettings["ApiURL"] + data.ProfileImage : WebConfigurationManager.AppSettings["ApiURL"] + "/UserProfile/defaultuser.jpg";
            }

            var orgId = data.OrganizationId;


            var getOrgColorSettings = _orgBioSettingsService.OrgEvaluationScoreSettingOnlyColorsGet(orgId, user.UserId);

            if (data.AverageScore !=null && data.AverageScore > 0)
            {
                var roundedscore = Math.Round(Convert.ToDecimal(data.AverageScore));
                foreach(var item in getOrgColorSettings)
                {
                    if (item.EvaluationPoint == roundedscore)
                        data.AverageScoreColorCode = item.EvaluationColor;
                }
            }

            var returnmodel = new CommonResponseModel();
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } };
            returnmodel.Data = data;
            return returnmodel;
        }

        public CommonResponseModel OrgPlayerUpdate(int orgId, int userId)
        {
            var data = new OrgPlayerUpdateInputModel();
            data.OrganizationId = orgId;
            data.UserId = userId;
            data.ActionType = "ADD";
            data.JoinDate = DateTime.UtcNow;
            data.IsActive = true;
            data.MsgText = string.Empty;
            data.MsgType = string.Empty;

            _orgPlayerService.OrgPlayerUpdate(ref data);
            var returnmodel = new CommonResponseModel();
            if (data.MsgType != "OK")
            {
                returnmodel.IsError = true;
                returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = data.MsgText } };
            }
            returnmodel.Data = data;
            return returnmodel;
        }


        public CommonResponseModel OrgPlayerUpdateUnverifiedPlayer(string userName,int userId)
        {
            var data = new OrgPlayerUpdateUnverifiedPlayuerInputModel();
            data.UserName = userName;
            data.RequestingUserId = userId;
            data.MsgText = string.Empty;
            data.MsgType = string.Empty;
            _orgPlayerService.OrgPlayerUpdateUnverifiedPlayer(ref data);
            var returnmodel = new CommonResponseModel();
            if (data.MsgType != "OK")
            {
                returnmodel.IsError = true;
                returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = data.MsgText } };
            }
            returnmodel.Data = data;
            return returnmodel;
        }

        #endregion


        #region getPlayerByInvitationId
        public OrgPlayerInvitedModel GetOrgPlayerByInviteId(string inviteGuid)
        {
            return _orgPlayerService.GetOrgPlayerByInviteId(inviteGuid);
        }

        public CommonResponseModel OrgPlayerRankUpdate(OrgPlayerRankInputViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var inputmodel = new OrgPlayerRankUpdateModel();
            inputmodel.PlayerId = model.PlayerId;
            inputmodel.PlayerRank = model.PlayerRank;
            inputmodel.RequestingUserId = user.UserId;
            inputmodel.MsgText = string.Empty;
            inputmodel.MsgType = string.Empty;
            _orgPlayerService.OrgPlayerRankUpdate(ref inputmodel);
            var returnmodel = new CommonResponseModel();
            if (inputmodel.MsgType != "OK")
            {
                returnmodel.IsError = true;
                returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = inputmodel.MsgText } };
            }
            return returnmodel;
        }

        public CommonResponseModel PlayerToSeasonTeam(string teamcode, int userId)
        {
            var inputmodel = new PlayerToSeasonteamUpdateModel();
            inputmodel.RequestingUserId = userId;
            inputmodel.TeamCode = teamcode;
            inputmodel.MsgText = string.Empty;
            inputmodel.MsgType = string.Empty;
            _orgPlayerService.PlayerToSeasonTeam(ref inputmodel);
            var returnmodel = new CommonResponseModel();
            if (inputmodel.MsgType != "OK")
            {
                returnmodel.IsError = true;
                returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = inputmodel.MsgText } };
            }
            return returnmodel;
        }

        #endregion

        #region InsertBulkPlayer


        public async Task<CommonResponseModel> OrgPlayerBulkInsert(OrgPlayerBulkInsertViewModel model)
        {
            var reqUserId = CommonHelper.ReqUserId();

            var list = new List<UnverifiedPlayerTTModel>();
            foreach (var item in model.OrgPlayerInfoModelList)
            {
                if (String.IsNullOrEmpty(item.FirstName) || String.IsNullOrEmpty(item.UserName))
                {
                    return new CommonResponseModel { Message = new List<KeyValue>() { new KeyValue() { Key = "PlayerInfo", Value = "UserName and FirstName can not be emplty." } }, IsError = true };
                }
                list.Add(new UnverifiedPlayerTTModel()
                {
                    FirstName = item.FirstName,
                    UserName = item.UserName,
                });
            }

            var input = new OrgPlayerBulkInserModel
            {
                OrganizationId = model.OrganizationId,
                RequestingUserId = reqUserId,
                UnverifiedPlayer = list,
                SeasonId = model.SeasonId,
                OrgGroupId = model.OrgGroupId
            };
            var msgText = "";
            var msgType = "";

            var outputModel = new CommonResponseModel();

            try
            {
                var data = _orgPlayerService.OrgPlayerBulkInsert(input, ref msgType, ref msgText);
                if (msgType == "ERROR")
                {
                    outputModel.IsError = true;
                    outputModel.Message = new List<KeyValue>() { new KeyValue() { Key = msgType, Value = msgText } };
                }
                else
                {
                    outputModel.IsError = false;
                    outputModel.Message = new List<KeyValue>() { new KeyValue() { Key = msgType, Value = msgText } };
                }
                outputModel.Data = data;
            }
            catch (Exception ex)
            {
                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue>() { new KeyValue() { Key = "Exception", Value = ex.Message } };
            }

            return outputModel;
        }



        public CommonResponseModel UnverifiedPlayerListGet(int orgId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = _orgPlayerService.GetUnverifiedPlayerList(orgId);
            var returnmodel = new CommonResponseModel();
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } };
            returnmodel.Data = data;
            return returnmodel;
        }

        public CommonResponseModel UnverifiedPlayerDelete(int unverifiedPlayerId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = _orgPlayerService.GetUnverifiedPlayerDelete(unverifiedPlayerId);
            var returnmodel = new CommonResponseModel();
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } };
            returnmodel.Data = data;
            return returnmodel;
        }


        #endregion



    }
}