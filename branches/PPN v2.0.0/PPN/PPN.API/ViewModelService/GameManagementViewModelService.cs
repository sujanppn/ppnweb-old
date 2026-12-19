using System;
using System.Threading;
using System.Web.Configuration;
using Microsoft.AspNet.Identity;
using PPN.API.ViewModel;
using PPN.Entities.StoredProcedures.Models.GameManagement;
using PPN.Service.GameManagement;
using System.Collections.Generic;
using Newtonsoft.Json;
using PPN.API.Helper;

namespace PPN.API.ViewModelService
{

    public interface IGameManagementViewModelService
    {

        CommonResponseModel GetGameRosterAssignedCoachesList(int eventMetaId);
        GameRosterScoreAndUmpireInfoModel GetGameRosterTeamScore(int id);

        CommonResponseModel GameRosterTeamScoreUpdate(GameRosterTeamScoreViewModel model);

        CommonResponseModel GetGameStatFields(int gameRosterId);

        CommonResponseModel GetGameStatFieldsPc(int organizationId, string gameStatFor);

        CommonResponseModel UpdatePlayerGameStat(GameManagementPlayerGameStatViewModel model);

        CommonResponseModel GetPlayerGameStat(Int64 gameRosterId, int playerId, bool isBaseball, bool isSoftball);

        CommonResponseModel GetGamePlayersStat(Int64 gameRosterId);

        CommonResponseModel PlayerBaseballStatReport(int userId, int year = 0);
        CommonResponseModel PlayerBaseballStatReportPublicProfile(int userId, int year = 0);
        CommonResponseModel PlayerProfileBaseballStatByTeam(int seasonTeamId, int userId);
      
        CommonResponseModel OrganizationBaseballTeamStat(int seasonId);

        CommonResponseModel OrganizationBaseballStatGameWise(int seasonTeamId);

        CommonResponseModel GamePlayerBaseballStatGet(int gameRosterId);

        CommonResponseModel GetPlayerGameStatForSoccer(long gameRosterId, int playerId);

        CommonResponseModel UpdatePlayerSoccerStats(SoccerPlayerGameStatViewModel model);

        CommonResponseModel GetPlayerGameStatForSoccer(long gameRosterId);

        CommonResponseModel OrganizationSoccerTeamStat(int seasonId);

        CommonResponseModel PlayerSoccerStatReport(int userId, int seasonId = 0);

        CommonResponseModel PlayerSoccerStatReportForOuterPublicProfile(int userId, int seasonId = 0);

        CommonResponseModel OrganizationSoccerStatGameWise(int seasonTeamId);

        CommonResponseModel PlayerProfileSoccerStatByTeam(int seasonTeamId, int userId);

        /*
        CommonResponseModel PlayerSeasonTeamStatSummeryBaseballGet(int seasonTeamId, int userId);
        CommonResponseModel PlayerSeasonTeamStatSummerySoccerGet(int seasonTeamId, int userId);
        CommonResponseModel PlayerSeasonTeamStatSoccerGet(int seasonTeamId, int userId);
        CommonResponseModel PlayerSeasonTeamStatBaseballGet(int seasonTeamId, int userId);*/

        CommonResponseModel PerformanceCenterStatSummaryGet(string seasonTeamIds, int userId);
    }

    public class GameManagementViewModelService : IGameManagementViewModelService
    {
        private readonly CustomUserManager _userManager;
        private readonly IGameManagementService _gameManagementService;
        public GameManagementViewModelService(IGameManagementService gameManagementService)
        {
            _userManager = Startup.UserManagerFactory();
            _gameManagementService = gameManagementService;

        }

        public GameRosterScoreAndUmpireInfoModel GetGameRosterTeamScore(int id)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            return _gameManagementService.GetGameRosterTeamScore(eventMetaId: id, userId: user.UserId, orderList: "ALL", rootUrl: WebConfigurationManager.AppSettings["ApiURL"]);

        }


