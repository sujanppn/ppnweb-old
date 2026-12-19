using System;
using System.Collections.Generic;
using System.Net;
using System.Net.Http;
using System.Threading.Tasks;
using System.Web.Http;
using Elmah;
using PPN.API.Helper;
using PPN.API.ViewModel;
using PPN.Entities.StoredProcedures.Models.Org;
using PPN.Service.Organization;

namespace PPN.API.Controllers
{
    [AllowAnonymous]
    [RoutePrefix("api/Teams")]
    public class TeamsController : ApiController
    {
        private IOrgSeasonTeamService _orgSeasonTeamService;
        private IOrganizationService _organizationService ;
        public TeamsController(IOrgSeasonTeamService orgSeasonTeamService, IOrganizationService organizationService)
        {
            _orgSeasonTeamService = orgSeasonTeamService;
            _organizationService = organizationService;
        }

        [HttpGet]
        [AllowAnonymous]
        [Route("GetPublicTeam")]
        public async Task<HttpResponseMessage> GetPublicTeam([FromUri] string code)
        {
            var outputModel = new CommonResponseModel();
            try
            {
                var model = new SeasonTeamPublicGetInputModel {TeamCode = code, RootURL = CommonHelper.GetApiRootUrl()};
                var data = _orgSeasonTeamService.SeasonTeamGetPublic(model);
                outputModel.Data = data;
                return Request.CreateResponse(HttpStatusCode.OK, outputModel);

            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);

                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
            }



        }

        [HttpGet]
        [AllowAnonymous]
        [Route("GetPublicGroup")]
        public async Task<HttpResponseMessage> GetPublicGroup([FromUri] string code)
        {
            var outputModel = new CommonResponseModel();
            try
            {
             var input = new OrgGroup_GetInput
            {
               GroupGUID=new Guid(code),
               ShowAll=1,
               PageNumber=1,
               PageSize=1,
            };
            var data = _organizationService.GetOrgGroup(input);
                              
                if(data==null ||data.Groups==null|| data.Groups.Count<=0)
                {
                    outputModel.IsError = true;
                    outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Invalid Group Id" } };
                    return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
                }
                var currentgroup=data.Groups[0];
                var now = DateTime.UtcNow;
                if (now >= currentgroup.URLActiveTo || now<=currentgroup.URLActiveFrom)
                {
                    outputModel.IsError = true;
                    outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Expire link" } };
                    return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);

                }
                outputModel.Data = currentgroup;
                return Request.CreateResponse(HttpStatusCode.OK, outputModel);

            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);

                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
            }



        }
    }
}
