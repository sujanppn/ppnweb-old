using System.Collections.Generic;
using System.Linq;
using System.Web.Http;
using PPN.Entities.StoredProcedures.Models;
using PPN.Service.Lookups;

namespace PPN.API.Controllers.Lookups
{
    [Authorize]
    [RoutePrefix("api/HitterType")]
    public class HitterTypeController : ApiController
    {
        private readonly IHitterTypeService _hitterTypeService;
        public HitterTypeController(IHitterTypeService hitterTypeService)
        {
            _hitterTypeService = hitterTypeService;
        }
        public IEnumerable<MySelectModel> Get()
        {
            return _hitterTypeService.Query(x => x.IsActive && x.DeletedDate == null).Select(x => new MySelectModel { Id = x.HitterTypeId, Value = x.HitterTypeName }).ToList();
        }
    }
}
