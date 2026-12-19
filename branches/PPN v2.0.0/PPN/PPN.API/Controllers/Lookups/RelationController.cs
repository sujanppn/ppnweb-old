using System;
using System.Collections.Generic;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Threading.Tasks;
using System.Web.Http;
using Elmah;
using PPN.API.Helper;
using PPN.API.ViewModel;
using PPN.Entities.StoredProcedures.Models;
using PPN.Service.Lookups;

namespace PPN.API.Controllers.Lookups
{
    [Authorize]
    [RoutePrefix("api/Relation")]
    public class RelationController : ApiController
    {
        private readonly IRelationService _relationService;
        public RelationController(IRelationService relationService)
        {
            _relationService = relationService;
        }
        public IEnumerable<MySelectModel> Get()
        {
            return _relationService.Query(x => x.IsActive && x.DeletedDate == null).Select(x => new MySelectModel { Id = x.RelationId, Value = x.RelationShip }).ToList();
        }

        [Route("GetWithReceiveNotification")]
        public async Task<HttpResponseMessage> GetWithReceiveNotification()
        {
           var data= _relationService.Query(x => x.IsActive && x.DeletedDate == null).Select(x => new MySelectModelWithChecked { Id = x.RelationId, Value = x.RelationShip, IsChecked = x.CanReceiveNotification ?? false }).ToList();
           try
           {
               var outputModel = new CommonResponseModel
               {
                   Data = data,
                   Message = new List<KeyValue> {new KeyValue {Key = "", Value = "Success"}}
               };
               return Request.CreateResponse(HttpStatusCode.OK, outputModel);

           }catch(Exception ex)
           {
               ErrorSignal.FromCurrentContext().Raise(ex);
               var exceptionResult = new CommonResponseModel
               {
                   IsError = true,
                   Message =
                       new List<KeyValue>
                       {
                           new KeyValue {Key = "InnerException", Value = CommonHelper.ExceptionMessage()}
                       }
               };
               return Request.CreateResponse(HttpStatusCode.BadRequest, exceptionResult);
           }
        
        
        }
    }
}