        public CommonResponseModel GetGameRosterAssignedCoachesList(int eventMetaId)
        {
            //if (data.MsgType != "OK")
            //    returnmodel.IsError = true;
            //returnmodel.Message = new List<KeyValue>() { new KeyValue { Key = "", Value = data.MsgText } };
            //returnmodel.Data = data.ReturnPrimaryID;
            //return returnmodel;
            var returnmodel = new CommonResponseModel();
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var rootUrl = "";
            rootUrl = WebConfigurationManager.AppSettings["ApiURL"];
            try
            {
                var data = _gameManagementService.GameRosterCoachAssigned(eventMetaId, user.UserId, rootUrl);
                returnmodel.Data = data;
                returnmodel.MsgCode = "OK";
            }
            catch (Exception ex)
            {
                returnmodel.MsgCode = "";
                returnmodel.IsError = true;
                returnmodel.Message = new List<KeyValue>() { new KeyValue { Key = "", Value = ex.Message } };
            }
            return returnmodel;
        }


        public CommonResponseModel GameRosterTeamScoreUpdate(GameRosterTeamScoreViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = new GameRosterTeamScoreInputModel
            {
                ActionType = "UPDATE",
                RequestingUserId = user.UserId,
                ArrivalTime = model.ArrivalTime,
                GameRosterId = model.GameRosterId,
                IsHomeGame = model.IsHomeGame,
                GameTypeId = model.GameTypeId,
                SeasonTeamId = model.SeasonTeamId,
                Notes = model.Notes,
                ShortNotes = model.ShortNotes,
                AssignedEventUmpires = string.Join(",", model.AssignedEventUmpires),
                //  OrganizationId = model.OrganizationId,
                TeamScore = model.TeamScore,
                OpponentTeamId=model.OpponentTeamId,
                OpponentScore = model.OpponentScore,
                OpponentTeamName = model.OpponentTeamName,
                MsgText = "",
                MsgType = "",
                ReturnPrimaryID = ""
            };
            _gameManagementService.GameRosterTeamScoreUpdate(ref data);
            var returnmodel = new CommonResponseModel();
            if (data.MsgType != "OK")
                returnmodel.IsError = true;
            returnmodel.Message = new List<KeyValue>() { new KeyValue { Key = "", Value = data.MsgText } };
            returnmodel.Data = data.ReturnPrimaryID;
            return returnmodel;
        }

        public CommonResponseModel GetGameStatFields(int gameRosterId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var lookupJson = "";
            _gameManagementService.GetGameStatFields(gameRosterId, user.UserId, ref lookupJson);
            var returnmodel = new CommonResponseModel();
            var jsonObj = JsonConvert.DeserializeObject(lookupJson);
            returnmodel.Message = new List<KeyValue>() { new KeyValue { Key = "", Value = "Success" } };
            returnmodel.Data = jsonObj;
            return returnmodel;
        }

