using System;
using System.Collections.Generic;
using System.Dynamic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
using System.Web.Http;
using Elmah;
using PPN.API.Models.Notifications;
using PPN.API.ViewModelService;
using PPN.Service.Notification;
using PPN.Service.User;
using Repository.Pattern.UnitOfWork;
using PPN.API.Models;
using System.Net.Http;
using System.Net;
using System.Text.RegularExpressions;
using PPN.API.Helper;
using PPN.API.ViewModel;
using System.Web.Configuration;
using System.Web;
using PPN.Entities.Models.Notification;

namespace PPN.API.Controllers
{
    [RoutePrefix("api/Notification")]
    public class NotificationController : ApiController
    {
        private readonly IUnitOfWorkAsync _unitOfWorkAsync;
        private readonly INotificationService _notificationService;
        private readonly INoticeReceiverService _noticeReceiverService;
        private readonly IUserInfoService _userInfoService;
        private readonly INotificationViewService _notificationViewService;
        private readonly IEmailUnsubscribedService _emailUnsubscribedService;

        public NotificationController(IUnitOfWorkAsync unitOfWorkAsync, INotificationService notificationService,
                INoticeReceiverService noticeReceiverService, IUserInfoService userInfoService, INotificationViewService notificationViewService,
                IEmailUnsubscribedService emailUnsubscribedService
            )
        {
            _unitOfWorkAsync = unitOfWorkAsync;
            _notificationService = notificationService;
            _noticeReceiverService = noticeReceiverService;
            _userInfoService = userInfoService;
            _notificationViewService = notificationViewService;
            _emailUnsubscribedService = emailUnsubscribedService;
        }

        // [Authorize]
        [HttpGet]
        [AllowAnonymous]
        [Route("GetUserOrgSubscriptions")]
        public async Task<HttpResponseMessage> GetUserOrgSubscriptions([FromUri] string id)
        {
            id = HttpUtility.UrlDecode(id);
            var email = EncryptionHelper.Decrypt(id);
            var rooturl = UtilityHelpers.GetAppSettings("ApiURL");
            if (!string.IsNullOrEmpty(email))
            {
                var user = _userInfoService.GetUserByEmail(email);
                //To-do : Need to check condition later 
                var userId = user == null ? 0 : user.UserId;

                var data = _emailUnsubscribedService.UserOrgSubscriptions(email, userId, 0, rooturl);

                var returnModel = new CommonResponseModel
                {
                    IsError = false,
                    Data = data
                };
                return Request.CreateResponse(HttpStatusCode.OK, returnModel);
            }
            else
            {
                var errorModel = new CommonResponseModel
                {
                    IsError = true,
                    Message = new List<KeyValue>() { new KeyValue() { Key = "", Value = "Invalid subscription." } }
                };
                return Request.CreateResponse(HttpStatusCode.BadRequest, errorModel);
            }
        }

        [HttpGet]
        [Route("GetCurrentUserOrgSubscriptions")]
        public async Task<HttpResponseMessage> GetCurrentUserOrgSubscriptions()
        {

            var user = _userInfoService.GetUserByName(Thread.CurrentPrincipal.Identity.Name);
            if (user == null)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var rooturl = UtilityHelpers.GetAppSettings("ApiURL");

            {
                var data = _emailUnsubscribedService.UserOrgSubscriptions(user.UserId, 0, rooturl);
                var returnModel = new CommonResponseModel
                {
                    Message = CommonHelper.GetModelStateError(ModelState),
                    IsError = false,
                    Data = data
                };
                return Request.CreateResponse(HttpStatusCode.OK, returnModel);
            }
        }

        [HttpGet]
        [Route("UnsubscribeOrgEmailNotification/{orgId}")]
        public async Task<HttpResponseMessage> UnsubscribeOrgEmailNotification(int orgId)
        {
            var user = _userInfoService.GetUserByName(Thread.CurrentPrincipal.Identity.Name);
            if (user == null)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            {
                var data = _emailUnsubscribedService.UnsubscribeEmail(user.UserEmail, user.UserId, orgId);
                _unitOfWorkAsync.SaveChanges();
                var returnModel = new CommonResponseModel
                {
                    Message = CommonHelper.GetModelStateError(ModelState),
                    IsError = false,
                    Data = data
                };
                return Request.CreateResponse(HttpStatusCode.OK, returnModel);
            }
        }

