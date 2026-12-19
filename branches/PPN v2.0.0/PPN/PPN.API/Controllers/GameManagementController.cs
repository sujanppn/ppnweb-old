using System;
using System.Collections.Generic;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Threading.Tasks;
using System.Web.Http;
using PPN.API.Helper;
using PPN.API.ViewModel;
using PPN.API.ViewModelService;
using PPN.Service.User;

namespace PPN.API.Controllers
{
    [Authorize]
    [RoutePrefix("api/gamemanagement")]
    public class GameManagementController : ApiController
    {
        private readonly IGameManagementViewModelService _gameManagementViewModelService;
        private readonly IUserInfoService _userInfoService;
        public GameManagementController(IGameManagementViewModelService gameManagementViewModelService, IUserInfoService userInfoService)
        {
            _gameManagementViewModelService = gameManagementViewModelService;
            _userInfoService = userInfoService;
        }

        #region Game Stat



        [HttpGet]
        [Route("GetGameRosterCoachesList/{eventMetaId}")] //Assigned Coaches
        public async Task<IHttpActionResult> GetGameRosterCoachesList(int eventMetaId)
        {
            var data = _gameManagementViewModelService.GetGameRosterAssignedCoachesList(eventMetaId);
            var outputModel = new CommonResponseModel();
            outputModel.Data = data;
            outputModel.Message = new List<KeyValue>();
            return Ok(outputModel);
        }


        [HttpGet]
        [Route("GetGameRosterTeamScore/{eventMetaId}")]
        public async Task<IHttpActionResult> GetGameRosterTeamScore(int eventMetaId)
        {
            var data = _gameManagementViewModelService.GetGameRosterTeamScore(eventMetaId);
            var outputModel = new CommonResponseModel();
            outputModel.Data = data;
            outputModel.Message = new List<KeyValue>();
            return Ok(outputModel);
        }
        #endregion

        [HttpPost]
        [Route("GameRosterTeamScoreUpdate")]
        public async Task<HttpResponseMessage> GameRosterTeamScoreUpdate(GameRosterTeamScoreViewModel model)
        {
            if (!ModelState.IsValid)
            {
                if (model.TeamScore == null)
                {
                    ModelState.AddModelError("TeamScore", "Invalid Team Score");
                }

                if (model.OpponentScore == null)
                {
                    ModelState.AddModelError("OpponentScore", "Invalid Opponent Score");
                }


                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var results = _gameManagementViewModelService.GameRosterTeamScoreUpdate(model);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        [HttpGet]
        [Route("GetGameStatFields/{gameRosterId}")]
        public async Task<HttpResponseMessage> GetGameStatFields(int gameRosterId)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var results = _gameManagementViewModelService.GetGameStatFields(gameRosterId);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }
        [HttpGet]
        [Route("GetGameStatFieldsPc/{organizationId}/{gameStatFor}")]
        public async Task<HttpResponseMessage> GetGameStatFieldsPc(int organizationId, string gameStatFor)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var results = _gameManagementViewModelService.GetGameStatFieldsPc(organizationId, gameStatFor);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        [HttpPost]
        [Route("UpdatePlayerGameStat")]
        public async Task<HttpResponseMessage> UpdatePlayerGameStat(GameManagementPlayerGameStatViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var results = _gameManagementViewModelService.UpdatePlayerGameStat(model);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        [HttpGet]
        [Route("GetPlayerGameStat/{gameRosterId}/{playerId}/{isBaseball}/{isSoftball}")]
        public async Task<HttpResponseMessage> GetPlayerGameStat(Int64 gameRosterId, int playerId, bool isBaseball = false, bool isSoftball = false)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var results = _gameManagementViewModelService.GetPlayerGameStat(gameRosterId, playerId, isBaseball, isSoftball);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        /// <summary>
        /// For all sports return jsob object 
        /// </summary>
        /// <param name="gameRosterId"></param>
        /// <returns></returns>
        [HttpGet]
        [Route("GetGamePlayersStat/{gameRosterId}")]
        public async Task<HttpResponseMessage> GetGamePlayersStat(Int64 gameRosterId)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var results = _gameManagementViewModelService.GetGamePlayersStat(gameRosterId);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        [HttpGet]
        [Route("PlayerProfileBaseballStat/{userId}/{seasonId}")]
        public async Task<HttpResponseMessage> PlayerProfileBaseballStat(int userId = 0, int seasonId = 0)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var results = _gameManagementViewModelService.PlayerBaseballStatReport(userId, seasonId);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }


        //here
        [AllowAnonymous]
        [HttpGet]
        [Route("PlayerProfileBaseballStatByGuid/{userGuid}/{seasonId}")]
        public async Task<HttpResponseMessage> PlayerProfileBaseballStatByGuid(Guid userGuid, int seasonId = 0)
        {
            //var returnModel = new CommonResponseModel();
            //if (model == null)
            //{
            //    returnModel.IsError = true;
            //    ModelState.AddModelError("", "Invalid  Request");
            //    returnModel.Message = CommonHelper.GetModelStateError(ModelState);
            //    return Request.CreateResponse(HttpStatusCode.BadRequest, returnModel);
            //}

            var user = _userInfoService.Query(x => x.UserCode == userGuid).Select().FirstOrDefault();

            var returnModel = new CommonResponseModel();
            if (user == null)
            {
                returnModel.IsError = true;
                ModelState.AddModelError("", "Invalid  Request");
                returnModel.Message = CommonHelper.GetModelStateError(ModelState);
                return Request.CreateResponse(HttpStatusCode.BadRequest, returnModel);
            }

            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }


            var results = _gameManagementViewModelService.PlayerBaseballStatReportPublicProfile(user.UserId, seasonId);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }



