using Elmah;
using Newtonsoft.Json;
using PPN.API.Helper;
using PPN.API.Models;
using PPN.API.ViewModel;
using PPN.API.ViewModelService;
using PPN.Entities.Core;
using PPN.Entities.Models.User;
using PPN.Entities.StoredProcedures.Models.Org;
using PPN.Service.User;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Threading;
using System.Threading.Tasks;
using System.Web.Http;
using PPN.Entities.StoredProcedures.Models.User;
using PPN.Entities.StoredProcedures.Models;
using System.Web.Configuration;


namespace PPN.API.Controllers
{
    [Authorize(Roles = "Player,Parent,Coach")]
    [RoutePrefix("api/PlayerSettings")]
    public class PlayerSettingsController : ApiController
    {
        private CustomUserManager UserManager;
        private readonly IPlayerSettingsService _playerSettingsService;
        private readonly IPlayerSettingViewModelService _playerSettingViewModelService;
        private readonly IPlayerDraftService _playerDraftService;

        public PlayerSettingsController(IPlayerSettingsService playerSettingsService, IPlayerSettingViewModelService playerSettingViewModelService, IPlayerDraftService playerDraftService)
        {
            UserManager = Startup.UserManagerFactory();
            _playerSettingsService = playerSettingsService;
            _playerSettingViewModelService = playerSettingViewModelService;
            _playerDraftService = playerDraftService;
        }
        #region Player Settings

        [HttpGet]
        [Route("GetPlayerBioSettings/{sportsId}")]
        public async Task<IHttpActionResult> GetPlayerBioSettings(int sportsId)
        {
            var user = await UserManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var msgType = string.Empty;
            var msgText = string.Empty;
            var model = _playerSettingsService.GetPlayerBioSettings(user.UserId, sportsId, ref msgType, ref msgText);
            if (msgType == "OK")
            {
                var result = (from o in model.PlayerBioSettings
                              from m in model.BioMeasurementModel.Where(m => m.BioCategoryId == o.SubBioCategoryId).DefaultIfEmpty()
                              select new PlayerBioSettingsAPIModel()
                              {
                                  IsActive = o.IsActive,
                                  MeasurementUnitId = o.MeasurementUnitId,
                                  MeasurementUnitName = o.MeasurementUnitName ?? string.Empty,
                                  MeasurementUnits = m == null ? new List<MySelectModel>() : m.MeasurementUnits,
                                  PlayerBioSettingId = o.PlayerBioSettingId,
                                  ParentCategoryId = o.ParentCategoryId,
                                  ParentCategoryName = o.ParentCategoryName ?? string.Empty,
                                  SportsId = o.SportsId,
                                  SubBioCategoryId = o.SubBioCategoryId,
                                  SubCategoryName = o.SubCategoryName,
                                  TargetMeasure = o.TargetMeasure,

                              }).ToList();
                return Ok(result);
            }
            return BadRequest(msgText);
        }

