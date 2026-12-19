using PPN.API.ViewModel;
using PPN.Entities.StoredProcedures.Models;
using PPN.Service.ProgramBuilder;
using PPN.Service.Scheduler;
using PPN.Service.User;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Web;
using Microsoft.Ajax.Utilities;
using Microsoft.AspNet.Identity;
using PPN.API.Helper;
using PPN.Entities.StoredProcedures.Models.ProgramBuilder;
using PPN.Entities.StoredProcedures.Models.Scheduler;
using PPN.Service.Lookups;
using PPN.Service.Sports;

namespace PPN.API.ViewModelService
{
    public interface IProgramBuilderViewModelService
    {
        PBInitLookupsViewModel GetInitLookups();
        CommonResponseModel PbProgramTemplateUpdate(PbProgramTemplateViewModel data);
        CommonResponseModel PbProgramTemplateDelete(int id);

        ProgramTemplateDetail GetDetails(int id, bool fromExecute, int? userId = 0, int? eventMetaId = 0);

        ProgramTemplateDetail GetDetailForPlayer(Int64 eventMetaId, bool fromExecute, int? userId = 0);

        ProgramTemplatePagination ProgramTemplateSearch(ProgramTemplateSearchInputModel searchModel);
        ProgramTemplateLookupPagination ProgramTemplateLookup(ProgramTemplateLookupInputModel paramModel);
        string GetActivityGroupNameById(int activityGroupId);

        List<HierarchicalSelectModel> GetMeasurementUnitList();

        CommonResponseModel PlayerActivityMeasurementLog(PlayerActivityMeasurementLogInputViewModel request);
        CommonResponseModel PlayerActivityMeasurementEvaluationUpdate(PlayerActivityMeasurementEvaluationInputViewModel request);

        CommonResponseModel PlayerActivityGroupNoteUpdate(PlayerActivityGroupNoteInputModel model);
        CommonResponseModel PlayerActivityNoteUpdate(PlayerActivityNoteInputModel request);
        CommonResponseModel GetPlayerActivityNote(int tryoutId, int pbTemplateActivityId);
        CommonResponseModel PbTemplateCoachSummaryUpdate(PbTemplateSummaryInputModel request);

        CommonResponseModel CopyProgramToOrganization(CopyProgramOrgModel request);

        CommonResponseModel GetPbTemplateCoachSummary(int tryoutId);
    }

    public class ProgramBuilderViewModelService : IProgramBuilderViewModelService
    {
        private readonly CustomUserManager _userManager;
        private readonly IProgramTypeService _programTypeService;
        private readonly ISportsTypeService _sportsTypeService;
        //private readonly IPBCategoryService _pbCategoryService;
        private readonly IActivityGroupService _activityGroupService;
        private readonly IPbSkillLevelService _pbSkillLevelService;
        private readonly IPbActivityTypeService _pbActivityTypeService;
        private readonly IProgramBuilderService _programBuilderService;
        private readonly IMeasurementUnitService _measurementUnitService;
        private readonly IPbTemplateCategoryService _pbTemplateCategoryService;

        public ProgramBuilderViewModelService(IProgramTypeService programTypeService, ISportsTypeService sportsTypeService, /*IPBCategoryService pbCategoryService,*/
                IActivityGroupService activityGroupService, IPbSkillLevelService pbSkillLevelService, IPbActivityTypeService pbActivityTypeService,
                IProgramBuilderService programBuilderService, IMeasurementUnitService measurementUnitService, IPbTemplateCategoryService pbTemplateCategoryService
            )
        {
            _userManager = Startup.UserManagerFactory();
            _programTypeService = programTypeService;
            _sportsTypeService = sportsTypeService;
            //_pbCategoryService = pbCategoryService;
            _activityGroupService = activityGroupService;
            _pbSkillLevelService = pbSkillLevelService;
            _pbActivityTypeService = pbActivityTypeService;
            _programBuilderService = programBuilderService;
            _measurementUnitService = measurementUnitService;
            _pbTemplateCategoryService = pbTemplateCategoryService;
        }

