using System;
using System.Collections.Generic;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Threading;
using System.Threading.Tasks;
using System.Web.Http;
using Elmah;
using PPN.API.Helper;
using PPN.API.Models;
using PPN.API.ViewModel;
using PPN.Entities.Models.Scheduler;
using PPN.Service.Scheduler;
using PPN.Service.User;
using WebApi.OutputCache.V2;

namespace PPN.API.Controllers.Lookups
{
    [AllowAnonymous]
    [RoutePrefix("api/EventType")]
    public class EventTypeController : ApiController
    {
        private readonly IEventTypeService _eventTypeService;
        private readonly IUserInfoService _userInfoService;
        public class EventTypeRequest
        {
            public int DataBaseID { get; set; }
            public EventType EventType { get; set; }
        }

        public class EventTypeRequestModel
        {
            public int? SportsId { get; set; }
            public int? OrganizationId { get; set; }
        }

        public EventTypeController(IEventTypeService eventTypeService, IUserInfoService userInfoService)
        {
            _eventTypeService = eventTypeService;
            _userInfoService = userInfoService;
        }


        [HttpGet]
        [AllowAnonymous]
        [Route("GetEventTypesV2")]
        [CacheOutput(ClientTimeSpan = 90)]
        public async Task<HttpResponseMessage> GetEventTypesV2([FromUri]EventTypeRequestModel request)
        {
            try
            {
                var eventTypes = await _eventTypeService.GetEventTypes(request.OrganizationId, request.SportsId);
                var data = eventTypes.Select(x => new EventTypeModel
                {
                    EventTypeId = x.EventTypeId,
                    EventTypeName = x.EventTypeName,
                    color = x.Color,
                    LookUpName = x.LookUpName,
                    DisplayOrder = x.DisplayOrder
                });
                var outputModel = new CommonResponseModel
                {
                    Data = data,
                    Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Success" } }
                };
                return Request.CreateResponse(HttpStatusCode.OK, outputModel);

            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                var exceptionResult = new CommonResponseModel
                {
                    IsError = true,
                    Message =
                        new List<KeyValue>
                        {
                            new KeyValue() {Key = "InnerException", Value = CommonHelper.ExceptionMessage()}
                        }
                };
                return Request.CreateResponse(HttpStatusCode.BadRequest, exceptionResult);

            }

        }

        [HttpGet]
        [AllowAnonymous]
        [Route("GetEventTypes")]
        public async Task<HttpResponseMessage> Get(EventTypeRequest request)
        {
            try
            {
                var userCategory = _userInfoService.GetUserEditionCategory(Thread.CurrentPrincipal.Identity.Name);
                var eventTypes = new List<EventTypeModel>();
                if (userCategory == "Player" || userCategory == "Parent")
                {
                    eventTypes = _eventTypeService.Query(x => x.IsActive && x.DeletedDate == null && x.IsForPlayer == true).Select(x => new EventTypeModel()
                    {
                        EventTypeId = x.EventTypeId,
                        EventTypeName = x.EventTypeName,
                        color = x.Color,
                        LookUpName = x.LookUpName,
                        DisplayOrder = x.DisplayOrder
                    }).OrderBy(x => x.DisplayOrder).ThenBy(x => x.EventTypeName).ToList();
                }
                else if (userCategory == "Coach")
                {
                    eventTypes = _eventTypeService.Query(x => x.IsActive && x.DeletedDate == null && x.IsForCoach == true).Select(x => new EventTypeModel()
                    {
                        EventTypeId = x.EventTypeId,
                        EventTypeName = x.EventTypeName,
                        color = x.Color,
                        LookUpName = x.LookUpName,
                        DisplayOrder = x.DisplayOrder
                    }).OrderBy(x => x.DisplayOrder).ThenBy(x => x.EventTypeName).ToList();
                }
                var outputModel = new CommonResponseModel
                {
                    Data = eventTypes,
                    Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Success" } }
                };
                return Request.CreateResponse(HttpStatusCode.OK, outputModel);

            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                var exceptionResult = new CommonResponseModel
                {
                    IsError = true,
                    Message =
                        new List<KeyValue>
                        {
                            new KeyValue() {Key = "InnerException", Value = CommonHelper.ExceptionMessage()}
                        }
                };
                return Request.CreateResponse(HttpStatusCode.BadRequest, exceptionResult);

            }

        }
    }
}