        [HttpGet]
        [Route("PlayerProfileBaseballStatByTeam/{SeasonTeamId}/{userId}")]
        public async Task<HttpResponseMessage> PlayerProfileBaseballStatByTeam(int seasonTeamId, int userId = 0)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var results = _gameManagementViewModelService.PlayerProfileBaseballStatByTeam(seasonTeamId, userId);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }


        [HttpGet]
        [Route("OrganizationBaseballTeamStatV2")]
        public async Task<HttpResponseMessage> OrganizationBaseballTeamStatV2([FromUri] OrganizationTeamStatInputModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var results = _gameManagementViewModelService.OrganizationBaseballTeamStat(model.SeasonId??0);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }


        [HttpGet]
        [Route("OrganizationBaseballTeamStat/{seasonId}")]
        public async Task<HttpResponseMessage> OrganizationBaseballTeamStat(int seasonId)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var results = _gameManagementViewModelService.OrganizationBaseballTeamStat(seasonId);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }


        [HttpGet]
        [Route("OrganizationBaseballStatGameWise/{seasonTeamId}")]
        public async Task<HttpResponseMessage> OrganizationBaseballStatGameWise(int seasonTeamId)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var results = _gameManagementViewModelService.OrganizationBaseballStatGameWise(seasonTeamId);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }




        [HttpGet]
        [Route("GamePlayerBaseballStatGet/{gameRosterId}")]
        public async Task<HttpResponseMessage> GamePlayerBaseballStatGet(int gameRosterId)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var results = _gameManagementViewModelService.GamePlayerBaseballStatGet(gameRosterId);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }



        //
        //[HttpPost]
        //[Route("UpdatePlayerGameStat")]
        //public async Task<HttpResponseMessage> UpdatePlayerGameStat(GameManagementPlayerGameStatViewModel model)
        //{
        //    if (!ModelState.IsValid)
        //    {
        //        var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
        //        return Request.CreateResponse(HttpStatusCode.BadRequest, data);
        //    }
        //    var results = _gameManagementViewModelService.UpdatePlayerGameStat(model);
        //    if (!results.IsError)
        //        return Request.CreateResponse(HttpStatusCode.OK, results);
        //    return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        //}

        //[HttpGet]
        //[Route("GetPlayerGameStat/{playerGameStatId}/{gameRosterId}/{playerId}")]
        //public async Task<HttpResponseMessage> GetPlayerGameStat(int playerGameStatId, Int64 gameRosterId, int playerId)
        //{
        //    if (!ModelState.IsValid)
        //    {
        //        var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
        //        return Request.CreateResponse(HttpStatusCode.BadRequest, data);
        //    }

        //    var results = _gameManagementViewModelService.GetPlayerGameStat(playerGameStatId, gameRosterId,playerId);
        //    if (!results.IsError)
        //        return Request.CreateResponse(HttpStatusCode.OK, results);
        //    return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        //}

        #region Soccer Stats

        [HttpGet]
        [Route("GetRosterSoccerStats/{gameRosterId}/{playerId}")]
        public async Task<HttpResponseMessage> GetRosterSoccerStats(Int64 gameRosterId, int playerId)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var results = _gameManagementViewModelService.GetPlayerGameStatForSoccer(gameRosterId, playerId);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        [HttpPost]
        [Route("UpdateRosterPlayerSoccerStats")]
        public async Task<HttpResponseMessage> UpdatePlayerSoccerStats(SoccerPlayerGameStatViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var results = _gameManagementViewModelService.UpdatePlayerSoccerStats(model);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        [HttpGet]
        [Route("GetRosterSoccerStats/{gameRosterId}")]
        public async Task<HttpResponseMessage> GetRosterSoccerStats(long gameRosterId)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var results = _gameManagementViewModelService.GetPlayerGameStatForSoccer(gameRosterId);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        [HttpGet]
        [Route("OrganizationSoccerTeamStat/{seasonId}")]
        public async Task<HttpResponseMessage> OrganizationSoccerTeamStat(int seasonId)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var results = _gameManagementViewModelService.OrganizationSoccerTeamStat(seasonId);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        [HttpGet]
        [Route("PlayerProfileSoccerStat/{userId}/{seasonId}")]
        public async Task<HttpResponseMessage> PlayerProfileSoccerStat(int userId = 0, int seasonId = 0)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var results = _gameManagementViewModelService.PlayerSoccerStatReport(userId, seasonId);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        [AllowAnonymous]
        [HttpGet]
        [Route("PlayerProfileSoccerStatByGuid/{userGuid}/{seasonId}")]
        public async Task<HttpResponseMessage> PlayerProfileSoccerStatByGuid(Guid userGuid, int seasonId = 0)
        {

            var user = _userInfoService.Query(x => x.UserCode == userGuid).Select().FirstOrDefault();
            var returnModel = new CommonResponseModel();
            if (user == null)
            {
                returnModel.IsError = true;
                ModelState.AddModelError("", "Invalid  Request");
                returnModel.Message = CommonHelper.GetModelStateError(ModelState);
                return Request.CreateResponse(HttpStatusCode.BadRequest, returnModel);
            }

            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var results = _gameManagementViewModelService.PlayerSoccerStatReportForOuterPublicProfile(user.UserId, seasonId);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        [HttpGet]
        [Route("OrganizationSoccerStatGameWise/{seasonTeamId}")]
        public async Task<HttpResponseMessage> OrganizationSoccerStatGameWise(int seasonTeamId)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var results = _gameManagementViewModelService.OrganizationSoccerStatGameWise(seasonTeamId);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        [HttpGet]
        [Route("PlayerProfileSoccerStatByTeam/{SeasonTeamId}/{userId}")]
        public async Task<HttpResponseMessage> PlayerProfileSoccerStatByTeam(int seasonTeamId, int userId = 0)
        {

            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var results = _gameManagementViewModelService.PlayerProfileSoccerStatByTeam(seasonTeamId, userId);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        [HttpGet]
        [Route("PerformanceCenterStatSummaryGet/{userId?}/{seasonTeamIds?}")]
        public async Task<HttpResponseMessage> PlayerSeasonTeamStatSummerySoccerGet(int userId = 0, string seasonTeamIds = "")
        {

            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var results = _gameManagementViewModelService.PerformanceCenterStatSummaryGet(seasonTeamIds, userId);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        //[HttpGet]
        //[Route("PlayerSeasonTeamStatSummerySoccerGet/{SeasonTeamId}/{userId}")]
        //public async Task<HttpResponseMessage> PlayerSeasonTeamStatSummerySoccerGet(int seasonTeamId, int userId = 0)
        //{

        //    if (!ModelState.IsValid)
        //    {
        //        var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
        //        return Request.CreateResponse(HttpStatusCode.BadRequest, data);
        //    }

        //    var results = _gameManagementViewModelService.PlayerSeasonTeamStatSummerySoccerGet(seasonTeamId, userId);
        //    if (!results.IsError)
        //        return Request.CreateResponse(HttpStatusCode.OK, results);
        //    return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        //}
        //[HttpGet]
        //[Route("PlayerSeasonTeamStatSoccerGet/{SeasonTeamId}/{userId?}")]
        //public async Task<HttpResponseMessage> PlayerSeasonTeamStatSoccerGet(int seasonTeamId, int userId = 0)
        //{

        //    if (!ModelState.IsValid)
        //    {
        //        var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
        //        return Request.CreateResponse(HttpStatusCode.BadRequest, data);
        //    }

        //    var results = _gameManagementViewModelService.PlayerSeasonTeamStatSoccerGet(seasonTeamId, userId);
        //    if (!results.IsError)
        //        return Request.CreateResponse(HttpStatusCode.OK, results);
        //    return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        //}
        //[HttpGet]
        //[Route("PlayerSeasonTeamStatSummeryBasedballGet/{SeasonTeamId}/{userId?}")]
        //public async Task<HttpResponseMessage> PlayerSeasonTeamStatSummeryBasedballGet(int seasonTeamId, int userId = 0)
        //{

        //    if (!ModelState.IsValid)
        //    {
        //        var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
        //        return Request.CreateResponse(HttpStatusCode.BadRequest, data);
        //    }

        //    var results = _gameManagementViewModelService.PlayerSeasonTeamStatSummeryBaseballGet(seasonTeamId, userId);
        //    if (!results.IsError)
        //        return Request.CreateResponse(HttpStatusCode.OK, results);
        //    return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        //}
        //[HttpGet]
        //[Route("PlayerSeasonTeamStatBaseballGet/{SeasonTeamId}/{userId?}")]
        //public async Task<HttpResponseMessage> PlayerSeasonTeamStatBaseballGet(int seasonTeamId, int userId = 0)
        //{

        //    if (!ModelState.IsValid)
        //    {
        //        var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
        //        return Request.CreateResponse(HttpStatusCode.BadRequest, data);
        //    }

        //    var results = _gameManagementViewModelService.PlayerSeasonTeamStatBaseballGet(seasonTeamId, userId);
        //    if (!results.IsError)
        //        return Request.CreateResponse(HttpStatusCode.OK, results);
        //    return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        //}


        #endregion
    }
}
