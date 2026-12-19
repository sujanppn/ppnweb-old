using System.Collections.Generic;
using System.Linq;
using System.Web.Http;
using PPN.API.ViewModel;
using PPN.API.ViewModelService;
using PPN.Entities.StoredProcedures.Models;
using PPN.Service.Lookups;
using PPN.API.Models;
using PPN.API.Helper;

namespace PPN.API.Controllers.Lookups
{
    [Authorize]
    [RoutePrefix("api/Ddl")]
    public class DdlController : ApiController
    {
        private readonly IAgeGroupService _ageGroupService;
        private readonly ITeamSkillLevelService _teamskillLevelService;
        private readonly IPbActivityViewModelService _pbActivityViewModelService;

        public DdlController(IAgeGroupService ageGroupService, ITeamSkillLevelService teamskillLevelService, IPbActivityViewModelService pbActivityViewModelService)
        {
            _ageGroupService = ageGroupService;
            _teamskillLevelService = teamskillLevelService;
            _pbActivityViewModelService = pbActivityViewModelService;
        }

        [HttpGet]
        [Route("GetAgeLevel")]
        public List<MySelectModel> GetAgeLevel()
        {
            return _ageGroupService.GetAgeGroupDdl();
            //return _ageGroupService.Query(x => x.IsActive && x.DeletedDate == null).Select(x => new MySelectModel() { Id = x.GroupId, Value = x.GroupName }).OrderBy(x => x.Value).ToList();
        }

        [HttpGet]
        [Route("GetAgeLevel/{sportsId}")]
        public List<MySelectModel> GetAgeLevel(int sportsId)
        {
            return _ageGroupService.GetAgeGroupDdlBySports(sportsId);
        }

        [HttpGet]
        [Route("GetTeamSkillLevel/{sportsId}")]
        public List<MySelectModel> GetTeamSkillLevelBySports(int sportsId)
        {
            return _teamskillLevelService.Query(x => x.IsActive && x.DeletedDate == null && x.SportsId == sportsId).Select(x => new MySelectModel() { Id = x.TeamSkillLevelId, Value = x.TeamSkillName }).OrderBy(x => x.Value).ToList();
        }

        [HttpGet]
        [Route("GetActivityInitLookups")]
        public ActivityLookupViewModel GetActivityInitLookups()
        {
            return _pbActivityViewModelService.GetActivityPageLookups();
        }

        [HttpGet]
        [Route("GetActivityTypes/{templateCategoryId}")]
        public List<MySelectModel> GetActivityTypes(int templateCategoryId)
        {
            return _pbActivityViewModelService.GetActivityTypes(templateCategoryId);
        }

        [HttpGet]
        [Route("GetActivityCategories/{activityTypeId}/{sportsId}")]
        public List<MySelectModel> GetActivityCategories(int activityTypeId, int? sportsId)
        {
            return _pbActivityViewModelService.GetActivityCategory(activityTypeId, sportsId);
        }

        [HttpGet]
        [Route("GetActivityCategories/{templateCategoryId}/{activityTypeId}/{sportsId}")]
        public List<MySelectModel> GetActivityCategories(int templateCategoryId, int activityTypeId, int? sportsId)
        {
            return _pbActivityViewModelService.GetActivityCategory(templateCategoryId, activityTypeId, sportsId);
        }

        [HttpGet]
        [Route("GetActivityClassifications/{activityTypeId}/{sportsId}")]
        public List<MySelectModel> GetActivityClassifications(int activityTypeId, int? sportsId)
        {
            return _pbActivityViewModelService.GetActivityClassification(activityTypeId, sportsId);
        }

        [HttpGet]
        [Route("GetActivitySubTypes/{activityTypeId}/{sportsId}")]
        public List<MySelectModel> GetActivitySubTypes(int activityTypeId, int? sportsId)
        {
            return _pbActivityViewModelService.GetActivitySubTypes(activityTypeId, sportsId);
        }

        [HttpGet]
        [Route("GetMeasurementUnits/{measurementTypeId}")]
        public List<MySelectModel> GetMeasurementUnits(int measurementTypeId)
        {
            return _pbActivityViewModelService.GetMeasurementUnits(measurementTypeId);
        }

        [HttpGet]
        [Route("GetActivityGroups/{sportsId}")]
        public List<MySelectModel> GetActivityGroups(int? sportsId)
        {
            return _pbActivityViewModelService.GetActivityGroups(sportsId, null);
        }

        [HttpGet]
        [Route("GetActivityGroups/{sportsId}/{templateCategoryId}")]
        public List<MySelectModel> GetActivityGroups(int? sportsId, int? templateCategoryId)
        {
            return _pbActivityViewModelService.GetActivityGroups(sportsId, templateCategoryId);
        }

        [HttpGet]
        [Route("GetCommonLookupStatus")]
        public List<StringSelectModel> GetCommonLookupStatus()
        {
            return UtilityHelpers.GetCommonLookupStatus(typeof(CommonLokupStatus)).Select(x => new StringSelectModel() { Id = x.Key, Value = x.Value }).ToList();
        }

        [HttpGet]
        [Route("GetCatagoryList")]
        public List<MySelectModelWithLookup> GetCatagoryList()
        {
            return _pbActivityViewModelService.GetCatagoryList();
        }


        [HttpGet]
        [Route("GetUniformSizes")]
        public List<KeyValuePair<string, string>> GetUniformSizes()
        {
            var list = new List<KeyValuePair<string, string>>();
            list.Add(new KeyValuePair<string, string>("S", "S"));
            list.Add(new KeyValuePair<string, string>("M", "M"));
            list.Add(new KeyValuePair<string, string>("XL", "XL"));
            list.Add(new KeyValuePair<string, string>("XXL", "XXL"));
            list.Add(new KeyValuePair<string, string>("XXXL", "XXXL"));
            return list;
        }
    }
}