        [HttpGet]
        [Route("ReSubscribeOrgEmailNotification/{orgId}")]
        public async Task<HttpResponseMessage> ReSubscribeOrgEmailNotification(int orgId)
        {
            var user = _userInfoService.GetUserByName(Thread.CurrentPrincipal.Identity.Name);
            if (user == null)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            {
                var data = _emailUnsubscribedService.ReSubscribeEmail(user.UserEmail, user.UserId, orgId);
                _unitOfWorkAsync.SaveChanges();
                var returnModel = new CommonResponseModel
                {
                    Message = CommonHelper.GetModelStateError(ModelState),
                    IsError = false,
                    Data = data
                };
                return Request.CreateResponse(HttpStatusCode.OK, returnModel);
            }
        }

        [HttpGet]
        [AllowAnonymous]
        [Route("UnsubscribeEmail")]
        public async Task<HttpResponseMessage> UnsubscribeEmail([FromUri] string id, [FromUri] int orgId)
        {
            var email = EncryptionHelper.Decrypt(id);
            var user = _userInfoService.GetUserByEmail(email);
            //To-do : Need to check condition later 
            var userId = user == null ? (int?)null : user.UserId;
            var data = _emailUnsubscribedService.UnsubscribeEmail(email, userId, orgId);
            _unitOfWorkAsync.SaveChanges();
            var returnModel = new CommonResponseModel
            {
                Message = CommonHelper.GetModelStateError(ModelState),
                IsError = false,
                Data = data
            };
            return Request.CreateResponse(HttpStatusCode.OK, returnModel);
        }

        [Authorize]
        [HttpGet]
        [Route("GetJsonNotificationCount/{uniqueUser}")]
        public IHttpActionResult GetJsonNotificationCount(string uniqueUser)
        {
            var count = 0;
            try
            {
                //var user = await Startup.UserManagerFactory().FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                if (uniqueUser == Thread.CurrentPrincipal.Identity.Name)
                    count = _noticeReceiverService.GetUnreadNotificationCount(uniqueUser);
            }
            catch (Exception)
            {

            }
            dynamic result = new ExpandoObject();

            result.Count = count;
            return Ok(result);
        }

        [Authorize]
        [HttpGet]
        [Route("GetNotificationCount/{uniqueUser}")]
        public int GetNotificationCount(string uniqueUser)
        {
            var result = 0;
            try
            {
                //var user = await Startup.UserManagerFactory().FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                if (uniqueUser == Thread.CurrentPrincipal.Identity.Name)
                    result = _noticeReceiverService.GetUnreadNotificationCount(uniqueUser);
            }
            catch (Exception)
            {

            }
            return result;
        }

        [Authorize]
        [HttpGet]
        [Route("GetNotificationCountSp/{uniqueUser}")]
        public int GetNotificationCountSp(string uniqueUser)
        {
            var result = 0;
            try
            {
                //var user = await Startup.UserManagerFactory().FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                if (uniqueUser == Thread.CurrentPrincipal.Identity.Name)
                    result = _noticeReceiverService.GetUnreadNotificationCountSp(uniqueUser);
            }
            catch (Exception)
            {

            }
            return result;
        }

        [Authorize]
        [HttpGet]
        [Route("GetNotificationCount")]
        public int GetNotificationCount()
        {
            var result = 0;
            try
            {
                result = _noticeReceiverService.GetUnreadNotificationCount(Thread.CurrentPrincipal.Identity.Name);
            }
            catch (Exception)
            {

            }
            return result;
        }



        [Authorize]
        [HttpGet]
        [Route("GetUnreadNotifMessages")]
        public IEnumerable<NotificationModel> GetUnreadNotifMessages()
        {
            var user = _userInfoService.GetUserByName(Thread.CurrentPrincipal.Identity.Name);
            var pSize =3;
            var pNo =  1;
            var inputmodel = new NotificationGetModel();
            inputmodel.UserId = user.UserId;
            inputmodel.PageNumber = pNo;
            inputmodel.PageSize = pSize;
            var data = _noticeReceiverService.Get(inputmodel);
            return data.Notification;
            
           
        }


