using System.Collections.Generic;
using System.Linq;
using System.Web.Http;
using PPN.Entities.StoredProcedures.Models;
using PPN.Service.Lookups;

namespace PPN.API.Controllers.Lookups
{
    [Authorize]
    [RoutePrefix("api/DocType")]
    public class DocTypeController : ApiController
    {
        private readonly IDocumentTypeService _documentTypeService;
        public DocTypeController(IDocumentTypeService documentTypeService)
        {
            _documentTypeService = documentTypeService;
        }
        public IEnumerable<MySelectModel> Get()
        {
            return _documentTypeService.Queryable().OrderBy(x => new { x.DisplayOrder, x.DocumentName }).Where(x => x.IsActive && x.DeletedDate == null && x.IsForSystem != true).Select(x => new MySelectModel() { Id = x.DocumentTypeId, Value = x.DocumentName }).ToList();
        }
    }
}
