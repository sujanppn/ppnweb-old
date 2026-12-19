using System;
using System.Net;
using System.Net.Http;
using System.Threading.Tasks;
using System.Web.Http;
using PPN.API.Helper;
using PPN.API.ViewModel;
using PPN.API.ViewModelService;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Threading;
using PPN.API.Providers;
using System.Net.Http.Headers;
using Microsoft.AspNet.Identity;
using PPN.Entities.StoredProcedures.Models.Org;
using PPN.Service.Organization;
using PPN.Service.User;
using Elmah;

namespace PPN.API.Controllers
{
    [Authorize]
    [RoutePrefix("api/orgplayer")]
    public class OrgPlayerController : BaseApiController
    {
        private readonly IOrgPlayerViewModelService _orgPlayerViewModelService;
        private readonly IPlayerContractViewModelService _playerContractViewModelService;
        private readonly IGeneralFileViewModelService _generalFileViewModelService;
        private readonly IOrganizationViewModelService _organizationViewModelService;
        private readonly IOrgPlayerService _orgPlayerService;
        private readonly INotificationViewModelService _notificationViewModelService;
        private readonly IOrganizationInfoService _organizationInfoService;
        private readonly CustomUserManager _userManager;
        private readonly IUnverifiedPlayerService _unverifiedPlayerService;

        public OrgPlayerController(IOrgPlayerViewModelService orgPlayerViewModelService, IPlayerContractViewModelService playerContractViewModelService,
                IFileUploadProvider fileUploadProvider, IGeneralFileViewModelService generalFileViewModelService, IOrganizationViewModelService organizationViewModelService
            , IOrgPlayerService orgPlayerService, INotificationViewModelService notificationViewModelService, IOrganizationInfoService organizationInfoService, IUnverifiedPlayerService unverifiedPlayerService)
        {
            _orgPlayerViewModelService = orgPlayerViewModelService;
            _playerContractViewModelService = playerContractViewModelService;
            _generalFileViewModelService = generalFileViewModelService;
            _organizationViewModelService = organizationViewModelService;
            _orgPlayerService = orgPlayerService;
            _notificationViewModelService = notificationViewModelService;
            _organizationInfoService = organizationInfoService;
            _userManager = Startup.UserManagerFactory();
            _unverifiedPlayerService = unverifiedPlayerService;
        }


        #region PlayerInsertByCoach

        [HttpPost]
        [Route("PlayerInsertByCoach")]
        public async Task<HttpResponseMessage> PlayerInsertByCoach(InsertPlayerByCoachViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var resultsdata = _orgPlayerViewModelService.PlayerInsertByCoach(model);

            if (!resultsdata.IsError)
            {

                if (model.SendNotify)
                {
                    var organization = _organizationInfoService.Queryable().Where((x => x.OrganizationId == model.OrganizationId));
                    var organizationName = organization.Select(x => x.OrganizationName).FirstOrDefault();
                    //var adminCoachList = _organizationViewModelService.OrgAdminCoachListGet(model.OrganizationId ?? 0);
                    var adminCoachList = _organizationViewModelService.OrgAdminCoachListGetByCode(model.OrganizationId ?? 0);
                    var playerName = model.FirstName + " " + model.LastName;
                    _notificationViewModelService.SendNewPlayerSignedUpNotification(adminCoachList, playerName, organizationName);
                }
                return Request.CreateResponse(HttpStatusCode.OK, resultsdata);

            }
            return Request.CreateResponse(HttpStatusCode.BadRequest, resultsdata);
        }
        #endregion

