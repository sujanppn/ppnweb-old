using System.Linq;
using System.Net;
using System.Net.Http;
using System.Threading.Tasks;
using System.Web.Http;
using Newtonsoft.Json;
using PPN.API.Helper;
using PPN.Entities.Models.Help;
using PPN.Service.Common;
using PPN.Service.Help;

namespace PPN.API.Controllers.Lookups
{
    [AllowAnonymous]
    [RoutePrefix("api/CommonLookup")]
    public class CommonLookupController : ApiController
    {
        private readonly IHelpService _helpService;
        private readonly ICommonService _commonService;
        private readonly IPPNPressRelease _pPNPressRelease;
        public CommonLookupController(ICommonService commonService,IHelpService helpService, IPPNPressRelease pPNPressRelease)
        {
            _commonService = commonService;
            _helpService = helpService;
            _pPNPressRelease = pPNPressRelease;
        }

        [HttpGet]
        [AllowAnonymous]
        [Route("GetGeneralLookupJSON/{lookupFor}")]
        public async Task<IHttpActionResult> GetGeneralLookupJSON(string lookupFor = "ALL")
        {
            var lookupJson = "";
            _commonService.GetGeneralLookupJSON(ref lookupJson, lookupFor);
            var jsonObj = JsonConvert.DeserializeObject(lookupJson);
            return Ok(jsonObj);
        }

        [HttpGet]
        [AllowAnonymous]
        [Route("GetGeneralLookupBySportsId/{sportsId}/{lookupFor}")]
        public async Task<IHttpActionResult> GetGeneralLookupJSONBySports(int sportsId, string lookupFor = "ALL")
        {
            var lookupJson = "";
            _commonService.GetGeneralLookupJSONBySportsId(sportsId,ref lookupJson,lookupFor);
            var jsonObj = JsonConvert.DeserializeObject(lookupJson);
            return Ok(jsonObj);
        }

        [HttpGet]
        [AllowAnonymous]
        [Route("GetHelpContent")]
        public async Task<IHttpActionResult> GetHelpContent()
        {
            var data = _helpService.Queryable().Where(x => x.IsActive).OrderBy(x => x.DisplayOrder).ToList();
            return Ok(data);
        }

        [HttpGet]
        [AllowAnonymous]
        [Route("GetPPNPressRelease/{pageNumber}")]
        public async Task<HttpResponseMessage> GetPPNPressRelease(int? pageNumber)
        {
            var input = new PPNPressRelease_GetInput();
            input.PageNumber = pageNumber??0;
            input.PageSize = 20;
            input.RequestingUserId = CommonHelper.ReqUserId();
            input.SearchText = "";
            var data = _pPNPressRelease.Get(input);
            return Request.CreateResponse(HttpStatusCode.OK, data);
            
        }
    }
}
