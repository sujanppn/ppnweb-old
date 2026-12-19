using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading;
using System.Threading.Tasks;
using System.Web.Http;
using Elmah;
using Newtonsoft.Json;
using PPN.API.Helper;
using PPN.API.Models;
using PPN.API.Models.Organization;
using PPN.API.ViewModelService;
using PPN.Entities.StoredProcedures.Models.Org;
using PPN.Service.Notification;
using PPN.Service.Organization;
using PPN.Service.User;
using Repository.Pattern.UnitOfWork;
using PPN.Service.Scheduler;
using PPN.Entities.StoredProcedures.Models;
using PPN.API.ViewModel;
using System.Web.Configuration;
using System.Net.Http;
using System.Net;


namespace PPN.API.Controllers
{
    [RoutePrefix("api/OrgSettings")]
    public class OrgSettingsController : ApiController
    {
        private readonly IOrgBioSettingsService _orgBioSettingsService;
        private readonly IOrganizationInfoService _organizationInfoService;
        private readonly INotificationTemplateService _notificationTemplateService;
        private readonly INotificationViewService _notificationViewService;
        private readonly CustomUserManager _userManager;
        private readonly INotificationViewModelService _notificationViewModelService;
        private readonly ITaskService _taskService;

        public OrgSettingsController(IOrganizationInfoService organizationInfoService, IOrgBioSettingsService orgBioSettingsService, INotificationTemplateService notificationTemplateService,
                INotificationViewService notificationViewService, INotificationViewModelService notificationViewModelService, ITaskService taskService)
        //:base(noticeReceiverService,unitOfWorkAsync, notificationService)
        {
            _orgBioSettingsService = orgBioSettingsService;
            _organizationInfoService = organizationInfoService;
            _notificationTemplateService = notificationTemplateService;
            _notificationViewService = notificationViewService;
            _userManager = Startup.UserManagerFactory();
            _notificationViewModelService = notificationViewModelService;
            _taskService = taskService;
        }

        #region Team Settings

        [HttpGet]
        [Authorize]
        [Route("GetOrgBioSettings/{playingCatId}")]
        public async Task<IHttpActionResult> GetOrgBioSettings(int playingCatId)
        {
            var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            const int bioCategoryId = 0;
            const int bioSettingsId = 0;
            var msgType = string.Empty;
            var msgText = string.Empty;
            var isOverridden = _orgBioSettingsService.CheckIfPlayingCatIsOverridden(playingCatId, user.UserId, ref msgType, ref msgText);
            if (msgType == "OK")
            {
                if (isOverridden)
                {
                    return Ok("Settings applied from Playing-Category: " + msgText);
                }
                var models = _orgBioSettingsService.GetOrgBioSettings(bioSettingsId, bioCategoryId, playingCatId, 0, 0, true);

                var result = (from o in models.OrgBioSettings
                              from m in models.BioMeasurementModel.Where(m => m.BioCategoryId == o.SubBioCategoryId).DefaultIfEmpty()
                              select new OrgTeamBioSettingsAPIModel()
                              {
                                  IsActive = o.IsActive,
                                  MeasurementUnitId = o.MeasurementUnitId,
                                  MeasurementUnitName = o.MeasurementUnitName ?? string.Empty,
                                  MeasurementUnits = m == null ? new List<MySelectModel>() : m.MeasurementUnits,//m.MeasurementUnits,
                                  OrganizationId = o.OrganizationId,
                                  OrgBioSettingId = o.OrgBioSettingId,
                                  ParentCategoryId = o.ParentCategoryId,
                                  ParentCategoryName = o.ParentCategoryName,
                                  PlayingCategoryId = o.PlayingCategoryId,
                                  PlayingCategoryName = o.ParentCategoryName ?? string.Empty,
                                  SportsId = o.SportsId,
                                  SubBioCategoryId = o.SubBioCategoryId,
                                  SubCategoryName = o.SubCategoryName,
                                  TargetMeasure = o.TargetMeasure
                              }).ToList();
                return Ok(result);
            }
            ModelState.AddModelError("", msgText);
            return BadRequest(ModelState);
        }