        public CommonResponseModel GetGameStatFieldsPc(int organizationId, string gameStatFor)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var lookupJson = "";
            _gameManagementService.GetGameStatFieldsPc(organizationId, user.UserId, gameStatFor, ref lookupJson);
            var returnmodel = new CommonResponseModel();
            var jsonObj = JsonConvert.DeserializeObject(lookupJson);
            returnmodel.Message = new List<KeyValue>() { new KeyValue { Key = "", Value = "Success" } };
            returnmodel.Data = jsonObj;
            return returnmodel;
        }

        public CommonResponseModel UpdatePlayerGameStat(GameManagementPlayerGameStatViewModel model)
        {
            var actiontype = "UPDATE";
            if (model.BaseballPlayerStatId == 0 && model.SoftballPlayerStatId == 0)
                actiontype = "ADD";

            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var returnmodel = new CommonResponseModel();

            if (model.IsBaseball == true && model.IsSoftball == false)
            {
                var data = new GameRosterPlayerStatInputModel
                {
                    ActionType = actiontype,
                    RequestingUserId = user.UserId,
                    GameRosterId = model.GameRosterId,
                    PlayerId = model.PlayerId,
                    Assists = model.Assists,
                    AtBat = model.AtBat,
                    // Average = model.Average,
                    BB = model.BB,
                    BaseballPlayerStatId = model.BaseballPlayerStatId,
                    BatHits = model.BatHits,
                    Comments = model.Comments,
                    Errors = model.Errors,
                    Innings = model.Innings,
                    K = model.K,
                    PitchCount = model.PitchCount,
                    PitchHits = model.PitchHits,
                    Runs = model.Runs,
                    QABs = model.QABs,
                    TotalChances = model.TotalChances,
                    MsgText = "",
                    MsgType = "",
                    ReturnPrimaryId = ""
                };
                _gameManagementService.GameRosterPlayerStatUpdate(ref data);

                
                if (data.MsgType != "OK")
                    returnmodel.IsError = true;
                returnmodel.Message = new List<KeyValue>() { new KeyValue { Key = "", Value = data.MsgText } };
                return returnmodel;

            }
            else if (model.IsSoftball == true && model.IsBaseball == false)
            {
                var data = new SoftballGameRosterPlayerStatInputModel
                {
                    ActionType = actiontype,
                    RequestingUserId = user.UserId,
                    GameRosterId = model.GameRosterId,
                    PlayerId = model.PlayerId,
                    Assists = model.Assists,
                    AtBat = model.AtBat,
                    // Average = model.Average,
                    BB = model.BB,
                    SoftballPlayerStatId = model.SoftballPlayerStatId,
                    BatHits = model.BatHits,
                    Comments = model.Comments,
                    Errors = model.Errors,
                    Innings = model.Innings,
                    K = model.K,
                    PitchCount = model.PitchCount,
                    PitchHits = model.PitchHits,
                    Runs = model.Runs,
                    QABs = model.QABs,
                    TotalChances = model.TotalChances,
                    MsgText = "",
                    MsgType = "",
                    ReturnPrimaryId = ""
                };

                _gameManagementService.SoftballGameRosterPlayerStatUpdate(ref data);

                if (data.MsgType != "OK")
                    returnmodel.IsError = true;
                returnmodel.Message = new List<KeyValue>() { new KeyValue { Key = "", Value = data.MsgText } };
                return returnmodel;
            }

            returnmodel.IsError = true;
            returnmodel.Message = new List<KeyValue>() { new KeyValue { Key = "", Value = "Error Occured." } };
            return returnmodel;

        }

        public CommonResponseModel GetPlayerGameStat(long gameRosterId, int playerId, bool isBaseball, bool isSoftball)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var model = new GameRosterPlayerGameStatGetInputModel
            {
                RequestingUserId = user.UserId,
                GameRosterId = gameRosterId,
                PlayerId = playerId,

            };

            var returnmodel = new CommonResponseModel();

            if (isBaseball == true && isSoftball == false)
            {
                var data = _gameManagementService.GetBaseballGameRosterPlayerStat(model);
                returnmodel.Data = data;
                return returnmodel;

            }
            else if (isSoftball == true && isBaseball == false)
            {
                var data = _gameManagementService.GetSoftballGameRosterPlayerStat(model);
                returnmodel.Data = data;
                return returnmodel;
            }

            returnmodel.Data = null;

            ////if (data.MsgType != "OK")
            ////    returnmodel.IsError = true;
            //returnmodel.Message = new List<KeyValue>() { new KeyValue { Key = "", Value = data.MsgText } };
            return returnmodel;
        }

        public CommonResponseModel PlayerBaseballStatReport(int userId, int seasonId = 0)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

            var requestingUserId = user.UserId;
            if (userId == 0)
                userId = user.UserId;
            var data = _gameManagementService.PlayerBaseballStatReport(userId, requestingUserId, seasonId);
            var returnmodel = new CommonResponseModel();
            returnmodel.Data = data;

            return returnmodel;
        }

        public CommonResponseModel PlayerBaseballStatReportPublicProfile(int userId, int seasonId = 0)
        {
            // var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

            var requestingUserId = userId;
            if (userId == 0)
                userId = userId;
            var data = _gameManagementService.PlayerBaseballStatReport(userId, requestingUserId, seasonId);
            var returnmodel = new CommonResponseModel();
            returnmodel.Data = data;

            return returnmodel;
        }

        public CommonResponseModel PlayerProfileBaseballStatByTeam(int seasonTeamId, int userId)
        {

            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

            var requestingUserId = user.UserId;
            if (userId == 0)
                userId = user.UserId;
            var data = _gameManagementService.PlayerProfileBaseballStatByTeam(seasonTeamId, userId, requestingUserId);
            var returnmodel = new CommonResponseModel();
            returnmodel.Data = data;

            return returnmodel;
        }
       


        public CommonResponseModel OrganizationBaseballTeamStat(int seasonId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var requestingUserId = user.UserId;
            var data = _gameManagementService.OrganizationBaseballTeamStat(seasonId, requestingUserId);
            var returnmodel = new CommonResponseModel();
            returnmodel.Data = data;
            return returnmodel;
        }

        public CommonResponseModel OrganizationBaseballStatGameWise(int seasonTeamId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = _gameManagementService.OrganizationBaseballStatGameWise(seasonTeamId, user.UserId);
            var returnCommonModel = new CommonResponseModel();
            returnCommonModel.Data = data;
            return returnCommonModel;

        }

        public CommonResponseModel GamePlayerBaseballStatGet(int gameRosterId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = _gameManagementService.GamePlayerBaseballStatGet(gameRosterId, user.UserId);
            var returnCommonModel = new CommonResponseModel();
            returnCommonModel.Data = data;
            return returnCommonModel;

        }

        public CommonResponseModel GetPlayerGameStatForSoccer(long gameRosterId, int playerId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var model = new GameRosterPlayerSoccerGameStatGetInputModel
            {

                RequestingUserId = user.UserId,
                GameRosterId = gameRosterId,
                PlayerId = playerId,

            };
            var data = _gameManagementService.GetSoccerGameRosterPlayerStat(model);
            var returnmodel = new CommonResponseModel();
            returnmodel.Data = data;
            ////if (data.MsgType != "OK")
            ////    returnmodel.IsError = true;
            //returnmodel.Message = new List<KeyValue>() { new KeyValue { Key = "", Value = data.MsgText } };
            return returnmodel;
        }

        public CommonResponseModel UpdatePlayerSoccerStats(SoccerPlayerGameStatViewModel model)
        {
            var actiontype = "UPDATE";
            if (model.SoccerPlayerStatId == 0)
                actiontype = "ADD";

            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = new SoccerGameRosterPlayerStatInputModel
            {
                ActionType = actiontype,
                Assists = model.Assists,
                Comments = model.Comments,
                FoulsCommitted = model.FoulsCommitted,
                FoulsSuffered = model.FoulsSuffered,
                GameRosterId = model.GameRosterId,
                GameStarted = model.GameStarted,
                Goals = model.Goals,
                GoalSaves = model.GoalSaves,
                MinutesPlayed = model.MinutesPlayed,
                OpponentShotsOnGoal = model.OpponentShotsOnGoal,
                OwnGoal = model.OwnGoal,
                PenaltyMissed = model.PenaltyMissed,
                PenaltySaves = model.PenaltySaves,
                PlayerId = model.PlayerId,
                RedCards = model.RedCards,
                RequestingUserId = user.UserId,
                SavePercentage = model.SavePercentage,
                Shots = model.Shots,
                ShotsOnGoal = model.ShotsOnGoal,
                SoccerPlayerStatId = model.SoccerPlayerStatId,
                Tackles = model.Tackles,
                YellowCards = model.YellowCards,
                MsgText = "",
                MsgType = "",
                ReturnPrimaryId = ""
            };
            _gameManagementService.SoccerPlayerStatsUpdate(ref data);
            var returnmodel = new CommonResponseModel();
            if (data.MsgType != "OK")
                returnmodel.IsError = true;
            returnmodel.Message = new List<KeyValue>() { new KeyValue { Key = "", Value = data.MsgText } };
            return returnmodel;
        }

        public CommonResponseModel GetPlayerGameStatForSoccer(long gameRosterId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = _gameManagementService.GamePlayerSoccerStatGet(gameRosterId, user.UserId);

            var returnCommonModel = new CommonResponseModel();
            returnCommonModel.Data = data;
            return returnCommonModel;
        }

        public CommonResponseModel OrganizationSoccerTeamStat(int seasonId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var requestingUserId = user.UserId;
            var data = _gameManagementService.OrganizationSoccerTeamStat(seasonId, requestingUserId);
            var returnmodel = new CommonResponseModel();
            returnmodel.Data = data;
            return returnmodel;
        }

        public CommonResponseModel PlayerSoccerStatReport(int userId, int seasonId = 0)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

            var requestingUserId = user.UserId;
            if (userId == 0)
                userId = user.UserId;
            var data = _gameManagementService.PlayerSoccerStatReport(userId, requestingUserId, seasonId);
            var returnmodel = new CommonResponseModel();
            returnmodel.Data = data;

            return returnmodel;
        }


        public CommonResponseModel PlayerSoccerStatReportForOuterPublicProfile(int userId, int seasonId = 0)
        {
            var data = _gameManagementService.PlayerSoccerStatReport(userId, userId, seasonId);
            var returnmodel = new CommonResponseModel();
            returnmodel.Data = data;
            return returnmodel;
        }

        public CommonResponseModel OrganizationSoccerStatGameWise(int seasonTeamId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = _gameManagementService.OrganizationSoccerStatGameWise(seasonTeamId, user.UserId);
            var returnCommonModel = new CommonResponseModel();
            returnCommonModel.Data = data;
            return returnCommonModel;

        }

        public CommonResponseModel PlayerProfileSoccerStatByTeam(int seasonTeamId, int userId)
        {

            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

            var requestingUserId = user.UserId;
            if (userId == 0)
                userId = user.UserId;
            var data = _gameManagementService.PlayerProfileSoccerStatByTeam(seasonTeamId, userId, requestingUserId);
            var returnmodel = new CommonResponseModel();
            returnmodel.Data = data;

            return returnmodel;
        }

        public CommonResponseModel PerformanceCenterStatSummaryGet(string seasonTeamIds, int userId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

            var requestingUserId = user.UserId;
            if (userId == 0)
                userId = user.UserId;
            var data = _gameManagementService.PerformanceCenterStatSummary(seasonTeamIds, userId, requestingUserId);
            var returnmodel = new CommonResponseModel();
            returnmodel.Data = data;

            return returnmodel;
        }

        public CommonResponseModel GetGamePlayersStat(long gameRosterId)
        {
            var data = _gameManagementService.GetGamePlayersStat(gameRosterId, CommonHelper.ReqUserId());
            var returnmodel = new CommonResponseModel();
            returnmodel.Data = data;
            return returnmodel;
        }

        //public CommonResponseModel PlayerSeasonTeamStatSummeryBaseballGet(int seasonTeamId, int userId)
        //{

        //    var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

        //    var requestingUserId = user.UserId;
        //    if (userId == 0)
        //        userId = user.UserId;
        //    var data = _gameManagementService.PlayerSeasonTeamStatSummeryBaseballGet(seasonTeamId, userId, requestingUserId);
        //    var returnmodel = new CommonResponseModel();
        //    returnmodel.Data = data;

        //    return returnmodel;
        //}
        //public CommonResponseModel PlayerSeasonTeamStatSummerySoccerGet(int seasonTeamId, int userId)
        //{

        //    var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

        //    var requestingUserId = user.UserId;
        //    if (userId == 0)
        //        userId = user.UserId;
        //    var data = _gameManagementService.PlayerSeasonTeamStatSummerySoccerGet(seasonTeamId, userId, requestingUserId);
        //    var returnmodel = new CommonResponseModel();
        //    returnmodel.Data = data;
        //    return returnmodel;

        //}
        //public CommonResponseModel PlayerSeasonTeamStatSoccerGet(int seasonTeamId, int userId)
        //{

        //    var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

        //    var requestingUserId = user.UserId;
        //    if (userId == 0)
        //        userId = user.UserId;
        //    var data = _gameManagementService.PlayerSeasonTeamStatSoccerGet(seasonTeamId, userId, requestingUserId);
        //    var returnmodel = new CommonResponseModel();
        //    returnmodel.Data = data;
        //    return returnmodel;

        //}
        ////PlayerSeasonTeamStatBaseballGet
        //public CommonResponseModel PlayerSeasonTeamStatBaseballGet(int seasonTeamId, int userId)
        //{

        //    var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

        //    var requestingUserId = user.UserId;
        //    if (userId == 0)
        //        userId = user.UserId;
        //    var data = _gameManagementService.PlayerSeasonTeamStatBaseballGet(seasonTeamId, userId, requestingUserId);
        //    var returnmodel = new CommonResponseModel();
        //    returnmodel.Data = data;
        //    return returnmodel;

        //}
    }
}