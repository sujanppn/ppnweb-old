using System.Threading.Tasks;
using System.Web.Http;
using Newtonsoft.Json;
using PPN.Service.User;

namespace PPN.API.Controllers.Lookups
{
    [AllowAnonymous]
    [RoutePrefix("api/OrganizationLookup")]
    public class OrganizationLookupController : ApiController
    {
        private readonly IOrganizationInfoService _organizationInfoService;
        public OrganizationLookupController(IOrganizationInfoService organizationInfoService)
        {
            _organizationInfoService = organizationInfoService;
        }
      
        [HttpGet]
        [AllowAnonymous]
        [Route("GetOrgCoachLookupJSON/{organizationId}/{lookupFor}")]
        public async Task<IHttpActionResult> GetOrgCoachLookupJson(int organizationId,string lookupFor = "ALL")
        {
            var lookupJson = "";
            _organizationInfoService.GetOrgCoachLookupJson(ref lookupJson, lookupFor: lookupFor, organizationId: organizationId);
            var jsonObj = JsonConvert.DeserializeObject(lookupJson);
            return Ok(jsonObj);
        }


        [HttpGet]
        [AllowAnonymous]
        [Route("GetOrgCoachTitleLookupJson/{organizationId}/{lookupFor}")]
        public async Task<IHttpActionResult> GetOrgCoachTitleLookupJson(int organizationId, string lookupFor = "ALL")
        {
            var lookupJson = "";
            _organizationInfoService.GetOrgCoachTitleLookupJson(ref lookupJson, lookupFor: lookupFor, organizationId: organizationId);
            var jsonObj = JsonConvert.DeserializeObject(lookupJson);
            return Ok(jsonObj);
        }

        [Route("GetOrgSeasonTeamLookUpJSON")]
        public async Task<IHttpActionResult> GetOrgSeasonTeamLookupJson([FromUri] int? orgId, [FromUri] int? sportsId, [FromUri] string lookupFor) 
        {
            if(orgId == null)
            {
                ModelState.AddModelError("", "Invalid Org Id");
                return BadRequest(ModelState);
            }

            var lookupJson = "";
            _organizationInfoService.GetOrgSeasonTeamLookupJson(ref lookupJson, orgId ?? 0, sportsId ?? 0, lookupFor);

            var jsonObj = JsonConvert.DeserializeObject(lookupJson);
            return Ok(jsonObj);
        }
    }
}