        [HttpGet]
        [Authorize]
        [Route("GetOrgTeamStatistics/{playingCatId}")]
        public async Task<IHttpActionResult> GetOrgTeamStatistics(int playingCatId)
        {
            try
            {
                var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                var msgType = string.Empty;
                var msgText = string.Empty;
                var isOverridden = _orgBioSettingsService.CheckIfPlayingCatIsOverridden(playingCatId, user.UserId, ref msgType, ref msgText);
                if (msgType == "OK")
                {
                    if (isOverridden)
                    {
                        return Ok("Settings applied from Playing-Category: " + msgText);
                    }
                    var resultJson = "";
                    _orgBioSettingsService.GetTeamStatistics(ref resultJson, playingCatId, user.UserId);
                    var jsonObj = JsonConvert.DeserializeObject(resultJson);
                    return Ok(jsonObj);
                }
                ModelState.AddModelError("", msgText);
                return BadRequest(ModelState);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                ModelState.AddModelError("", CommonHelper.ExceptionMessage());
                return BadRequest(ModelState);
            }
        }

        [HttpGet]
        [Authorize(Roles = "Coach")]
        [Route("GetPlayingCategories/{orgId}/{sportsId}")]
        public async Task<IHttpActionResult> GetPlayingCategories(int orgId, int sportsId)
        {
            var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var playingCategories = _orgBioSettingsService.GetPlayingCategories(orgId, sportsId, user.UserId);
            var playingCategoryEntModels = playingCategories as PlayingCategoryEntModel[] ?? playingCategories.ToArray();
            var result = new PlayingCategoryAPIModel { PlayingCategories = playingCategoryEntModels.ToList() };
            if (playingCategoryEntModels.Count(x => x.UseSettingsToAll) == 1)
            {
                result.IsApplied = true;
            }
            return Ok(result);
        }

        [HttpGet]
        [Authorize(Roles = "Coach")]
        [Route("GetPlayingCategoryLookups/{orgId}/{sportsId}")]
        public async Task<IHttpActionResult> GetPlayingCategoryLookups(int orgId, int sportsId)
        {
            var lookupJson = string.Empty;
            _organizationInfoService.GetOrgSeasonTeamLookupJson(lookupJson: ref lookupJson, orgId: orgId, sportsId: sportsId, lookupFor: "TEAMSKILLLEVEL,AGELEVEL");
            var jsonObject = JsonConvert.DeserializeObject(lookupJson);
            return Ok(jsonObject);
        }