        [HttpPost]
        [Route("StatusUpdate")]
        public async Task<HttpResponseMessage> StatusUpdate(OrgPlayerStatusUpdateViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var retrunmodel = _orgPlayerViewModelService.OrgPlayerStatusUpdate(model);
            if (retrunmodel.IsError)
                return Request.CreateResponse(HttpStatusCode.BadRequest, retrunmodel);
            if (model.SendNotify && model.UserStatusId == 3 && !retrunmodel.IsError && model.OrganizationId != 0)
            {
                //var adminCoachList = _organizationViewModelService.OrgAdminCoachListGet(model.OrganizationId);
                var adminCoachList = _organizationViewModelService.OrgAdminCoachListGetByCode(model.OrganizationId);
                var input = new OrgPlayerInputViewModel
                {
                    OrgId = model.OrganizationId,
                    PlayerId = model.PlayerId,
                    UserStatuses = "releasedUserstatus",
                    PageNumber = 1,
                    PageSize = 10,
                    ShowAll = 1
                };

                var playerModel = (OrgPlayerPaginationModel)_orgPlayerViewModelService.Get(input).Data;
                var player = playerModel.Players.FirstOrDefault();

                if (player != null)
                    model.PlayerName = player.PlayerName;

                var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
                model.ById = user.UserId;
                model.ByName = user.FullName;

                _notificationViewModelService.SendPlayerTerminatedNotification(model, adminCoachList);

            }
            return Request.CreateResponse(HttpStatusCode.OK, retrunmodel);
        }

        [HttpDelete]
        [Route("SeasonPlayerRemove/{seasonId}/{playerId}")]
        public async Task<HttpResponseMessage> SeasonPlayerRemove(int seasonId, int playerId)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var retrunmodel = _orgPlayerViewModelService.SeasonPlayerRemove(seasonId, playerId);
            if (retrunmodel.IsError)
                return Request.CreateResponse(HttpStatusCode.BadRequest, retrunmodel);
            return Request.CreateResponse(HttpStatusCode.OK, retrunmodel);
        }


        [HttpGet]
        [Route("Get")]
        public async Task<HttpResponseMessage> Get([FromUri] OrgPlayerInputViewModel param)
        {
            var data = _orgPlayerViewModelService.Get(param);
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }

        [HttpPost]
        [Route("OrgPlayerRankUpdate")]
        public async Task<HttpResponseMessage> OrgPlayerRankUpdate(OrgPlayerRankInputViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var retrunmodel = _orgPlayerViewModelService.OrgPlayerRankUpdate(model);
            if (retrunmodel.IsError)
                return Request.CreateResponse(HttpStatusCode.BadRequest, retrunmodel);
            return Request.CreateResponse(HttpStatusCode.OK, retrunmodel);
        }

        [HttpGet]
        [Route("OrgPlayerNotesGet")]
        public async Task<HttpResponseMessage> OrgPlayerNotesGet([FromUri] int playerId)
        {
            var data = _orgPlayerViewModelService.GetNotes(playerId);
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }

        [AllowAnonymous]
        [HttpGet]
        [Route("OrgPlayerNotesGetByGUID")]
        public async Task<HttpResponseMessage> OrgPlayerNotesGetByGUID([FromUri]  Guid? guid, int orgId = 0)
        {
            //var user = _userInfoService.Query(x => x.UserCode == model.Guid).Select().FirstOrDefault();
            var data = _orgPlayerViewModelService.GetNotesByGuId(guid, orgId);
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }




