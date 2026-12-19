using System.Collections.Generic;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Threading.Tasks;
using System.Web.Http;
using PPN.Service.Lookups;
using PPN.Service.Sports;
using PPN.Entities.StoredProcedures.Models;
using PPN.API.ViewModel;
namespace PPN.API.Controllers.Lookups
{
    [Authorize]
    [RoutePrefix("api/SportsType")]
    public class SportsTypeController : ApiController
    {
        private readonly ISportsTypeService _sportsTypeService;
        private readonly IPositionService _positionService;
     
        private readonly ISportsService _sportsService;
        public SportsTypeController(ISportsTypeService sportsTypeService,  IPositionService positionService,ISportsService sportsService)
        {
            _sportsTypeService = sportsTypeService;
            _positionService = positionService;
            _sportsService = sportsService;
        }
        [AllowAnonymous]
        public IEnumerable<MySelectModelWithLookup> Get()
        {
            return _sportsTypeService.GetSportsDdl();
        }

        [Route("GetSportPositions/{id}")]
        public List<MySelectModel> GetSportPositions(int id)
        {
            var query = _positionService.Query(x => x.SportsId == id).Select(x => new MySelectModel() { Id = x.PositionId, Value = x.PositionName }).ToList();
            return query.OrderBy(x => x.Value).ToList(); 
        }

      

        [HttpGet]
        [Route("InjuryStatusLookupGet/{sportsId}")]
        public async Task<HttpResponseMessage> InjuryStatusLookupGet(int sportsId = 0)
        {
            var results = _sportsService.InjuryStatusLookupGet(sportsId);
            var data = new CommonResponseModel {Data = results};
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }

        [HttpGet]
        [Route("InjuryTypeLookupGet/{sportsId}")]
        public async Task<HttpResponseMessage> InjuryTypeLookupGet(int sportsId = 0)
        {
            var results = _sportsService.InjuryTypeLookupGet(sportsId);
            var data = new CommonResponseModel { Data = results };
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }
    }
}
