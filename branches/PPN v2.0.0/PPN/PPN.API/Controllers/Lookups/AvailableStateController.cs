using System.Collections.Generic;
using System.Linq;
using System.Web.Http;
using PPN.Service.Lookups;
using PPN.Entities.StoredProcedures.Models;

namespace PPN.API.Controllers.Lookups
{
    [Authorize]
    [RoutePrefix("api/AvailableState")]
    public class AvailableStateController : ApiController
    {
        private readonly IAvailableStateService _availableStateService;
        public AvailableStateController(IAvailableStateService availableStateService)
        {
            _availableStateService = availableStateService;
        }
        public IEnumerable<MySelectModelWithLookup> Get()
        {
            return _availableStateService.Query(x => x.IsActive && x.DeletedDate == null && x.DisplayToUser == true).Select(x => new MySelectModelWithLookup() { Id = x.AvailableId, Value = x.AvailState, LookupName = x.LookupName }).OrderBy(x => x.Value).ToList(); 
        }
    }
}