        [HttpPost]
        [Route("OrgPlayerNotesUpdateV2")]
        public async Task<HttpResponseMessage> OrgPlayerNotesUpdateV2(OrgPlayerNoteInputViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            if (model.Note.Length >= 2500)
            {
                ModelState.AddModelError("Limit Reached", "Maximum 2500 characters allowed.");
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var retrunmodel = _orgPlayerViewModelService.UpdateNote(model);
            if (retrunmodel.IsError)
                return Request.CreateResponse(HttpStatusCode.BadRequest, retrunmodel);
            return Request.CreateResponse(HttpStatusCode.OK, retrunmodel);
        }

        [HttpPost]
        [Route("OrgPlayerNotesDelete")]
        public async Task<HttpResponseMessage> OrgPlayerNotesDelete(int noteId)
        {
            var retrunmodel = _orgPlayerViewModelService.DeleteNote(noteId);
            if (retrunmodel.IsError)
                return Request.CreateResponse(HttpStatusCode.BadRequest, retrunmodel);
            return Request.CreateResponse(HttpStatusCode.OK, retrunmodel);
        }

        [HttpPost]
        [Route("OrgPlayerNotesUpdate")]
        public async Task<HttpResponseMessage> OrgPlayerNotesUpdate(OrgPlayerNotesUpdateModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var retrunmodel = _orgPlayerViewModelService.OrgPlayerNotesUpdate(Convert.ToInt32(model.PlayerId), model.Notes);
            if (retrunmodel.IsError)
                return Request.CreateResponse(HttpStatusCode.BadRequest, retrunmodel);
            return Request.CreateResponse(HttpStatusCode.OK, retrunmodel);
        }

        [HttpPost]
        [Route("CopyPlayersToSeason")]
        public async Task<HttpResponseMessage> CopyPlayersToSeason(OrgPlayerToSeasonViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            // sp.SeasonPlayer.UpdateBulk
            var retrunmodel = _orgPlayerViewModelService.CopyPlayersToSeason(model);
            if (retrunmodel.IsError)
                return Request.CreateResponse(HttpStatusCode.BadRequest, retrunmodel);
            return Request.CreateResponse(HttpStatusCode.OK, retrunmodel);
        }

        [HttpPost]
        [Route("RemovePlayersFromSeason")]
        public async Task<HttpResponseMessage> RemovePlayersFromSeason(OrgPlayerToSeasonViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            // sp.SeasonPlayer.BulkRemoveFromSeason
            var retrunmodel = _orgPlayerViewModelService.RemovePlayersFromSeason(model);
            if (retrunmodel.IsError)
                return Request.CreateResponse(HttpStatusCode.BadRequest, retrunmodel);
            return Request.CreateResponse(HttpStatusCode.OK, retrunmodel);
        }

        [HttpPost]
        [Route("CopyPlayersToOrganization")]
        public async Task<HttpResponseMessage> CopyPlayersToOrganization(OrgPlayerToChildOrgViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            // sp.SeasonPlayer.UpdateBulk
            var retrunmodel = _orgPlayerViewModelService.CopyPlayersToOrganization(model);
            if (retrunmodel.IsError)
                return Request.CreateResponse(HttpStatusCode.BadRequest, retrunmodel);
            return Request.CreateResponse(HttpStatusCode.OK, retrunmodel);
        }

        [HttpPost]
        [Route("UpdatePlayerContract")]
        public async Task<HttpResponseMessage> UpdatePlayerContract(PlayerContractUpdateViewModel model)
        {
            var isValidModel = true;
            if (model.EffectiveToDate < model.EffectiveDate)
            {
                isValidModel = false;
                ModelState.AddModelError("", "Expire date must be after the Start date.");
            }
            if (model.RenewalDate > model.EffectiveToDate)
            {
                isValidModel = false;
                ModelState.AddModelError("", "Renewal date must be before the Expire date.");
            }

            if (!ModelState.IsValid || !isValidModel)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var result = _playerContractViewModelService.UpdatePlayerContract(model);
            if (result.IsError)
                return Request.CreateResponse(HttpStatusCode.BadRequest, result);
            return Request.CreateResponse(HttpStatusCode.OK, result);
        }

        [HttpGet]
        [Route("GetOrgActiveContract")]
        public async Task<HttpResponseMessage> GetOrgActiveContract([FromUri] int userId, [FromUri] int orgId)
        {
            if (userId == 0 || orgId == 0)
            {
                var userNullResponse = new CommonResponseModel
                {
                    Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Invalid user or organization." } }
                    ,
                    IsError = true
                };
                return Request.CreateResponse(HttpStatusCode.BadRequest, userNullResponse);
            }

            var data = _playerContractViewModelService.GetPlayerContractList(userId, orgId, true);
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }

        [HttpGet]
        [Route("GetMyActiveContract")]
        public async Task<HttpResponseMessage> GetMyActiveContract([FromUri] int? UserId = 0)
        {
            var data = _playerContractViewModelService.GetMyContracts(true, UserId);
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }

        [HttpGet]
        [Route("GetMyContractHistory")]
        public async Task<HttpResponseMessage> GetMyContractHistory([FromUri] int? UserId = 0)
        {
            var data = _playerContractViewModelService.GetMyContracts(false, UserId);
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }

        [HttpGet]
        [Route("GetOrgContractHistory")]
        public async Task<HttpResponseMessage> GetOrgContractHistory([FromUri] int userId, [FromUri] int orgId)
        {
            if (userId == null || userId == 0 || orgId == null || orgId == 0)
            {
                var userNullResponse = new CommonResponseModel
                {
                    Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Invalid user or organization." } }
                    ,
                    IsError = true
                };
                return Request.CreateResponse(HttpStatusCode.BadRequest, userNullResponse);
            }

            var data = _playerContractViewModelService.GetPlayerContractList(userId, orgId);
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }

        [HttpPost]
        [Route("UploadContractDocFile")]
        public async Task<HttpResponseMessage> UploadContractDocFile()
        {
            var response = _playerContractViewModelService.UploadContractDocFile(Request.Content);
            if (response.IsError)
            {
                return Request.CreateResponse(HttpStatusCode.BadRequest, response);
            }
            return Request.CreateResponse(HttpStatusCode.OK, response);
        }

        [HttpGet]
        [Route("DownloadUserContract/{id}")]
        public async Task<HttpResponseMessage> DownloadUserContract(string id)
        {

            var contractFilePath = _playerContractViewModelService.GetUserContractFilePath(id);
            contractFilePath = _generalFileViewModelService.GetCopiedFile(contractFilePath);

            if (!string.IsNullOrEmpty(contractFilePath) && File.Exists(contractFilePath))
            {
                HttpResponseMessage result = new HttpResponseMessage(HttpStatusCode.OK);
                var stream = new FileStream(contractFilePath, FileMode.Open);
                result.Content = new StreamContent(stream);
                result.Content.Headers.ContentDisposition = new ContentDispositionHeaderValue("Attachment")
                {
                    FileName = Path.GetFileName(contractFilePath)
                };
                result.Content.Headers.ContentType = new MediaTypeHeaderValue("application/octet-stream");
                return result;
            }
            var errorResponse = new CommonResponseModel() { IsError = true, Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "The document does not exist or you do not have sufficient permission to access it." } } };
            return this.Request.CreateResponse(HttpStatusCode.NotFound, errorResponse);
        }

        [HttpGet]
        [Route("DownloadUserSignedContract/{id}")]
        public async Task<HttpResponseMessage> DownloadUserSignedContract(string id)
        {

            var contractFilePath = _playerContractViewModelService.GetUserSignedContractFilePath(id);
            if (!string.IsNullOrEmpty(contractFilePath) && File.Exists(contractFilePath))
            {
                HttpResponseMessage result = new HttpResponseMessage(HttpStatusCode.OK);
                var stream = new FileStream(contractFilePath, FileMode.Open);
                result.Content = new StreamContent(stream);
                result.Content.Headers.ContentDisposition = new ContentDispositionHeaderValue("Attachment")
                {
                    FileName = Path.GetFileName(contractFilePath)
                };
                result.Content.Headers.ContentType = new MediaTypeHeaderValue("application/octet-stream");
                return result;
            }
            var errorResponse = new CommonResponseModel() { IsError = true, Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "The document does not exist or you do not have sufficient permission to access it." } } };
            return this.Request.CreateResponse(HttpStatusCode.NotFound, errorResponse);
        }

        [HttpGet]
        [Route("GetContractDocs/{contractId}")]
        public async Task<HttpResponseMessage> GetContractDocs(int contractId)
        {
            if (contractId == null || contractId == 0)
            {
                var userNullResponse = new CommonResponseModel
                {
                    Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Invalid request." } }
                    ,
                    IsError = true
                };
                return Request.CreateResponse(HttpStatusCode.BadRequest, userNullResponse);
            }

            var data = _playerContractViewModelService.GetContractDocHistory(contractId);
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }

        [HttpPost]
        [Route("DelUserContract")]
        public async Task<HttpResponseMessage> DelUserContract([FromBody] int contractId)
        {
            var isValidModel = true;
            if (contractId == null || contractId == 0)
            {
                isValidModel = false;
                ModelState.AddModelError("", "Invalid request.");
            }
            if (!isValidModel)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var result = _playerContractViewModelService.DelUserContract(contractId);
            if (result.IsError)
                return Request.CreateResponse(HttpStatusCode.BadRequest, result);
            return Request.CreateResponse(HttpStatusCode.OK, result);
        }

        [HttpGet]
        [Route("GetContractStatusWiseOrgPlayerCount/{orgId}")]
        public async Task<HttpResponseMessage> GetContractStatusWiseOrgPlayerCount(int orgId)
        {
            var data = _orgPlayerViewModelService.GetContractStatusWiseOrgPlayerCount(orgId);
            if (data.IsError)
            {
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }

        #region PlayerDetailsofTryout
        [HttpGet]
        [Route("PlayerDetailsofTryout/{eventMetaId}/{userId}")]
        public async Task<HttpResponseMessage> PlayerDetailsofTryout([FromUri] Int64 eventMetaId, [FromUri] int userId)
        {
            if (eventMetaId <= 0)
            {
                var userNullResponse = new CommonResponseModel
                {
                    Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Invalid user or event." } }
                    ,
                    IsError = true
                };
                return Request.CreateResponse(HttpStatusCode.BadRequest, userNullResponse);
            }

            var data = _orgPlayerViewModelService.PlayerDetailsofTryout(eventMetaId, userId);
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }
        #endregion

        #region PlayerBulkInsert


        [HttpPost]
        [Route("OrgPlayerBulkInsert")]
        public async Task<HttpResponseMessage> OrgPlayerBulkInsert(OrgPlayerBulkInsertViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            try
            {
                var data = new CommonResponseModel();
                var result = await _orgPlayerViewModelService.OrgPlayerBulkInsert(model);
                if (result.IsError == true)
                {
                    return Request.CreateResponse(HttpStatusCode.BadRequest, result);
                }
                return Request.CreateResponse(HttpStatusCode.OK, data);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                var errorModel = new CommonResponseModel
                {
                    IsError = true,
                    Message = new List<KeyValue>() { new KeyValue() { Key = "Exception", Value = ex.Message } }
                };
                return Request.CreateResponse(HttpStatusCode.BadRequest, errorModel);
            }
        }


        [HttpGet]
        [Route("UnverifiedPlayerListGet/{orgId}")]
        public async Task<HttpResponseMessage> UnverifiedPlayerListGet(int orgId)
        {
            if (orgId <= 0)
            {
                var userNullResponse = new CommonResponseModel
                {
                    Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Invalid request" } },
                    IsError = true
                };
                return Request.CreateResponse(HttpStatusCode.BadRequest, userNullResponse);
            }

            var data = _orgPlayerViewModelService.UnverifiedPlayerListGet(orgId);
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }


        [HttpDelete]
        [Route("UnverifiedPlayerDelete/{unverifiedPlayerId}")]
        public async Task<HttpResponseMessage> UnverifiedPlayerDelete(int unverifiedPlayerId)
        {
            if (unverifiedPlayerId <= 0)
            {
                var userNullResponse = new CommonResponseModel
                {
                    Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Invalid request" } },
                    IsError = true
                };
                return Request.CreateResponse(HttpStatusCode.BadRequest, userNullResponse);
            }

            var data = _orgPlayerViewModelService.UnverifiedPlayerDelete(unverifiedPlayerId);
            return Request.CreateResponse(HttpStatusCode.OK);
        }


        #endregion


    }
}

