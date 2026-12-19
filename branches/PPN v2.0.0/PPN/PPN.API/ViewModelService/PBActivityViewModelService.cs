using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using Microsoft.AspNet.Identity;
using PPN.API.Helper;
using PPN.API.ViewModel;
using PPN.Entities.StoredProcedures.Models;
using PPN.Entities.StoredProcedures.Models.ProgramBuilder;
using PPN.Service.Lookups;
using PPN.Service.ProgramBuilder;
using PPN.Service.Sports;
using PPN.Service.User;

namespace PPN.API.ViewModelService
{
    public interface IPbActivityViewModelService
    {
        List<MySelectModelWithLookup> GetBodyParts();
        ActivityLookupViewModel GetActivityPageLookups();
        List<MySelectModel> GetActivityTypes(int templateCategoryId);
        List<MySelectModel> GetActivityCategory(int activityTypeId);
        List<MySelectModel> GetActivityCategory(int activityTypeId, int? sportsId);
        List<MySelectModel> GetActivityCategory(int templateCategoryId, int activityTypeId, int? sportsId);
        List<MySelectModel> GetMeasurementUnits(int measurementTypeId);
        List<MySelectModel> GetActivityClassification(int activityTypeId, int? sportsId);
        List<MySelectModel> GetActivitySubTypes(int activityTypeId, int? sportsId);
        // List<MySelectModel> GetActivityGroups(int? sportsId);
        List<MySelectModel> GetActivityGroups(int? sportsId, int? templateCategoryId);

        ActivityBuilderDetail GetDetails(int id);
        ActivityBuilderDetail ProgramTemplateActivityGetDetails(int pbTemplateActivityId);

        ActivityBuilderMediaModel ActivityBuilderMediaGet(int pbActivityId);
        ActivityBuilderPagination ActivityBuilderSearch(ActivityBuilderSearchInputModel searchModel);

        ActivitySelectPagination GetKPMActivity(KPMActivityInputModel inputModel);


        ActivitySearchPbPagination ActivitySearchPb(ActivitySearchPbInputModel searchModel);
        ActivityLookupPagination GetActivityLookup(ActivityBuilderSearchInputModel searchModel);

        CommonResponseModel ActivityBuilderUpdate(ActivityBuilderViewModel data);
        CommonResponseModel ActivityBuilderDelete(int id);
        List<MySelectModelWithLookup> GetCatagoryList();
        CommonResponseModel ActivityBuilderMedaiUpdate(string xml, string actionType);

        ActivityBuilderMediaDetailModel ActivityBuilderMediaDetail(int id, ref string msgType, ref string msgText, int? userId = 0);
        CommonResponseModel GetActivityReport(ActivityReportFilterParam_Player param);
        CommonResponseModel GetActivityMeasurementTypesDll(int pBActivityId);
        CommonResponseModel GetActivityListByPBTemplateId(int pBTemplateId);
        CommonResponseModel GetActivityDetailsByPBTemplateId(int pBTemplateId);


        CommonResponseModel PlayerDailyActivityLogUpdate(PlayerDailyActivityLogUpdateViewModel model);
        CommonResponseModel PlayerDailyActivityLogGet(PlayerDailyActivityLogGetViewModel model);
        CommonResponseModel PlayerDailyActivityLogDelete(int id, int? userId = 0, int? orgId = 0);
        CommonResponseModel PlayerActivityLogAllowedGet(int orgId);


    }
    public class PbActivityViewModelService : IPbActivityViewModelService
    {
        private readonly IActivitySubTypeService _activitySubTypeService;
        private readonly IActivityClassificationService _activityClassificationService;
        private readonly IPbActivityTypeService _pbActivityTypeService;
        private readonly IPbActivityCategoryService _pbActivityCategoryService;
        private readonly IMeasurementTypeService _measurementTypeService;
        private readonly IBodyPartsService _bodyPartsService;
        private readonly IIntensityService _intensityService;
        private readonly IPbSkillLevelService _pbSkillLevelService;
        private readonly IEquipmentsService _equipmentsService;
        private readonly IMeasurementUnitService _measurementUnitService;
        private readonly ISportsTypeService _sportsTypeService;
        private readonly IAgeGroupService _ageGroupService;
        private readonly IActivityGroupService _activityGroupService;
        private readonly CustomUserManager _userManager;
        private readonly IProgramBuilderService _programBuilderService;
        private readonly IPbTemplateCategoryService _pbTemplateCategoryService;

