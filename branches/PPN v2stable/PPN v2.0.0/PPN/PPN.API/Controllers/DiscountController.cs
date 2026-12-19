using System.Collections.Generic;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Threading.Tasks;
using System.Web.Http;
using PPN.API.Helper;
using PPN.API.ViewModel;
using PPN.API.ViewModelService;

namespace PPN.API.Controllers
{
    [Authorize]
    [RoutePrefix("api/Discount")]
    public class DiscountController : ApiController
    {
        private readonly IDiscountViewModelService _discountViewModelService;
        public DiscountController(IDiscountViewModelService discountViewModelService)
        {
            _discountViewModelService = discountViewModelService;
        }

        [HttpPost]
        [Route("OrgDiscountUpdate")]
        public async Task<HttpResponseMessage> OrgDiscountUpdate(OrgDiscountInputViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var results = _discountViewModelService.OrgDiscountUpdate(model);
            return Request.CreateResponse(!results.IsError ? HttpStatusCode.OK : HttpStatusCode.BadRequest, results);
        }

        [HttpGet]
        [Route("GetOrgDiscount")]
        public async Task<HttpResponseMessage> Get([FromUri] OrgDiscountGetViewModel param)
        {
            if (param == null || param.OrganizationId <= 0)
            {
                ModelState.AddModelError("", "OrganizationId is required");
            }
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            if (param.PageNumber <= 0)
                param.PageNumber = 1;
            if (param.PageSize <= 10)
                param.PageSize = 10;

            if (param.ShowAll == null)
            {
                param.ShowAll = 0;
            }

            var results = _discountViewModelService.OrgDiscountGet(param);
            return Request.CreateResponse(!results.IsError ? HttpStatusCode.OK : HttpStatusCode.BadRequest, results);

        }
         [HttpGet]
         [Route("DiscountAppliedToEvent")]
        public async Task<HttpResponseMessage> DiscountAppliedToEvent([FromUri] DiscountAppliedToEventGetViewModel param)
        {
           
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            if (param.PageNumber <= 0)
                param.PageNumber = 1;
            if (param.PageSize <= 10)
                param.PageSize = 10;
            var results = _discountViewModelService.DiscountAppliedToEventGet(param);
            return Request.CreateResponse(!results.IsError ? HttpStatusCode.OK : HttpStatusCode.BadRequest, results);

        }

         [HttpGet]
         [Route("DiscountUsageHistory")]
         public async Task<HttpResponseMessage> DiscountUsageHistory([FromUri] DiscountAppliedToEventGetViewModel param)
        {
           if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            if (param.PageNumber <= 0)
                param.PageNumber = 1;
            if (param.PageSize <= 10)
                param.PageSize = 10;
            var results = _discountViewModelService.DiscountUsageHistoryGet(param);
            return Request.CreateResponse(!results.IsError ? HttpStatusCode.OK : HttpStatusCode.BadRequest, results);

        }

    }
}