        public PBInitLookupsViewModel GetInitLookups()
        {
            var lookups = new PBInitLookupsViewModel
            {
                ProgramTypes = (from p in _programTypeService.GetProgramTypes(Thread.CurrentPrincipal.Identity.Name)
                                select new MySelectModel() { Id = p.Key, Value = p.Value }).OrderBy(x => x.Value).ToList(),
                //PBCategories = _pbCategoryService.GetPBCategories().Select(x => new HierarchicalSelectModel(){
                //                    Id = x.PBCategoryId,
                //                    Value = x.CategoryName,
                //                    ParentId = x.ParentCategoryId
                //                }).ToList(),
                Sports = _sportsTypeService.GetSportsDdl(),
                SkillLevels = _pbSkillLevelService.GetPbSkillLevelsDdl(),
                ActivityTypes = _pbActivityTypeService.GetActivityTypeDdl(),
                MeasurementUnits = _measurementUnitService.GetMeasurementUnits(),
                TemplateCategories = _pbTemplateCategoryService.GetTemplateCategoryDdl()

            };
            return lookups;
        }

        public CommonResponseModel PbProgramTemplateUpdate(PbProgramTemplateViewModel model)
        {
            var UserId = model.ReqUserId;
            if(UserId==0)
                UserId = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name).UserId;

            if (model.PBTemplateId != 0)  // If update case
            {
                bool readPermission = false, writePermission = false, deletePermission = false, isTemplateUsed = false;
                _programBuilderService.ProgramTemplateCheckPermission(model.PBTemplateId, UserId, ref readPermission, ref writePermission, ref deletePermission, ref isTemplateUsed,UserId);
                if (!writePermission)
                {
                    var outputModel = new CommonResponseModel();
                    outputModel.IsError = true;
                    outputModel.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Record doesn't exist or you do not have sufficient permission to do this action." } };
                    return outputModel;
                }
            }
            var data = new ProgramTemplateUpdateModel
            {
                ActionType = model.PBTemplateId <= 0 ? "ADD" : "UPDATE",
                PBTemplateId = model.PBTemplateId,
                PBTemplateName = model.PBTemplateName,
                Description = model.Description,
                ProgramTypeId = model.ProgramTypeId,
                PBTemplateCategoryId = model.PBTemplateCategoryId,
                OrganizationId = model.OrganizationId,
                PBSkillLevelId = model.PBSkillLevelId,
                MinimumAge = model.MinimumAge,
                SecurityType = model.SecurityType,
                Price = model.Price,
                CanMakeCopy = model.CanMakeCopy,
                SportsIds = String.Join(",", model.SportsIds),
                AgeGroupIds = String.Join(",", model.AgeGroupIds),
                ActivityGroupXML = UtilityHelpers.Serialize(model.ActivityGroup),
                Notes = model.Notes,
                UseScore = model.UseScore,
                RequestingUserId = UserId,
                IsPublished = model.IsPublished
            };
            _programBuilderService.ProgramTemplateUpdate(ref data);
            var returnmodel = new CommonResponseModel();
            if (data.MsgType != "OK")
                returnmodel.IsError = true;
            returnmodel.Message = new List<KeyValue>() { new KeyValue { Key = "", Value = data.MsgText } };
            returnmodel.Data = data.ReturnPrimaryID;
            return returnmodel;
        }