        public PbActivityViewModelService(IActivitySubTypeService activitySubTypeService, IActivityClassificationService activityClassificationService,
                IPbActivityTypeService pbActivityTypeService, IPbActivityCategoryService pbActivityCategoryService, IBodyPartsService bodyPartsService,
                IIntensityService intensityService, IPbSkillLevelService pbSkillLevelService, IEquipmentsService equipmentsService,
                IMeasurementUnitService measurementUnitService, IMeasurementTypeService measurementTypeService, ISportsTypeService sportsTypeService,
                IAgeGroupService ageGroupService, IActivityGroupService activityGroupService, IProgramBuilderService programBuilderService,
                IPbTemplateCategoryService pbTemplateCategoryService
            )
        {
            _activitySubTypeService = activitySubTypeService;
            _activityClassificationService = activityClassificationService;
            _pbActivityTypeService = pbActivityTypeService;
            _pbActivityCategoryService = pbActivityCategoryService;
            _bodyPartsService = bodyPartsService;
            _intensityService = intensityService;
            _pbSkillLevelService = pbSkillLevelService;
            _equipmentsService = equipmentsService;
            _measurementUnitService = measurementUnitService;
            _measurementTypeService = measurementTypeService;
            _sportsTypeService = sportsTypeService;
            _ageGroupService = ageGroupService;
            _activityGroupService = activityGroupService;
            _userManager = Startup.UserManagerFactory();
            _programBuilderService = programBuilderService;
            _pbTemplateCategoryService = pbTemplateCategoryService;
        }

        public ActivityLookupViewModel GetActivityPageLookups()
        {
            var lookups = new ActivityLookupViewModel
            {
                //ActivityTypes = _pbActivityTypeService.GetActivityTypeDdl(),
                MeasurementTypes = _measurementTypeService.GetMeasurementTypeDdl(),
                BodyParts = _bodyPartsService.GetBodyPartsDdl(),
                Intensities = _intensityService.GetIntensitysDdl(),
                SkillLevels = _pbSkillLevelService.GetPbSkillLevelsDdl(),
                Equipments = _equipmentsService.GetEquipmentsDdl(),
                Sports = _sportsTypeService.GetSportsDdl(),
                // AgeGroups = _ageGroupService.GetAgeGroupDdl(),
                TemplateCategories = _pbTemplateCategoryService.GetTemplateCategoryDdl(true)
            };

            //lookups.ExerciseTypes = _activitySubTypeService.GetActivitySubTypesDdl();
            //lookups.ExerciseClassifications = _activityClassificationService.GetActivityClassificationsDdl();
            return lookups;
        }

        public List<MySelectModelWithLookup> GetBodyParts()
        {
            return _bodyPartsService.GetBodyPartsDdl();
        }

        public List<MySelectModel> GetActivityTypes(int templateCategoryId)
        {
            return _pbActivityTypeService.GetActivityTypeDdl(templateCategoryId);
        }
        public ActivityBuilderDetail GetDetails(int id)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            bool readPermission = false, writePermission = false, deletePermission = false, isActivityUsed = false;
            _programBuilderService.ActivityBuilderCheckPermission(id, user.UserId, ref readPermission, ref writePermission, ref deletePermission, ref isActivityUsed);
            if (readPermission)
            {
                var detailObj = _programBuilderService.ActivityBuilderGetDetails(id, user.UserId);
                detailObj.IsUsed = isActivityUsed;
                return detailObj;
            }
            else
            {
                return null;
            }

        }