        [HttpPost]
        [Authorize(Roles = "Coach")]
        [Route("SaveOrgBioSettings")]
        public async Task<IHttpActionResult> SaveOrgBioSettings(List<OrgBioSettings_Update> models)
        {
            if (!ModelState.IsValid)
            {
                return BadRequest(ModelState);
            }
            try
            {
                var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                foreach (var model in models)
                {
                    if (model.OrgBioSettingId == 0)
                    {
                        model.ActionType = "ADD";
                        model.CreatedDate = DateTime.UtcNow;
                        model.CreatedBy = user.UserId;
                    }
                    else
                    {
                        model.ActionType = "UPDATE";
                        model.UpdatedDate = DateTime.UtcNow;
                        model.UpdatedBy = user.UserId;
                    }
                }

                var success = _orgBioSettingsService.SaveOrgBioSettings(models);
                if (success)
                {
                    return Ok();
                }
                else
                {
                    ModelState.AddModelError("", "Invalid data.");
                    return BadRequest(ModelState);
                }
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(models)));
                ModelState.AddModelError("", CommonHelper.ExceptionMessage());
                return BadRequest(ModelState);
            }
        }

        [HttpPost]
        [Authorize(Roles = "Coach")]
        [Route("SaveTeamStatistics")]
        public async Task<IHttpActionResult> SaveTeamStatistics(List<OrgStatTypes_Update> models)
        {
            if (!ModelState.IsValid)
            {
                return BadRequest(ModelState);
            }
            try
            {
                var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                foreach (var model in models)
                {
                    if (model.OrgStatTypeId == 0)
                    {
                        model.ActionType = "ADD";
                        model.CreatedDate = DateTime.UtcNow;
                        model.CreatedBy = user.UserId;
                    }
                    else
                    {
                        model.ActionType = "UPDATE";
                        model.UpdatedDate = DateTime.UtcNow;
                        model.UpdatedBy = user.UserId;
                    }
                }

                var success = _orgBioSettingsService.SaveTeamStatistics(models);
                if (success)
                {
                    return Ok();
                }
                else
                {
                    ModelState.AddModelError("", "Invalid data.");
                    return BadRequest(ModelState);
                }
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(models)));
                ModelState.AddModelError("", CommonHelper.ExceptionMessage());
                return BadRequest(ModelState);
            }
        }

        [HttpPost]
        [Route("ApplyPlayingCategory")]
        public async Task<IHttpActionResult> ApplyPlayingCategory(ApplyPlayingCategoryAPIModel model)
        {
            if (!ModelState.IsValid)
            {
                return BadRequest(ModelState);
            }
            try
            {
                var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                var msgType = string.Empty;
                var msgText = string.Empty;
                _orgBioSettingsService.ApplyPlayingCategory(model.OrganizationId ?? 0, model.PlayingCategoryId ?? 0, model.Apply, user.UserId, ref msgType, ref msgText);
                if (msgType == "OK")
                {
                    return Ok();
                }
                else
                {
                    ModelState.AddModelError("", msgText);
                    return BadRequest(ModelState);
                }

            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(model)));
                ModelState.AddModelError("", CommonHelper.ExceptionMessage());
                return BadRequest(ModelState);
            }
        }

        [HttpDelete]
        [Route("DelPlayingCategory/{id}")]
        public async Task<IHttpActionResult> DelPlayingCategory(int id)
        {
            var catId = 0;
            if (!int.TryParse(id.ToString(), out catId))
            {
                ModelState.AddModelError("", "Invalid data");
                return BadRequest(ModelState);
            }

            if (catId != 0)
            {
                var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                var data = new PlayingCategoryModel
                {
                    PlayingCategoryId = catId,
                    ActionType = "DELETE",
                    DeletedBy = user.UserId,
                    DeletedDate = DateTime.UtcNow
                };

                _organizationInfoService.SavePlayingCategory(ref data);
                if (data.MsgType == "OK")
                {
                    return Ok();
                }
                ModelState.AddModelError("", data.MsgText);
                return BadRequest(ModelState);
            }

            ModelState.AddModelError("", "Invalid data");
            return BadRequest(ModelState);
        }

        [HttpPost]
        [Authorize(Roles = "Coach")]
        [Route("SaveAllTeamSettings")]
        public async Task<IHttpActionResult> SaveAllTeamSettings(OrgTeamSettingsModel_Update model)
        {
            var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);

            //Save Biometric settings
            foreach (var bioSetting in model.BioSettings)
            {
                if (bioSetting.OrgBioSettingId == 0)
                {
                    bioSetting.ActionType = "ADD";
                    bioSetting.CreatedDate = DateTime.UtcNow;
                    bioSetting.CreatedBy = user.UserId;
                }
                else
                {
                    bioSetting.ActionType = "UPDATE";
                    bioSetting.UpdatedDate = DateTime.UtcNow;
                    bioSetting.UpdatedBy = user.UserId;
                }
            }

            var success = _orgBioSettingsService.SaveOrgBioSettings(model.BioSettings);
            if (!success)
            {
                ModelState.AddModelError("", "Error occurred while saving Biometric settings.");
                return BadRequest(ModelState);
            }

            // Save Team Statistics
            foreach (var teamStatistic in model.TeamStatistics)
            {
                if (teamStatistic.OrgStatTypeId == 0)
                {
                    teamStatistic.ActionType = "ADD";
                    teamStatistic.CreatedDate = DateTime.UtcNow;
                    teamStatistic.CreatedBy = user.UserId;
                }
                else
                {
                    teamStatistic.ActionType = "UPDATE";
                    teamStatistic.UpdatedDate = DateTime.UtcNow;
                    teamStatistic.UpdatedBy = user.UserId;
                }
            }

            success = _orgBioSettingsService.SaveTeamStatistics(model.TeamStatistics);
            if (!success)
            {
                ModelState.AddModelError("", "Error occurred while saving Team Statistics.");
                return BadRequest(ModelState);
            }

            //if (!model.ApplyTeamSettings) return Ok();
            var msgType = string.Empty;
            var msgText = string.Empty;
            _orgBioSettingsService.ApplyPlayingCategory(model.BioSettings[0].OrganizationId ?? 0, model.BioSettings[0].PlayingCategoryId ?? 0, model.ApplyTeamSettings, user.UserId, ref msgType, ref msgText);
            if (msgType == "OK")
            {
                return Ok();
            }
            ModelState.AddModelError("", msgText);
            return BadRequest(ModelState);
        }
        #endregion

        #region Sponsor

        [HttpGet]
        [Authorize(Roles = "Coach")]
        [Route("GetOrgSponsors/{orgId}")]
        public async Task<IHttpActionResult> GetOrgSponsors(int orgId)
        {
            var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var sponsers = _orgBioSettingsService.GetOrgSponsers(orgId, user.UserId, 1, 0, 20, 1);

            var result = sponsers.Select(x => new OrgSponsorModel()
            {
                Email = x.Email,
                OrganizationId = x.OrganizationId,
                SeasonTeamId = x.SeasonTeamId,
                SeasonTeamName = x.SeasonTeamName,
                PhoneNumber = x.PhoneNumber,
                SponsorAddress = x.Address,
                SponsorId = x.OrgSponsorId,
                SponsorName = x.SponsorName,
                ContactPerson = x.ContactPerson,
                Amount = x.FundAmount
            }).ToList();
            return Ok(result);
        }

        [HttpDelete]
        [Authorize(Roles = "Coach")]
        [Route("DelSponsor/{id}")]
        public async Task<IHttpActionResult> DelSponsor(int id)
        {
            var sponsorId = 0;
            if (id == null || !int.TryParse(id.ToString(), out sponsorId))
            {
                ModelState.AddModelError("", "Invalid data");
                return BadRequest(ModelState);
            }

            if (sponsorId != 0)
            {
                var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                var data = new OrgSponsorUpdateInput();
                data.OrgSponsorId = sponsorId;
                data.ActionType = "DELETE";
                data.DeletedBy = user.UserId;
                data.DeletedDate = DateTime.UtcNow;

                _organizationInfoService.OrganizationSponsorUpdate(ref data);
                if (data.MsgType == "OK")
                {
                    // send notification to coaches that Sponsor has been deleted.
                    var sponsor = _orgBioSettingsService.GetOrgSponsers(0, 0, 1, 1, 20, 1, sponsorId).FirstOrDefault();
                    if (sponsor != null)
                    {
                        _notificationViewModelService.SendSponsorDeletedNotif(sponsor, user);
                    }
                    return Ok();
                }
                else
                {
                    ModelState.AddModelError("", data.MsgText);
                    return BadRequest(ModelState);
                }
            }

            ModelState.AddModelError("", "Invalid data");
            return BadRequest(ModelState);
        }
        #endregion

        #region Notification

        [HttpGet]
        [Authorize(Roles = "Coach")]
        [Route("GetNotifSettings/{orgId}")]
        public async Task<IHttpActionResult> GetNotifSettings(int orgId)
        {
            var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var settings = _orgBioSettingsService.GetNotifSettings(orgId, user.UserId);
            return Ok(settings);
        }

        [HttpPost]
        [Authorize(Roles = "Coach")]
        [Route("SaveNotifSettings")]
        public async Task<IHttpActionResult> SaveNotifSettings(OrgNotificationSettingsAPIModel_Update model)
        {
            if (!ModelState.IsValid)
            {
                return BadRequest(ModelState);
            }
            try
            {
                var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                var settingXml = UtilityHelpers.Serialize<List<NotifSettings>>(model.NotificationSettings);

                var msgType = string.Empty;
                var msgText = string.Empty;
                _orgBioSettingsService.SaveNotifSettings(model.OrganizationId, user.UserId, settingXml, ref msgType, ref msgText);
                if (msgType == "OK")
                {
                    return Ok(msgText);
                }
                return BadRequest(msgText);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(model)));
                ModelState.AddModelError("", CommonHelper.ExceptionMessage());
                return BadRequest(ModelState);
            }
        }
        #endregion

        #region Player Eligibility

        [HttpGet]
        [Authorize(Roles = "Coach")]
        [Route("GetOrgEligibilitySettings/{orgId}")]
        public async Task<HttpResponseMessage> GetOrgEligibilitySettings(int orgId)
        {
            try
            {
                var userId = 0;
                var result = new PlayerEligibilityAPIModel();

                var eligiblity = _orgBioSettingsService.GetOrgEligibilitySettings(orgId, userId);
                result.OrgEligibilities = eligiblity.Select(x => new OrgEligibilityAPIModel()
                {
                    EligibilityCriteriaId = x.EligibilityCriteriaId,
                    EligibleCriteriaName = x.EligibleCriteriaName,
                    IsActive = x.IsActive,
                    OrgPlayerEligibilitySettingsId = x.OrgPlayerEligibilitySettingsId
                }).ToList();

                var trackerViews = _orgBioSettingsService.GetOrgTrackerViewSettings(orgId, userId);
                result.OrgTrackerViews = trackerViews.Select(x => new TrackerViewAPIModel()
                {
                    IsActive = x.IsActive,
                    OrgPlayerTrackerViewSettingsId = x.OrgPlayerTrackerViewSettingsId,
                    PlayerTrackerViewId = x.PlayerTrackerViewId,
                    ViewName = x.ViewName
                }).ToList();

                var outputModel = new CommonResponseModel();
                outputModel.Data = result;
                outputModel.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Success" } };
                return Request.CreateResponse(HttpStatusCode.OK, outputModel);

            }
            catch (Exception ex)
            {

                ErrorSignal.FromCurrentContext().Raise(ex);
                var exceptionResult = new CommonResponseModel();
                exceptionResult.IsError = true;
                exceptionResult.Message = new List<KeyValue> { new KeyValue() { Key = "InnerException", Value = CommonHelper.ExceptionMessage() } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, exceptionResult);

            }
        }

        [HttpPost]
        [Authorize(Roles = "Coach")]
        [Route("SaveOrgEligibilitySettings")]
        public async Task<IHttpActionResult> SaveOrgEligibilitySettings(PlayerEligibilityAPIModel model)
        {
            if (!ModelState.IsValid)
            {
                return BadRequest(ModelState);
            }
            try
            {
                var userTask = _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                var dataToSave = model;
                var eligiblesModel = new Eligibles();
                eligiblesModel.Eligible = model.OrgEligibilities.Select(x => new Eligible()
                {
                    EligibleId = x.EligibilityCriteriaId,
                    IsActive = x.IsActive
                }).ToList();
                string eligibilityXml = UtilityHelpers.Serialize<Eligibles>(eligiblesModel);

                var trackerModel = new Trackers();
                trackerModel.Tracker = model.OrgTrackerViews.Select(x => new Tracker()
                {
                    PlayerTrackerViewId = x.PlayerTrackerViewId,
                    IsActive = x.IsActive
                }).ToList();

                string trackerXml = UtilityHelpers.Serialize<Trackers>(trackerModel);
                var user = await userTask;
                _orgBioSettingsService.SaveOrgEligibility(eligibilityXml, model.OrganizationId, user.UserId, DateTime.UtcNow);
                _orgBioSettingsService.SaveOrgTrackerView(trackerXml, model.OrganizationId, user.UserId, DateTime.UtcNow);
                return Ok();
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(model)));
                ModelState.AddModelError("", CommonHelper.ExceptionMessage());
                return BadRequest(ModelState);
            }

        }
        #endregion

        #region Tournament And Games

        [HttpGet]
        [Authorize(Roles = "Coach")]
        [Route("GetTournamentSettings/{orgId}/{sportsId}")]
        public TournamentSettingsAPIModel GetTournamentSettings(int orgId, int sportsId)
        {
            var data = _orgBioSettingsService.GetTournamentSetings(orgId, sportsId);

            var result = new TournamentSettingsAPIModel();
            result.TournamentsAPIModels = data.TournamentSettingsEntModels.Select(x => new TournamentsAPIModel()
            {
                FinalDayGameNumber = x.FinalDayGameNumber,
                IsActive = x.IsActive,
                MaxGameNumber = x.MaxGameNumber,
                MaxRosterSize = x.MaxRosterSize,
                MinRosterSize = x.MinRosterSize,
                OrganizationId = orgId,
                PlayingCategoryId = x.PlayingCategoryId,
                PlayingCategoryName = x.PlayingCategoryName,
                TournamentName = x.TournamentName,
                TournamentSettingsId = x.TournamentSettingsId
            }).ToList();
            foreach (var item in result.TournamentsAPIModels)
            {
                var tourneySettingsId = item.TournamentSettingsId;
                item.TournamentPlayerSettingsAPIModels = data.TournamentPlayerSettingsEntModels.Where(x => x.TournamentSettingsId == tourneySettingsId).Select(x => new TournamentPlayerSettingsAPIModel()
                {
                    IsActive = x.IsActive,
                    PlayerNumber = x.PlayerNumber,
                    PositionId = x.PositionId,
                    PositionName = x.PositionName,
                    ShortName = x.ShortName,
                    PositionColor = x.PositionColor,
                    TournamentSettingsId = x.TournamentSettingsId
                }).ToList();
            }

            result.GameRosterApprovals = _orgBioSettingsService.GetRosterApprovalPersons(orgId).ToList();

            return result;
        }

        [HttpPost]
        [Authorize(Roles = "Coach")]
        [Route("SaveTournamentSettings")]
        public async Task<IHttpActionResult> SaveTournamentSettings(TournamentSettingsAPIModel_Update model)
        {
            if (!ModelState.IsValid)
            {
                return BadRequest(ModelState);
            }
            try
            {
                var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);

                var positionXml = UtilityHelpers.Serialize<PlayerSetting>(model.TournamentPlayerSettingsAPIModels);

                var tournamentGameSettings = new TournamentComboSettingsEntModel_Update()
                {
                    ActionType = model.TournamentSettingsId == 0 ? "ADD" : "UPDATE",
                    FinalDayGameNumber = model.FinalDayGameNumber ?? 0,
                    IsActive = model.IsActive,
                    MaxGameNumber = model.MaxGameNumber ?? 0,
                    MaxRosterSize = model.MaxRosterSize,
                    MinRosterSize = model.MinRosterSize ?? 0,
                    OrganizationId = model.OrganizationId,
                    PlayingCategoryId = model.PlayingCategoryId ?? 0,
                    PositionXML = positionXml,
                    TournamentName = model.TournamentName,
                    TournamentSettingsId = model.TournamentSettingsId ?? 0,
                    UserId = user.UserId
                };
                _orgBioSettingsService.SaveTournamentSettings(tournamentGameSettings);
                return Ok();
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(model)));
                ModelState.AddModelError("", CommonHelper.ExceptionMessage());
                return BadRequest(ModelState); ;
            }
        }


        [HttpPost]
        [Authorize(Roles = "Coach")]
        [Route("SaveRosterApprovals")]
        public async Task<IHttpActionResult> SaveRosterApprovals(GameRosterApprovalAPIModel_Update model)
        {
            if (!ModelState.IsValid)
            {
                return BadRequest(ModelState);
            }
            try
            {
                var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                var approvalXml = UtilityHelpers.Serialize<List<GameRosterApproval>>(model.GameRosterApprovals);

                var msgType = string.Empty;
                var msgText = string.Empty;
                _orgBioSettingsService.SaveRosterApprovals(model.OrganizationId, user.UserId, approvalXml, ref msgType, ref msgText);
                if (msgType == "OK")
                {
                    return Ok(msgText);
                }
                return BadRequest(msgText);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(model)));
                ModelState.AddModelError("", CommonHelper.ExceptionMessage());
                return BadRequest(ModelState); ;
            }
        }
        #endregion

        #region Organization

        [HttpGet]
        [Authorize(Roles = "Coach")]
        [Route("GetOrgManagementSettings/{orgId}")]
        public async Task<IHttpActionResult> GetOrgManagementSettings(int orgId)
        {
            var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var msgType = string.Empty;
            var msgText = string.Empty;
            var managementSettings = _orgBioSettingsService.GetOrgManagementSettings(orgId, user.UserId);

            if (managementSettings.MaxTeamCoaching != null)
            {
                return Ok(managementSettings);
            }

            return BadRequest("User does not have sufficient permission for this action.");

        }

        [HttpPost]
        [Authorize(Roles = "Coach")]
        [Route("SaveOrgManagementSettings")]
        public async Task<IHttpActionResult> SaveOrgManagementSettings(OrgManagementSettingsAPIModel_Update model)
        {
            if (!ModelState.IsValid)
            {
                return BadRequest(ModelState);
            }
            try
            {
                var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                var msgType = string.Empty;
                var msgText = string.Empty;
                _orgBioSettingsService.SaveOrgManagementSettings(model.OrganizationId, user.UserId, model.MaxTeamCoaching ?? 1, DateTime.UtcNow, ref msgType, ref msgText);
                if (msgType == "OK")
                {
                    return Ok(msgText);
                }
                return BadRequest(msgText);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(model)));
                ModelState.AddModelError("", CommonHelper.ExceptionMessage());
                return BadRequest(ModelState);
            }
        }



        [HttpPost]
        [Authorize(Roles = "Coach")]
        [Route("OrgEvaluationScoreSettings")]
        public async Task<IHttpActionResult> OrgEvaluationScoreSettings(OrgEvaluationScoreSettingsUpdate model)
        {
            if (model == null)
                return BadRequest();
            if (!ModelState.IsValid)
            {
                return BadRequest(ModelState);
            }
            var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var msgType = string.Empty;
            var msgText = string.Empty;
            _orgBioSettingsService.OrgEvaluationScoreSettingsUpdate(model, user.UserId, ref msgType, ref msgText);

            if (msgType != "OK")
            {
                ModelState.AddModelError("", msgText);
                return BadRequest(ModelState);
            }
            return Ok();
        }

        [HttpGet]
        [Authorize(Roles = "Coach,Player")]
        [Route("GetOrgEvaluationScoreSettings/{orgId}")]
        public async Task<IHttpActionResult> GetOrgEvaluationScoreSettings(int? orgId)
        {
            var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var data = _orgBioSettingsService.OrgEvaluationScoreSettingGet(orgId, user.UserId);
            return Ok(data);
        }

        [HttpGet]
      	[Authorize(Roles = "Player,Parent")]
        [Route("GetPlayerEvaluationScoreSettings/{eventMetaId}/{userId?}")]
        public async Task<IHttpActionResult> GetPlayerEvaluationScoreSettings(int? eventMetaId, int userId = 0)
        {
            var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var _userId = user.UserId;
            if (userId != null && userId > 0)
            {
                _userId = userId;
            }
            var eventDetail = _taskService.GetEventDetailById(eventMetaId ?? 0, _userId, 0, "UTC", false);
            var data = new object();
            if (eventDetail != null)
            {
                data = _orgBioSettingsService.OrgEvaluationScoreSettingGet(eventDetail.OwnerOrganizationId, _userId);
            }
            return Ok(data);
        }
        #endregion
    }
}