        public CommonResponseModel PbProgramTemplateDelete(int id)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            bool readPermission = false, writePermission = false, deletePermission = false, isTemplateUsed = false;
            _programBuilderService.ProgramTemplateCheckPermission(id, user.UserId, ref readPermission, ref writePermission, ref deletePermission, ref isTemplateUsed);
            if (!deletePermission)
            {
                var outputModel = new CommonResponseModel();
                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Record doesn't exist or You do not have sufficient permission to do this action." } };
                return outputModel;
            }
            var data = new ProgramTemplateUpdateModel
            {
                ActionType = "DELETE",
                PBTemplateId = id,
                RequestingUserId = user.UserId
            };
            _programBuilderService.ProgramTemplateUpdate(ref data);
            var returnmodel = new CommonResponseModel();
            if (data.MsgType != "OK")
                returnmodel.IsError = true;
            returnmodel.Message = new List<KeyValue>() { new KeyValue { Key = "", Value = data.MsgText } };
            returnmodel.Data = data.ReturnPrimaryID;
            return returnmodel;
        }

        public ProgramTemplateDetail GetDetails(int id, bool fromExecute, int? userId = 0, int? eventMetaId = 0)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            bool readPermission = false, writePermission = false, deletePermission = false, isTemplateUsed = false;

            var _userId = 0;
            _userId = user.UserId;
            if (userId > 0)
            {
                _userId = userId ?? 0;
            }

            // IsAdminOfEventOrg is true only if req user is Administrator of org in which event exists, otherwise is will be false for Executive and Normal coach
            // of that event org
            bool IsAdminOfEventOrg = false;
            if (eventMetaId != null && eventMetaId > 0)
            {
                _programBuilderService.CheckIsAdminOfEventOrg(user.UserId, eventMetaId, ref IsAdminOfEventOrg);
            }


            if (fromExecute)
            {
                readPermission = true;
            }
            else
            {
                _programBuilderService.ProgramTemplateCheckPermission(id, user.UserId, ref readPermission, ref writePermission, ref deletePermission, ref isTemplateUsed, _userId);
            }
            if (readPermission || IsAdminOfEventOrg)
            {
                var detailObj = _programBuilderService.ProgramTemplateGetDetails(id, user.UserId, UtilityHelpers.GetAppSettings("ApiURL"), _userId);
                
                detailObj.IsUsed = isTemplateUsed;
                return detailObj;
            }
            else
            {
                return null;
            }
        }

        public ProgramTemplateDetail GetDetailForPlayer(Int64 eventMetaId, bool fromExecute, int? userId = 0)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

            var requestingUserId = 0;
            var sendToUserId = 0;

            requestingUserId = user.UserId;
            sendToUserId = user.UserId;
            if (userId != null && userId > 0)
            {
                sendToUserId = userId ?? 0;
            }

            bool readPermission = false, writePermission = false, deletePermission = false, isTemplateUsed = false;
            readPermission = true;
            if (fromExecute)
            {
                readPermission = true;
            }
            else
            {
                // _programBuilderService.ProgramTemplateCheckPermission(id, user.UserId, ref readPermission, ref writePermission, ref deletePermission, ref isTemplateUsed);
            }

            if (readPermission)
            {
                var detailObj = _programBuilderService.ProgramTemplateGetDetailsForPlayer(eventMetaId, requestingUserId, UtilityHelpers.GetAppSettings("ApiURL"), sendToUserId);
                detailObj.IsUsed = isTemplateUsed;

                return detailObj;
            }
            else
            {
                return null;
            }
        }

        public ProgramTemplatePagination ProgramTemplateSearch(ProgramTemplateSearchInputModel searchModel)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            searchModel.RequestingUserId = user.UserId;
            return _programBuilderService.ProgramTemplateSearch(searchModel);
        }

        public ProgramTemplateLookupPagination ProgramTemplateLookup(ProgramTemplateLookupInputModel paramModel)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            //var _userId = user.UserId;
            //if (userId > 0)
            //{//    _userId = userId ?? 0;
            //}
            paramModel.RequestingUserId = user.UserId;
            if (paramModel.UserId <= 0)
            {
                paramModel.UserId = user.UserId;
            }
            return _programBuilderService.ProgramTemplateLookup(paramModel);
        }

        public string GetActivityGroupNameById(int activityGroupId)
        {
            return _activityGroupService.Query(x => x.ActivityGroupId == activityGroupId && x.DeletedDate == null).Select(x => x.ActivityGroupName).FirstOrDefault();
        }

        public List<HierarchicalSelectModel> GetMeasurementUnitList()
        {
            return _measurementUnitService.GetMeasurementUnits();
        }

        public CommonResponseModel PlayerActivityMeasurementLog(PlayerActivityMeasurementLogInputViewModel request)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var userId = user.UserId;

            if (request.UserId.HasValue && request.UserId > 0)
            {
                userId = request.UserId ?? 0;
            }

            var data = new PlayerActivityMeasurementLogInputModel
            {
                TryoutId = request.TryoutId,
                PBTemplateActivityId = request.PBTemplateActivityId,
                AccuracyValue = request.AccuracyValue,
                Balls = request.Balls,
                Duration = request.Duration,
                HasAccuracy = request.HasAccuracy ?? false,
                MeasuredValue = request.MeasuredValue,
                MeasuredValue2 = request.MeasuredValue2,
                MeasuredValue3 = request.MeasuredValue3,
                SetOrder = request.SetOrder,
                Reps = request.Reps,
                Strikes = request.Strikes,
                RequestingUserId = user.UserId,
                UserId = userId,
                Overwrite = request.Overwrite,
                MsgText = "",
                MsgType = "",
                MsgCode = ""
            };
            _programBuilderService.PlayerActivityMeasurementLog(ref data);
            var returnmodel = new CommonResponseModel();
            if (data.MsgType != "OK")
            {
                if (string.IsNullOrEmpty(data.MsgCode))
                    returnmodel.IsError = true;
                returnmodel.MsgCode = data.MsgCode;
            }
            returnmodel.Message = new List<KeyValue>() { new KeyValue { Key = "", Value = data.MsgText } };
            return returnmodel;
        }

        public CommonResponseModel PlayerActivityMeasurementEvaluationUpdate(PlayerActivityMeasurementEvaluationInputViewModel request)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = new PlayerActivityMeasurementEvaluationInputModel
            {
                TryoutId = request.TryoutId,
                PBTemplateActivityId = request.PBTemplateActivityId,
                EvaluationPoint = request.EvaluationPoint,
                RequestingUserId = user.UserId,
                MsgText = "",
                MsgType = ""
            };
            _programBuilderService.PlayerActivityMeasurementEvaluationUpdate(ref data);
            var returnmodel = new CommonResponseModel();
            if (data.MsgType != "OK")
                returnmodel.IsError = true;
            returnmodel.Message = new List<KeyValue>() { new KeyValue { Key = "", Value = data.MsgText } };
            return returnmodel;
        }

        public CommonResponseModel PlayerActivityGroupNoteUpdate(PlayerActivityGroupNoteInputModel request)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = new PlayerActivityGroupNote_SpInputModel
            {
                TryoutId = request.TryoutId,
                Note = request.Note,
                RequestingUserId = user.UserId,
                MsgText = "",
                MsgType = ""
            };
            _programBuilderService.PlayerActivityGroupNoteUpdate(ref data);
            var returnmodel = new CommonResponseModel();
            if (data.MsgType != "OK")
            {
                returnmodel.IsError = true;
            }
            returnmodel.Message = new List<KeyValue>() { new KeyValue { Key = "", Value = data.MsgText } };
            return returnmodel;


        }

        public CommonResponseModel PlayerActivityNoteUpdate(PlayerActivityNoteInputModel request)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = new PlayerActivityNote_SpInputModel
            {
                TryoutId = request.TryoutId,
                PBTemplateActivityId = request.PbTemplateActivityId,
                Note = request.Note,
                RequestingUserId = user.UserId,
                MsgText = "",
                MsgType = ""
            };
            _programBuilderService.PlayerActivityNoteUpdate(ref data);
            var returnmodel = new CommonResponseModel();
            if (data.MsgType != "OK")
            {
                returnmodel.IsError = true;
            }
            returnmodel.Message = new List<KeyValue>() { new KeyValue { Key = "", Value = data.MsgText } };
            return returnmodel;
        }

        public CommonResponseModel GetPlayerActivityNote(int tryoutId, int pbTemplateActivityId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

            var model = new PlayerActivityNote_SpGetInputModel
            {
                TryoutId = tryoutId,
                PBTemplateActivityId = pbTemplateActivityId,
                RequestingUserId = user.UserId
            };

            var data = _programBuilderService.GetPlayerActivityNote(model);
            var returnModel = new CommonResponseModel();
            returnModel.Data = data;

            return returnModel;
        }

        public CommonResponseModel PbTemplateCoachSummaryUpdate(PbTemplateSummaryInputModel request)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = new PbTemplateCoachSummary_SpInputModel
            {
                TryoutId = request.TryoutId,
                Strength = request.Strength,
                Weakness = request.Weakness,
                ActionPlan = request.ActionPlan,
                CoachNotes = request.CoachNotes,
                RequestingUserId = user.UserId,
                MsgText = "",
                MsgType = ""
            };
            _programBuilderService.PbTemplateCoachSummaryUpdate(ref data);
            var returnmodel = new CommonResponseModel();
            if (data.MsgType != "OK")
            {
                returnmodel.IsError = true;
            }
            returnmodel.Message = new List<KeyValue>() { new KeyValue { Key = "", Value = data.MsgText } };
            return returnmodel;
        }




        public CommonResponseModel GetPbTemplateCoachSummary(int tryoutId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

            var data = _programBuilderService.GetPbTemplateCoachSummary(tryoutId, user.UserId);
            var returnModel = new CommonResponseModel();
            returnModel.Data = data;

            return returnModel;
        }

        public CommonResponseModel CopyProgramToOrganization(CopyProgramOrgModel request)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var model = new CopyProgramToOrg_SpInputModel
            {
                PBTemplateIds = request.PBTemplateIds,
                FromOrganizationId = request.FromOrganizationId,
                ToOrganizationId = request.ToOrganizationId,
                RequestingUserId = user.UserId,
                MsgText = "",
                MsgType = ""
            };
            _programBuilderService.CopyProgramToOrganization(ref model);
            var returnmodel = new CommonResponseModel();
            if (model.MsgType != "OK")
            {
                returnmodel.IsError = true;
            }
            returnmodel.Message = new List<KeyValue>() { new KeyValue { Key = "", Value = model.MsgText } };
            return returnmodel;
        }
    }
}