        public ActivityBuilderDetail ProgramTemplateActivityGetDetails(int pbTemplateActivityId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var detailObj = _programBuilderService.ProgramTemplateActivityGetDetails(pbTemplateActivityId, user.UserId);

            return detailObj;
        }

        public ActivityBuilderMediaModel ActivityBuilderMediaGet(int pbActivityId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            return _programBuilderService.ActivityBuilderMediaGet(pbActivityId, user.UserId);
        }

        public ActivityBuilderPagination ActivityBuilderSearch(ActivityBuilderSearchInputModel searchModel)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            searchModel.RequestingUserId = user.UserId;
            return _programBuilderService.ActivityBuilderSearch(searchModel);
        }

        public ActivitySelectPagination GetKPMActivity(KPMActivityInputModel inputModel)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var userId = user.UserId;

            if (inputModel.UserId.HasValue && inputModel.UserId > 0)
            {
                userId = inputModel.UserId ?? 0;
            }
            inputModel.RequestingUserId = user.UserId;
            inputModel.UserId = userId;
            return _programBuilderService.GetKPMActivity(inputModel);
        }

        public ActivitySearchPbPagination ActivitySearchPb(ActivitySearchPbInputModel searchModel)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            searchModel.RequestingUserId = user.UserId;
            return _programBuilderService.ActivitySearchPb(searchModel);
        }

        public ActivityLookupPagination GetActivityLookup(ActivityBuilderSearchInputModel searchModel)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            searchModel.RequestingUserId = user.UserId;
            return _programBuilderService.ActivityLookupList(searchModel);
        }

        public CommonResponseModel ActivityBuilderUpdate(ActivityBuilderViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            if (model.PBActivityId != 0)  // If update case
            {
                bool readPermission = false, writePermission = false, deletePermission = false, isActivityUsed = false;
                _programBuilderService.ActivityBuilderCheckPermission(model.PBActivityId, user.UserId, ref readPermission, ref writePermission, ref deletePermission, ref isActivityUsed);
                if (!writePermission)
                {
                    var outputModel = new CommonResponseModel();
                    outputModel.IsError = true;
                    outputModel.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Record doesn't exist or You do not have sufficient permission to do this action." } };
                    return outputModel;
                }
            }

            var data = new ActivityBuilderInputModel
            {
                ActionType = model.PBActivityId <= 0 ? "ADD" : "UPDATE",
                PBActivityId = model.PBActivityId,
                ActivityName = model.ActivityName,
                Description = model.Description,
                PBTemplateCategoryId = model.PBTemplateCategoryId,
                PBActivityTypeId = model.PBActivityTypeId,
                PBActivityCategoryId = model.PBActivityCategoryId,
                // ActivityClassificationId = model.ActivityClassificationId,
                ActivitySubTypeId = model.ActivitySubTypeId,
                IntensityId = model.IntensityId,
                MinimumAge = model.MinimumAge,
                SuggestedDuration = model.SuggestedDuration,
                MeasurementTypeId = model.MeasurementTypeId,
                MeasurementUnitId = model.MeasurementUnitId,
                MeasurementTypeId2 = model.MeasurementTypeId2,
                MeasurementUnitId2 = model.MeasurementUnitId2,
                MeasurementTypeId3 = model.MeasurementTypeId3,
                MeasurementUnitId3 = model.MeasurementUnitId3,
                IsAccuracyRequired = model.IsAccuracyRequired,
                UseinKPM = model.UseinKPM,
                AllowPlayertoUseinKPM = model.AllowPlayertoUseinKPM,
                UseSet = model.UseSet,
                TotalReps = model.TotalReps,
                TotalSets = model.TotalSets,
                Tempo = model.Tempo,
                SecurityType = model.SecurityType,
                Price = model.Price,
                CanMakeCopy = model.CanMakeCopy,
                //  ActivityGroupId = model.ActivityGroupId,
                Sports = String.Join(",", model.ActivitySportIds),
                BodyParts = String.Join(",", model.ActivityBodyPartIds),
                PBSkillLevelId = model.PBSkillLevelId,
                AgeGroups = String.Join(",", model.ActivityAgeGroupIds),
                Equipments = String.Join(",", model.EquipmentIds),
                ActivityFiles = string.Empty,
                RequestingUserId = user.UserId,
                OrganizationId = model.SecurityType == "OR" ? model.OrganizationId : null,
                IsPublished = model.IsPublished,
                //IsActive = true,
                MsgText = "",
                MsgType = "",
                ReturnPrimaryID = "",
                IsLowestBest1 = model.IsLowestBest1,
                IsLowestBest2 = model.IsLowestBest2,
                IsLowestBest3 = model.IsLowestBest3,
                AllowNegativeMeasurement1 = model.AllowNegativeMeasurement1,
                AllowNegativeMeasurement2 = model.AllowNegativeMeasurement2,
                AllowNegativeMeasurement3 = model.AllowNegativeMeasurement3,
                UseInPlayerActivityLog = model.UseInPlayerActivityLog,
                DefaultRankingMeasurement = model.DefaultRankingMeasurement
               
            };
            _programBuilderService.ActivityBuilderUpdate(ref data);
            var returnmodel = new CommonResponseModel();
            if (data.MsgType != "OK")
                returnmodel.IsError = true;
            returnmodel.Message = new List<KeyValue>() { new KeyValue { Key = "", Value = data.MsgText } };
            returnmodel.Data = data.ReturnPrimaryID;
            return returnmodel;
        }

        public CommonResponseModel ActivityBuilderDelete(int id)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            bool readPermission = false, writePermission = false, deletePermission = false, isActivityUsed = false;
            _programBuilderService.ActivityBuilderCheckPermission(id, user.UserId, ref readPermission, ref writePermission, ref deletePermission, ref isActivityUsed);
            if (!deletePermission)
            {
                var outputModel = new CommonResponseModel();
                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Record doesn't exist or You do not have sufficient permission to do this action." } };
                return outputModel;
            }
            var data = new ActivityBuilderInputModel
            {
                ActionType = "DELETE",
                PBActivityId = id,
                RequestingUserId = user.UserId
            };
            _programBuilderService.ActivityBuilderUpdate(ref data);
            var returnmodel = new CommonResponseModel();
            if (data.MsgType != "OK")
                returnmodel.IsError = true;
            returnmodel.Message = new List<KeyValue>() { new KeyValue { Key = "", Value = data.MsgText } };
            returnmodel.Data = data.ReturnPrimaryID;
            return returnmodel;
        }

        public CommonResponseModel ActivityBuilderMedaiUpdate(string xml, string actionType)
        {
            string msgType = string.Empty, msgText = string.Empty;
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            _programBuilderService.ActivityBuilderMediaUpdate(user.UserId, xml, actionType, ref msgType, ref msgText);
            var returnmodel = new CommonResponseModel();
            if (msgType != "OK")
                returnmodel.IsError = true;
            returnmodel.Message = new List<KeyValue>() { new KeyValue { Key = "", Value = msgText } };
            return returnmodel;
        }

        public ActivityBuilderMediaDetailModel ActivityBuilderMediaDetail(int id, ref string msgType, ref string msgText, int? userId = 0)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var _userId = user.UserId;
            if (userId != null && userId > 0)
            {
                _userId = userId ?? 0;
            }
            return _programBuilderService.ActivityBuilderMediaDetail(id, _userId, ref msgType, ref msgText);
        }

        public CommonResponseModel GetActivityReport(ActivityReportFilterParam_Player param)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

            param.RequestingUserId = user.UserId;
            var data = _programBuilderService.ActivityReportGet(ref param);
            var returnmodel = new CommonResponseModel();
            if (param.MsgType == "OK")
            {
                returnmodel.IsError = false;
                returnmodel.Data = data;
            }
            else
            {
                returnmodel.IsError = true;
                returnmodel.Message = new List<KeyValue>() { new KeyValue { Key = "", Value = param.MsgText } };
            }

            return returnmodel;
        }

        public CommonResponseModel GetActivityMeasurementTypesDll(int pBActivityId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = _programBuilderService.GetActivityMeasurementTypesDll(pBActivityId, user.UserId);
            var returnmodel = new CommonResponseModel();
            returnmodel.IsError = false;
            returnmodel.Data = data;
            return returnmodel;

        }

        public CommonResponseModel GetActivityListByPBTemplateId(int pBTemplateId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = _programBuilderService.GetActivityListByPBTemplateId(pBTemplateId, user.UserId);
            var returnmodel = new CommonResponseModel();
            returnmodel.IsError = false;
            returnmodel.Data = data.OrderBy(x=> x.Value);
            return returnmodel;
        }

        public List<MySelectModel> GetActivityCategory(int activityTypeId)
        {
            return _pbActivityCategoryService.GetActivityCategoryDdl(activityTypeId);
        }

        public List<MySelectModel> GetActivityCategory(int activityTypeId, int? sportsId)
        {
            var activityTypeName = _pbActivityTypeService.GetActivityTypeName(activityTypeId);
            if (activityTypeName == "Exercise")
            {
                return _pbActivityCategoryService.GetActivityCategoryDdl(activityTypeId, /*null*/ sportsId);
            }
            return _pbActivityCategoryService.GetActivityCategoryDdl(activityTypeId, sportsId);
        }

        public List<MySelectModel> GetActivityCategory(int templateCategoryId, int activityTypeId, int? sportsId)
        {
            var activityTypeName = _pbActivityTypeService.GetActivityTypeName(activityTypeId);
            if (activityTypeName == "Exercise")
            {
                return _pbActivityCategoryService.GetActivityCategoryDdl(templateCategoryId, activityTypeId, sportsId);
            }
            return _pbActivityCategoryService.GetActivityCategoryDdl(templateCategoryId, activityTypeId, sportsId);
        }

        public List<MySelectModel> GetActivityClassification(int activityTypeId, int? sportsId)
        {
            var activityTypeName = _pbActivityTypeService.GetActivityTypeName(activityTypeId);
            //if (activityTypeName == "Exercise")
            //{
            //    return _activityClassificationService.GetActivityClassificationsDdl(activityTypeId, null);
            //}

            return _activityClassificationService.GetActivityClassificationsDdl(activityTypeId, sportsId);
        }

        public List<MySelectModel> GetActivitySubTypes(int activityTypeId, int? sportsId)
        {
            var returnData = new List<MySelectModel>();
            var activityTypeName = _pbActivityTypeService.GetActivityTypeName(activityTypeId);
            if (activityTypeName == "Exercise")
            {
                returnData = _activitySubTypeService.GetActivitySubTypesDdl(activityTypeId, null);
                if (sportsId != null)
                {
                    returnData.AddRange(_activitySubTypeService.GetActivitySubTypesDdl(activityTypeId, sportsId));
                }
                return returnData;
            }

            return _activitySubTypeService.GetActivitySubTypesDdl(activityTypeId, sportsId);
        }

        public List<MySelectModel> GetMeasurementUnits(int measurementTypeId)
        {
            var measurementUnits = _measurementUnitService.GetMeasurementUnitDdl(measurementTypeId);
            var res = from m in measurementUnits select new MySelectModel { Id = m.Key, Value = m.Value };
            return res.ToList();
        }

        public List<MySelectModel> GetActivityGroups(int? sportsId, int? templateCategoryId)
        {
            return _activityGroupService.GetActivityGroupDdl(sportsId, templateCategoryId);
        }
        public List<MySelectModelWithLookup> GetCatagoryList()
        {
            return _pbTemplateCategoryService.GetTemplateCategoryDdl();
        }


        //raj for the details of activity
        public CommonResponseModel GetActivityDetailsByPBTemplateId(int pBTemplateId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = _programBuilderService.GetActivityDetailsByPBTemplateId(pBTemplateId, user.UserId);
            var returnmodel = new CommonResponseModel();
            returnmodel.IsError = false;
            returnmodel.Data = data;
            return returnmodel;
        }

        public CommonResponseModel PlayerDailyActivityLogUpdate(PlayerDailyActivityLogUpdateViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

            var userId = user.UserId;
            if (model.UserId.HasValue && model.UserId > 0)
            {
                userId = model.UserId ?? 0;
            }


            var input = new PlayerDailyActivityLog_UpdateInput { ActionType = "ADD" };
            if (model.Id.HasValue && model.Id > 0)
            {
                input.ActionType = "UPDATE";
                input.Id = model.Id;
            }
            input.CreatedBy = user.UserId;
            input.UpdatedBy = user.UserId;
            input.RequestingUserId = user.UserId;
            input.OrgId = model.OrgId;
            input.Description = model.Description;
            input.MeasurementRep = model.MeasurementRep;
            input.Date = model.Date;
            input.UserId = userId;
            input.PBActivityId = model.PBActivityId;
            input.MeasuredValue1 = model.MeasuredValue1;
            input.MeasuredValue2 = model.MeasuredValue2;
            input.MeasuredValue3 = model.MeasuredValue3;
            _programBuilderService.PlayerDailyActivityLogUpdate(ref input);
            var returnmodel = new CommonResponseModel();
            if (input.MsgType != "OK")
                returnmodel.IsError = true;
            returnmodel.Message = new List<KeyValue>() { new KeyValue { Key = "", Value = input.MsgText } };
            returnmodel.Data = input.ReturnPrimaryID;
            return returnmodel;



        }

        public CommonResponseModel PlayerDailyActivityLogGet(PlayerDailyActivityLogGetViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var userId = user.UserId;
            if (model.UserId.HasValue && model.UserId > 0)
            {
                userId = model.UserId ?? 0;
            }
            var input = new PlayerDailyActivityLog_GetInput
            {
                OrgId = model.OrgId,
                Description = model.Description,
                PageNumber = model.PageNumber ?? 1,
                PageSize = model.PageSize ?? 50,
                UserId = userId,
                RequestingUserId = user.UserId,
            };
            var data = _programBuilderService.PlayerDailyActivityLogGet(input);
            var returnmodel = new CommonResponseModel();
            returnmodel.IsError = false;
            returnmodel.Data = data;
            return returnmodel;
        }

        public CommonResponseModel PlayerDailyActivityLogDelete(int id, int? userId = 0, int? orgId = 0)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var _userId = user.UserId;
            if (userId > 0)
                _userId = userId ?? 0;
            var input = new PlayerDailyActivityLog_UpdateInput { ActionType = "DELETE" };
            input.Id = id;
            input.CreatedBy = user.UserId;
            input.UpdatedBy = user.UserId;
            input.RequestingUserId = user.UserId;
            input.UserId = _userId;
            input.OrgId = orgId;
            _programBuilderService.PlayerDailyActivityLogUpdate(ref input);
            var returnmodel = new CommonResponseModel();
            if (input.MsgType != "OK")
                returnmodel.IsError = true;
            returnmodel.Message = new List<KeyValue>() { new KeyValue { Key = "", Value = input.MsgText } };
            returnmodel.Data = input.ReturnPrimaryID;
            return returnmodel;
        }

        public CommonResponseModel PlayerActivityLogAllowedGet(int orgId)
        {
            var returnmodel = new CommonResponseModel();
            returnmodel.Data = _programBuilderService.PlayerActivityLogAllowedGet(orgId, CommonHelper.ReqUserId());
            return returnmodel;
        }
    }
}