        [HttpPost]
        [Route("SavePlayerBioSettings")]
        public async Task<IHttpActionResult> SavePlayerBioSettings(List<PlayerBioSettings> model)
        {
            if (!ModelState.IsValid)
            {
                return BadRequest(ModelState);
            }
            try
            {
                var user = await UserManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                var settingXml = UtilityHelpers.Serialize<List<PlayerBioSettings>>(model);
                var msgType = string.Empty;
                var msgText = string.Empty;
                _playerSettingsService.SavePlayerBioSettings(user.UserId, settingXml, DateTime.UtcNow, ref msgType, ref msgText);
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

        [HttpGet]
        [Route("GetPlayerStatistics/{orgId}/{sportsId}")]
        public async Task<IHttpActionResult> GetPlayerStatistics(int orgId, int sportsId)
        {
            try
            {
                var user = await UserManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                var msgType = string.Empty;
                var msgText = string.Empty;
                var isOverridden = false;// _playerSettingsService.CheckIfPlayingCatIsOverridden(playingCatId, user.UserId, ref msgType, ref msgText);
                if (msgType == string.Empty)
                {
                    if (isOverridden)
                    {
                        return Ok("Settings applied from Playing-Category: " + msgText);
                    }
                    else
                    {
                        var resultJson = "";
                        _playerSettingsService.GetPlayerStatistics(ref resultJson, orgId, sportsId, user.UserId);
                        var jsonObj = JsonConvert.DeserializeObject(resultJson);
                        return Ok(jsonObj);
                    }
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
                ModelState.AddModelError("", CommonHelper.ExceptionMessage());
                return BadRequest(ModelState);
            }
        }

        [HttpPost]
        [Route("SavePlayerStatistics")]
        public async Task<IHttpActionResult> SavePlayerStatistics(List<PlayerStatTypes_Update> models)
        {
            if (!ModelState.IsValid)
            {
                return BadRequest(ModelState);
            }
            try
            {
                var user = await UserManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                foreach (var model in models)
                {
                    if (model.PlayerStatTypeId == 0)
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

                var success = _playerSettingsService.SavePlayerStatistics(models);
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

        [HttpGet]
        [Route("GetMyOrganizations")]
        public async Task<IHttpActionResult> GetMyOrganizations()
        {
            var user = await UserManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var result = _playerSettingsService.GetAllowedOrganizations(user.UserId);
            return Ok(result);
        }


        [HttpGet]
        [Route("GetGoalDetails/{id}")]
        public async Task<IHttpActionResult> GoalDetails(int id)
        {
            var data = _playerSettingViewModelService.GetGoalDetails(id);

            var outputModel = new CommonResponseModel();
            outputModel.Message = new List<KeyValue>();
            //if (data == null)
            //{
            //    outputModel.IsError = true;
            //    outputModel.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Record doesn't exist or you do not have sufficient permission to view it." } };
            //}
            outputModel.Data = data;
            return Ok(outputModel);
        }

        [HttpGet]
        [Route("GetGoals")]
        public async Task<HttpResponseMessage> GetGoals([FromUri] int? PlayerGoalId, [FromUri] int? Page, [FromUri] int? PageSize, [FromUri] int? UserId = 0)
        {
            var model = new GoalPaginationInputModel()
            {
                PlayerGoalId = PlayerGoalId ?? 0,
                PageNumber = Page ?? 1,
                PageSize = PageSize ?? 10
            };

            var outputModel = new CommonResponseModel();
            outputModel.Data = _playerSettingViewModelService.GetGoals(model, UserId);
            outputModel.Message = new List<KeyValue>();
            return Request.CreateResponse(HttpStatusCode.OK, outputModel);
        }

        [HttpPost]
        [Route("GoalUpdate")]
        public async Task<HttpResponseMessage> GoalUpdate(GoalViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var results = _playerSettingViewModelService.SaveGoal(model);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);

        }

        [HttpDelete]
        [Route("GoalDelete/{id}")]
        public async Task<HttpResponseMessage> GoalDelete(int id)
        {
            var results = _playerSettingViewModelService.GoalDelete(id);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        [HttpPost]
        [Route("GoalMeasurementUpdate")]
        public async Task<HttpResponseMessage> GoalMeasurementUpdate(GoalMeasurementViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var results = _playerSettingViewModelService.SaveGoalMeasurement(model);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);

        }


        [HttpDelete]
        [Route("GoalMeasurementDelete/{id}")]
        public async Task<HttpResponseMessage> GoalMeasurementDelete(int id)
        {
            var results = _playerSettingViewModelService.GoalMeasurementDelete(id);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        [HttpGet]
        [Route("GoalMeasurementGet")]
        public async Task<HttpResponseMessage> GoalMeasurementGet([FromUri] int? PlayerGoalId, [FromUri] int? Page, [FromUri] int? PageSize)
        {
            var outputModel = new CommonResponseModel();
            if (PlayerGoalId == null || PlayerGoalId == 0)
            {
                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Goal Id is required" } };

                return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
            }

            var model = new GoalMeasurementPaginationInputModel()
            {
                PlayerGoalId = PlayerGoalId ?? 0,
                PageNumber = Page ?? 1,
                PageSize = PageSize ?? 10
            };

            outputModel.Data = _playerSettingViewModelService.GetGoalMeasurements(model);
            outputModel.Message = new List<KeyValue>();
            return Request.CreateResponse(HttpStatusCode.OK, outputModel);
        }

        [HttpPost]
        [Route("SaveBhag")]
        public async Task<HttpResponseMessage> SaveBhag(BhagViewModel model)
        {
            var outputModel = new CommonResponseModel();
            var user = await UserManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var userId = user.UserId;

            if (model.UserId.HasValue && model.UserId > 0)
            {
                userId = model.UserId ?? 0;
            }

            model.UserId = userId;
            model.RequestingUserId = user.UserId;
            if (!ModelState.IsValid)
            {
                outputModel.IsError = true;
                outputModel.Message = CommonHelper.GetModelStateError(ModelState);
                return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
                // return BadRequest();
            }
            _playerSettingViewModelService.SaveBhag(model);
            // if (!results.IsError)
            return Request.CreateResponse(HttpStatusCode.OK);
            // return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }
        [HttpGet]
        [Route("GetBhagRecord")]
        public async Task<HttpResponseMessage> GetBhagRecord([FromUri] int? userId = 0)
        {
            var user = await UserManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);

            var _userId = user.UserId;
            if (userId > 0)
                _userId = userId ?? 0;

            var query = _playerSettingViewModelService.GetBhagRecord(_userId);

            var outputModel = new CommonResponseModel();
            outputModel.Message = new List<KeyValue>();
            outputModel.Data = query;
            if (outputModel.Data == null)
            {
                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Record doesn't exist or you do not have sufficient permission to view it." } };
            }
            return Request.CreateResponse(HttpStatusCode.OK, outputModel);
            //return Ok(outputModel);

        }
        [HttpDelete]
        [Route("DeleteBhag/{bhagId}")]
        public async Task<HttpResponseMessage> DeleteBhag(int bhagId)
        {
            var outputModel = new CommonResponseModel();
            var user = await UserManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            if (!ModelState.IsValid)
            {
                outputModel.IsError = true;
                outputModel.Message = CommonHelper.GetModelStateError(ModelState);
                return Request.CreateResponse(HttpStatusCode.OK, outputModel.Message);
            }
            _playerSettingViewModelService.DeleteBhag(bhagId, user.UserId);
            return Request.CreateResponse(HttpStatusCode.OK, outputModel);
        }
        [HttpGet]
        [Route("GetBhagList")]
        public async Task<HttpResponseMessage> GetBhagList([FromUri] GeneralGridParamModel param)
        {
            var user = await UserManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var query = _playerSettingViewModelService.GetBhagViewModelList(user.UserId, param.Page ?? 1, param.PageSize ?? 10, param.Direction, param.Field, param.SearchText ?? string.Empty);

            var outputModel = new CommonResponseModel();
            outputModel.Message = new List<KeyValue>();
            outputModel.Data = query;
            if (outputModel.Data == null)
            {
                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Record doesn't exist or you do not have sufficient permission to view it." } };
                //  return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
            }
            return Request.CreateResponse(HttpStatusCode.OK, outputModel);
            //return Ok(outputModel);

        }

        [HttpPost]
        [Route("SaveBhagMilestones")]
        public async Task<HttpResponseMessage> SaveBhagMilestones(BhagMilestoneViewModel model)
        {
            var outputModel = new CommonResponseModel();
            var user = await UserManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);

            var userId = user.UserId;
            if (model.UserId.HasValue && model.UserId > 0)
            {
                userId = model.UserId ?? 0;
            }
            model.UserId = userId;
            model.RequestingUserId = user.UserId;
            if (!ModelState.IsValid)
            {
                outputModel.IsError = true;
                outputModel.Message = CommonHelper.GetModelStateError(ModelState);
                return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
                // return BadRequest();
            }
            _playerSettingViewModelService.SaveBhagMilestones(model);
            // if (!results.IsError)
            return Request.CreateResponse(HttpStatusCode.OK);
            // return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }
        [HttpDelete]
        [Route("DeleteBhagMilestone/{bhagId}/{bhagMilestoneId}")]
        public async Task<HttpResponseMessage> DeleteBhagMilestone(int bhagId, int bhagMilestoneId)
        {
            var outputModel = new CommonResponseModel();
            var user = await UserManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            if (!ModelState.IsValid)
            {
                outputModel.IsError = true;
                outputModel.Message = CommonHelper.GetModelStateError(ModelState);
                return Request.CreateResponse(HttpStatusCode.OK, outputModel.Message);
            }
            _playerSettingViewModelService.DeleteBhagMilestone(bhagId, bhagMilestoneId);
            return Request.CreateResponse(HttpStatusCode.OK, outputModel);

        }

        [HttpGet]
        [Route("GetBhagMilestone/{bhagId}")]
        public async Task<HttpResponseMessage> GetBhagMilestone(int bhagId)
        {
            var user = await UserManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var query = _playerSettingViewModelService.GetBhagMilestone(user.UserId, bhagId);

            var outputModel = new CommonResponseModel();
            outputModel.Message = new List<KeyValue>();
            outputModel.Data = query;
            if (outputModel.Data == null)
            {
                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Record doesn't exist or you do not have sufficient permission to view it." } };
            }
            return Request.CreateResponse(HttpStatusCode.OK, outputModel);
            //return Ok(outputModel);

        }
        #region Player BiometricInformation and  Kpm



        [HttpGet]
        [Route("GetBiometricsKpm/{kpmCategoryId}/{userId}/{kpmYear}")]
        public async Task<HttpResponseMessage> GetBiometricsKpm(int kpmCategoryId, int userId = 0, int kpmYear = 0)
        {
            var user = await UserManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);

            if (userId == 0)
                userId = user.UserId;
            if (kpmYear == 0)
                kpmYear = DateTime.UtcNow.Year;


            var query = _playerSettingViewModelService.GetBhagMilestone(user.UserId, 1);

            var outputModel = new CommonResponseModel();
            outputModel.Message = new List<KeyValue>();
            outputModel.Data = query;
            if (outputModel.Data == null)
            {
                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Record doesn't exist or you do not have sufficient permission to view it." } };
            }
            return Request.CreateResponse(HttpStatusCode.OK, outputModel);
            //return Ok(outputModel);

        }


        [HttpPost]
        [Route("SaveBiometricInformation")]
        public async Task<HttpResponseMessage> SaveBiometricInformation(BioMeasurementViewModel model)
        {
            var outputModel = new CommonResponseModel();
            var user = await UserManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var userId = user.UserId;
            if (model.UserId.HasValue && model.UserId > 0)
            {
                userId = model.UserId ?? 0;
            }
            model.UserId = userId;
            model.RequestingUserId = user.UserId;
            outputModel.IsError = false;
            if (!ModelState.IsValid)
            {
                outputModel.IsError = true;
                outputModel.Message = CommonHelper.GetModelStateError(ModelState);
                return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
            }
            _playerSettingViewModelService.SaveBiometricInformation(model, true);
            return Request.CreateResponse(HttpStatusCode.OK, outputModel);
        }
        [HttpDelete]
        [Route("DeleteBiometricInformation/{bioMeasurementId}/{userId?}")]
        public async Task<HttpResponseMessage> DeleteBiometricInformation(int bioMeasurementId, int? userId = 0)
        {
            var outputModel = new CommonResponseModel();
            var user = await UserManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var _userId = user.UserId;
            if (userId > 0)
            {
                _userId = userId ?? 0;
            }

            if (!ModelState.IsValid)
            {
                outputModel.IsError = true;
                outputModel.Message = CommonHelper.GetModelStateError(ModelState);
                return Request.CreateResponse(HttpStatusCode.OK, outputModel.Message);
            }
            _playerSettingViewModelService.DeleteBiometricInformation(bioMeasurementId, _userId);
            return Request.CreateResponse(HttpStatusCode.OK, outputModel);
        }
        [HttpGet]
        [Route("GetBiometricInformationList")]
        public async Task<HttpResponseMessage> GetBiometricInformationList([FromUri] GeneralGridParamModel param)
        {
            var user = await UserManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var userId = user.UserId;
            if (param.UserId.HasValue && param.UserId > 0)
            {
                userId = param.UserId ?? 0;
            }
            var query = _playerSettingViewModelService.GetBiometricInformationList(userId, param.Page ?? 1, param.PageSize ?? 10, param.Direction, param.Field, param.SearchText ?? string.Empty);
            var outputModel = new CommonResponseModel();
            outputModel.Message = new List<KeyValue>();
            outputModel.Data = query;
            if (outputModel.Data == null)
            {
                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Record doesn't exist or you do not have sufficient permission to view it." } };
            }
            return Request.CreateResponse(HttpStatusCode.OK, outputModel);
            //return Ok(outputModel);

        }
        [HttpGet]
        [Route("GetCurrentBiometric")]
        public async Task<HttpResponseMessage> GetCurrentBiometric([FromUri] int UserId = 0)
        {
            var user = await UserManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var _userId = user.UserId;
            if (UserId > 0)
            {
                _userId = UserId;
            }
            var query = _playerSettingViewModelService.GetCurrentBiometric(_userId);
            var outputModel = new CommonResponseModel();
            outputModel.Message = new List<KeyValue>();
            outputModel.Data = query;
            if (outputModel.Data == null)
            {
                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Record doesn't exist or you do not have sufficient permission to view it." } };
            }
            return Request.CreateResponse(HttpStatusCode.OK, outputModel);
        }

        [HttpGet]
        [Route("GetMeasurementListFilterBiometriAttribute/{bioCategoryId}/{year}/{month}/{userId?}")]
        public async Task<HttpResponseMessage> GetMeasurementListFilterBiometriAttribute(int bioCategoryId, int year, int month, int? userId = 0)
        {
            var user = await UserManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var _userId = user.UserId;
            if (userId > 0)
                _userId = userId ?? 0;

            var query = _playerSettingViewModelService.GetMesurementListFilterBiometriAttribute(_userId, bioCategoryId, year, month);
            var outputModel = new CommonResponseModel();
            outputModel.Message = new List<KeyValue>();
            outputModel.Data = query;
            if (outputModel.Data == null)
            {
                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Record doesn't exist or you do not have sufficient permission to view it." } };
            }
            return Request.CreateResponse(HttpStatusCode.OK, outputModel);
        }
        #endregion Player BiometricInformation

        [HttpGet]
        [Route("GetUnifromLookUp/{sportsId}")]
        public async Task<HttpResponseMessage> GetUnifromLookUp(int sportsId)
        {
            var user = await UserManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var query = _playerSettingViewModelService.GetUnifromLookUp(sportsId);
            var outputModel = new CommonResponseModel();
            outputModel.Message = new List<KeyValue>();
            outputModel.Data = query;
            //if (outputModel.Data == null)
            //{
            //    outputModel.IsError = true;
            //    outputModel.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Record doesn't exist or you do not have sufficient permission to view it." } };
            //}
            return Request.CreateResponse(HttpStatusCode.OK, outputModel);
        }

        [HttpGet]
        [Route("GetUserUniform/{sportsId}/{userId?}")]
        public async Task<HttpResponseMessage> GetUserUniform(int sportsId, int? userId = 0)
        {
            var user = await UserManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var _userId = user.UserId;
            if (userId > 0)
            {
                _userId = userId ?? 0;
            }
            var query = _playerSettingViewModelService.GetUserUniform(sportsId, _userId);
            var outputModel = new CommonResponseModel();
            var playerDraft = _playerDraftService.Query(x => x.UserId == _userId && x.SportsId == sportsId).Select().FirstOrDefault();
            if(playerDraft != null)
            {
                outputModel.Message = new List<KeyValue> { new KeyValue() { Key = "JerseyNumber", Value = playerDraft.PreferredJerseyNumber ?? null } };
            }
            outputModel.Data = query;
            //if (outputModel.Data == null)
            //{
            //    outputModel.IsError = true;
            //    outputModel.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Record doesn't exist or you do not have sufficient permission to view it." } };
            //}
            return Request.CreateResponse(HttpStatusCode.OK, outputModel);
        }


        //[HttpPost]
        //[Route("SavePlayerUniformData")]
        //public async Task<HttpResponseMessage> SavePlayerUniformData(List<UserUniformMeasurement> modelsList)
        //{
        //    var result = new CommonResponseModel();
        //    try
        //    {
        //        var user = await UserManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
        //        _playerSettingViewModelService.SavePlayerUniformData(modelsList, user.UserId);

        //        result.IsError = false;
        //        result.Message = new List<KeyValue>();

        //        return Request.CreateResponse(HttpStatusCode.OK, result);

        //    }
        //    catch (Exception e)
        //    {
        //        return Request.CreateResponse(HttpStatusCode.BadRequest, CommonHelper.ExceptionMessage());
        //    }

        //}

        [HttpPost]
        [Route("SavePlayerUniformData")]
        public async Task<HttpResponseMessage> SavePlayerUniformData(UserUniformMeasurmentSaveMode model)
        {
            var result = new CommonResponseModel();
            try
            {
                var user = await UserManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                var userId = user.UserId;
                if (model.UserId.HasValue && model.UserId > 0)
                {
                    userId = model.UserId ?? 0;
                }
                _playerSettingViewModelService.SavePlayerUniformData(model.modelsList, userId, model.SportsId, model.JerseyNumber);
                result.IsError = false;
                result.Message = new List<KeyValue>();
                return Request.CreateResponse(HttpStatusCode.OK, result);
            }
            catch (Exception e)
            {
                return Request.CreateResponse(HttpStatusCode.BadRequest, CommonHelper.ExceptionMessage());
            }

        }



        [HttpGet]
        [Route("GetBioCatagoryList")]
        public async Task<HttpResponseMessage> GetBioCatagoryList()
        {
            var user = await UserManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var query = _playerSettingViewModelService.GetBioCatagoryList();
            var outputModel = new CommonResponseModel();
            outputModel.Message = new List<KeyValue>();
            outputModel.Data = query;
            if (outputModel.Data == null)
            {
                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Record doesn't exist or you do not have sufficient permission to view it." } };
            }
            return Request.CreateResponse(HttpStatusCode.OK, outputModel);
        }

    }


}
