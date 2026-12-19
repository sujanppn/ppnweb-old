using System.Collections.Generic;
using System.Linq;
using System.Web.Http;
using PPN.API.Models;
using PPN.Entities.StoredProcedures.Models;
using PPN.Service.Lookups;
using PPN.Service.User;

namespace PPN.API.Controllers.Lookups
{
    [Authorize]
    [RoutePrefix("api/Measurement")]
    public class MeasurementController : ApiController
    {
        private readonly IUserInfoService _userInfoService;
        private readonly IMeasurementUnitService _measurementUnitService;
        private readonly IMeasurementTypeService _measurementTypeService;
        private readonly IMeasurementMapService _measurementMapService;
        public MeasurementController(IMeasurementUnitService measurementUnitService,
                IMeasurementTypeService measurementTypeService, IMeasurementMapService measurementMapService)
        {
            _measurementUnitService = measurementUnitService;
            _measurementTypeService = measurementTypeService;
            _measurementMapService = measurementMapService;
        }
        [AllowAnonymous]
        [Route("GetUnitsByType/{type}")]
        public List<MySelectModel> GetUnitsByType(string type)
        {
            var typeQuery = _measurementTypeService.Query(x => x.IsActive && x.DeletedDate == null && x.LookupName == type).Select();
            var mapQuery = _measurementMapService.Query(x => x.IsActive && x.DeletedDate == null).Select();
            var unitQuery = _measurementUnitService.Query(x => x.IsActive && x.DeletedDate == null).Select();
            var query = from t in typeQuery
                        join m in mapQuery on t.TypeId equals m.MeasurementTypeId
                        join u in unitQuery on m.MeasurementUnitId equals u.MeasurementId
                        select new MySelectModel
                        {
                            Id = u.MeasurementId,
                            Value = u.ShortName
                        };
            var list = query.ToList();
            return list;
        }
        public List<SelectModel> GetUnitTypeList()
        {
            var query = _measurementTypeService.Query(x => x.DeletedDate == null).Select(x => new SelectModel
            {
                Id = x.TypeId,
                Value = x.MeasurementName
            }).ToList();
            return query;
        }
    }
}