        /// <summary>
        /// For new mobile pai
        /// </summary>
        /// <param name="model"></param>
        /// <returns></returns>
        [Authorize]
        [HttpGet]
        [Route("GetNotifications")]
        public async Task<HttpResponseMessage> GetNotifications([FromUri]PagingSportsIdOrgIdViewModel model)
        {
            var user = _userInfoService.GetUserByName(Thread.CurrentPrincipal.Identity.Name);
            if (model == null)
                model = new PagingSportsIdOrgIdViewModel();
            //var pSize = model.PageSize??20;
            //var pNo = model.PageNumber ?? 1;
            var inputmodel = new NotificationGetModel();
            inputmodel.UserId = user.UserId;
            inputmodel.PageNumber = model.PageNumber ?? 1;
            inputmodel.PageSize = model.PageSize ?? 10;
            inputmodel.FromDate = model.FromDate;
            inputmodel.ToDate = model.ToDate;
            var data = _noticeReceiverService.Get(inputmodel);
            CommonResponseModel cm = new CommonResponseModel();
            cm.Data = data;
            return Request.CreateResponse(HttpStatusCode.OK, cm);
          
          
        }
        [Authorize]
        [HttpGet]
        [Route("GetNotifMessagesMobile/{pageSize}/{pageNumber}")]
        public IEnumerable<NotificationModel> GetNotifMessagesMobile(int? pageSize, int? pageNumber)
        {
            var user = _userInfoService.GetUserByName(Thread.CurrentPrincipal.Identity.Name);
           // var pSize = pageSize ?? 10;
            //var pNo = pageNumber ?? 1;
            var inputmodel = new NotificationGetModel();
            inputmodel.UserId = user.UserId;
            inputmodel.PageNumber = pageNumber ?? 1; 
            inputmodel.PageSize = pageSize ?? 10; 
            var data = _noticeReceiverService.Get(inputmodel);

            try
            {
                var userAgent = Request.Headers.UserAgent.ToString().ToLower();
                if (userAgent.Contains("applewebkit") || userAgent.Contains("iphone") || userAgent.Contains("ipad") || userAgent.Contains("darwin"))
                {
                    var notificaiton = new List<NotificationModel>();
                    foreach (var item in data.Notification)
                    {
                        item.MessageDetail = Regex.Replace(item.MessageDetail, "<.*?>", String.Empty);
                        notificaiton.Add(item);
                    }
                    return notificaiton;
                }
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
            }
            return data.Notification;
        }

        [Authorize]
        [HttpGet]
        [Route("GetAllUnreadNotifMessages")]
        public IEnumerable<NotificationModel> GetAllUnreadNotifMessages()
        {
            var user = _userInfoService.GetUserByName(Thread.CurrentPrincipal.Identity.Name);
            var pSize = 10000;
            var pNo = 1;

            var inputmodel = new NotificationGetModel();
            inputmodel.UserId = user.UserId;
            inputmodel.PageNumber = pNo;
            inputmodel.PageSize = pSize;

            var data = _noticeReceiverService.Get(inputmodel);
            return data.Notification;
            
        }

        [Authorize]
        [HttpGet]
        [Route("GetUnreadNotifMessages/{pageSize}/{pageNumber}")]
        public IEnumerable<NotificationModel> GetAllUnreadNotifMessages(int? pageSize, int? pageNumber)
        {
            var user = _userInfoService.GetUserByName(Thread.CurrentPrincipal.Identity.Name);
            var inputmodel = new NotificationGetModel();
            inputmodel.UserId = user.UserId;
            inputmodel.PageNumber = pageNumber ?? 1;
            inputmodel.PageSize = pageSize ?? 10;
            var data = _noticeReceiverService.Get(inputmodel);
            return data.Notification;

        }

        [Authorize]
        [HttpGet]
        [Route("MarkNotifAsRead")]
        public async Task<IHttpActionResult> MarkNotifAsRead([FromUri] int[] nos)
        {
            //var noId = noIdObj; //.Cast<int>().ToArray();
            var user = await Startup.UserManagerFactory().FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            _noticeReceiverService.MarkNotificationAsRead(nos, user.UserId);
            _unitOfWorkAsync.SaveChanges();

            var userWithCounts = _noticeReceiverService.GetNotificationCountForIds(new int[1] { user.UserId });
            _notificationViewService.PushToClientsWithCount(userWithCounts);
            var id = nos[0];
            //var data = _notificationService.Query(x => x.NotificationId == id).Select().FirstOrDefault();
            var data = _noticeReceiverService.GetNotificationById(id);
            if (data != null)
            {
                return Ok(data);
            }

            return Ok();
        }

        /// <summary>
        /// For New Xamarin App- Sunil 1-15-2018
        /// </summary>
        /// <param name="nos"></param>
        /// <returns></returns>
        [Authorize]
        [HttpGet]
        [Route("MarkAsaRead")]
        public async Task<HttpResponseMessage> MarkAsaRead([FromUri] int[] nos)
        {
           
            var user = CommonHelper.ReqUserId();
            var success = _noticeReceiverService.MarkNotificationAsRead(nos, user);
            var userWithCounts = _noticeReceiverService.GetNotificationCountForIds(new int[1] { user });
            _notificationViewService.PushToClientsWithCount(userWithCounts);
            var model = new CommonResponseModel();
            model.IsError = success;
            model.MsgCode = "Success";
            //var results = await _chatViewModelService.GetRecentChat();
            return Request.CreateResponse(!model.IsError ? HttpStatusCode.OK : HttpStatusCode.BadRequest, model);


           
        }

        [Authorize]
        [HttpGet]
        [Route("MarkNotifAsReadFromApp")]
        public async Task<IHttpActionResult> MarkNotifAsReadFromApp([FromUri] int[] nos)
        {
            //var noId = noIdObj; //.Cast<int>().ToArray();
            var user = await Startup.UserManagerFactory().FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var success = _noticeReceiverService.MarkNotificationAsRead(nos, user.UserId);
          //  _unitOfWorkAsync.SaveChanges();

            var userWithCounts = _noticeReceiverService.GetNotificationCountForIds(new int[1] { user.UserId });
            _notificationViewService.PushToClientsWithCount(userWithCounts);

            dynamic result = new ExpandoObject();
            if (success)
            {
                result.Message = "success";
                return Ok(result);
            }

            return Ok("Record not found or already marked as read.");
        }

        [Authorize]
        [HttpDelete]
        [Route("DeleteNotification")]
        public async Task<HttpResponseMessage> DeleteNotification([FromUri] int[] nos)
        {
            try
            {
                if (nos == null)
                {
                    var errorResult = new GeneralResponseModel();
                    errorResult.Error = true;
                    errorResult.Message = "Data is invalid.";
                    return Request.CreateResponse(HttpStatusCode.BadRequest, errorResult);
                }
                var user = await Startup.UserManagerFactory().FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                _noticeReceiverService.DeleteNotification(nos, user.UserId);
              //  _unitOfWorkAsync.SaveChanges();
                
                var userWithCounts = _noticeReceiverService.GetNotificationCountForIds(new int[1] { user.UserId });
                _notificationViewService.PushToClientsWithCount(userWithCounts);
                var result = new GeneralResponseModel();
                result.Error = false;
                result.Message = "OK";
                return Request.CreateResponse(HttpStatusCode.OK, result);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                var result = new GeneralResponseModel();
                result.Error = true;
                result.Message = CommonHelper.ExceptionMessage();
                return Request.CreateResponse(HttpStatusCode.BadRequest, result);
            }

            //var id = nos[0];
            //var data = _notificationService.Query(x => x.NotificationId == id).Select().FirstOrDefault();
            //if (data != null)
            //{
            //    return Ok(data);
            //}
        }


        // Delete seclected notification using POST
        [Authorize]
        [HttpPost]
        [Route("DeleteSelectedNotification")]
        public async Task<HttpResponseMessage> DeleteSelectedNotification(int[] nos)
        {
            try
            {
                if (nos == null)
                {
                    var errorResult = new GeneralResponseModel();
                    errorResult.Error = true;
                    errorResult.Message = "Data is invalid.";
                    return Request.CreateResponse(HttpStatusCode.BadRequest, errorResult);
                }
                var user = await Startup.UserManagerFactory().FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                _noticeReceiverService.DeleteNotification(nos, user.UserId);
                _unitOfWorkAsync.SaveChanges();

                var userWithCounts = _noticeReceiverService.GetNotificationCountForIds(new int[1] { user.UserId });

                if (userWithCounts.Count == 0)
                {
                    var dict = new Dictionary<string, int>();
                    dict.Add(user.UserName, 0);
                    _notificationViewService.PushToClientsWithCount(dict);
                }
                else
                {
                    _notificationViewService.PushToClientsWithCount(userWithCounts);
                }


                var result = new GeneralResponseModel();
                result.Error = false;
                result.Message = "OK";
                return Request.CreateResponse(HttpStatusCode.OK, result);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                var result = new GeneralResponseModel();
                result.Error = true;
                result.Message = CommonHelper.ExceptionMessage();
                return Request.CreateResponse(HttpStatusCode.BadRequest, result);
            }
        }

        // Delete all notification of the user using POST
        [Authorize]
        [HttpDelete]
        [Route("DeleteAllNotification")]
        public async Task<HttpResponseMessage> DeleteAllNotification()
        {
            try
            {
                var user = await Startup.UserManagerFactory().FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                _noticeReceiverService.DeleteAllNotification(user.UserId, user.UserId);
                _unitOfWorkAsync.SaveChanges();

                var userWithCounts = _noticeReceiverService.GetNotificationCountForIds(new int[1] { user.UserId });
                if (userWithCounts.Count == 0)
                {
                    var dict = new Dictionary<string, int>();
                    dict.Add(user.UserName, 0);
                    _notificationViewService.PushToClientsWithCount(dict);
                }
                else
                {
                    _notificationViewService.PushToClientsWithCount(userWithCounts);
                }
                var result = new GeneralResponseModel();
                result.Error = false;
                result.Message = "OK";
                return Request.CreateResponse(HttpStatusCode.OK, result);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                var result = new GeneralResponseModel();
                result.Error = true;
                result.Message = CommonHelper.ExceptionMessage();
                return Request.CreateResponse(HttpStatusCode.BadRequest, result);
            }
        }
    }
}
