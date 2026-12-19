using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.IO;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Threading.Tasks;
using System.Web;
using System.Web.Configuration;
using System.Web.Hosting;
using System.Web.Http;
using Elmah;
using Newtonsoft.Json;
using PPN.API.Helper;
using PPN.API.Models;
using PPN.API.ViewModel;
using PPN.Entities;
using PPN.Entities.Models.User;
using PPN.Entities.StoredProcedures.Models;
using PPN.Service.Lookups;
using PPN.Service.User;
using Repository.Pattern.Infrastructure;

namespace PPN.API.Controllers
{
    [RoutePrefix("api/Values")]
    public class ValuesController : ApiController
    {
        private readonly ICountryService _countryService;
        private readonly IStateProvinceService _stateProvinceService;
        private readonly IEthnicityService _ethnicityService;
        private readonly IEmailService _emailService;
        private readonly IMobileDeviceService _mobileDeviceService;

        public ValuesController(ICountryService countryService, IStateProvinceService stateProvinceService, IMobileDeviceService mobileDeviceService,
            IEthnicityService ethnicityService, IEmailService emailService)
        {
            _countryService = countryService;
            _mobileDeviceService = mobileDeviceService;
            _stateProvinceService = stateProvinceService;
            _ethnicityService = ethnicityService;
            _emailService = emailService;
        }

        [HttpPost]
        [Route("LogOutError")]
        public async Task<HttpResponseMessage> LogOutError(StringModel model)
        {
            var data = new CommonResponseModel { IsError = false };
            ErrorSignal.FromCurrentContext().Raise(new Exception(model.URL));
            return Request.CreateResponse(HttpStatusCode.OK, data);

        }

        /// <summary>
        /// 
        /// </summary>
        /// <returns></returns>
        [HttpGet]
        [Route("GetCurrentMobileVersion")]
        public async Task<HttpResponseMessage> GetCurrentMobileVersion([FromUri]string type)
        {
            var data = new CommonResponseModel { IsError = false };
            if (type.ToLower() == "android")
                data.Data = WebConfigurationManager.AppSettings["GetCurrentMobileVersionAndroid"];
            else
                data.Data = WebConfigurationManager.AppSettings["GetCurrentMobileVersioniOS"];
            return Request.CreateResponse(HttpStatusCode.OK, data);

        }

        [HttpPost]
        [Route("UpdateDeviceActiveStatus")]
        public async Task<HttpResponseMessage> UpdateDeviceActiveStatus(UpdateDeviceActiveStatusModel model)
        {
            var data = new CommonResponseModel { IsError = false };
            if (model.UserId > 0 && !string.IsNullOrEmpty(model.DeviceId))
            {
                int _userId = model.UserId;
                bool addCurrentDevice = false;

                // Get all active devices only of particular UserId
                var getActiveDevices = _mobileDeviceService.GetUserMobileDevices(_userId).ToList();
                if(getActiveDevices != null)
                {
                    foreach (var device in getActiveDevices)
                    {
                        if (model.DeviceId != device.DeviceId)
                        {
                            addCurrentDevice = true;
                        }
                        // If deviceId exists in list of activeDevices, then update AppVersion of that user's device id
                        else if (model.DeviceId == device.DeviceId)
                        {
                            addCurrentDevice = false;
                            using (var ppnContext = new PPNContext())
                            {
                                var currentMobileDevice = ppnContext.MobileDevice.FirstOrDefault(x => x.PushNotificationsRegistrationId == model.DeviceId && x.Active && x.UserId == _userId);
                                currentMobileDevice.AppVersion = model.AppVersion;
                                ppnContext.Entry(currentMobileDevice).Entity.ObjectState = ObjectState.Modified;
                                try
                                {
                                    ppnContext.SaveChanges();
                                }
                                catch (Exception ex)
                                {
                                    ErrorSignal.FromCurrentContext().Raise(ex);
                                }
                            }
                        }
                    }
                }

                if (addCurrentDevice == true)
                {
                    using (var ppnContext = new PPNContext())
                    {
                        if (!(string.IsNullOrEmpty(model.SmartphonePlatform)))
                        {
                            // set inactive for other user's using same device
                            // add user's mobile device to the repository 
                            var existingMobile = ppnContext.MobileDevice.FirstOrDefault(x => x.PushNotificationsRegistrationId == model.DeviceId && x.Active);
                            if (existingMobile != null)
                            {
                                if (existingMobile.UserId != _userId)
                                {
                                    existingMobile.Active = false;
                                    ppnContext.Entry(existingMobile).Entity.ObjectState = ObjectState.Modified;

                                    var mobileDevice = new MobileDevice
                                    {
                                        Active = true,
                                        CreatedDate = DateTime.UtcNow,
                                        PushNotificationsRegistrationId = model.DeviceId,
                                        DeviceId = model.DeviceId,
                                        SmartphonePlatform = model.SmartphonePlatform,
                                        UserId = _userId,
                                        AppVersion = model.AppVersion
                                    };
                                    ppnContext.MobileDevice.Add(mobileDevice);
                                    ppnContext.Entry(mobileDevice).Entity.ObjectState = ObjectState.Added;
                                }
                            }
                            else
                            {
                                var mobileDevice = new MobileDevice
                                {
                                    Active = true,
                                    CreatedDate = DateTime.UtcNow,
                                    PushNotificationsRegistrationId = model.DeviceId,
                                    DeviceId = model.DeviceId,
                                    SmartphonePlatform = model.SmartphonePlatform,
                                    UserId = _userId,
                                    AppVersion = model.AppVersion
                                };
                                ppnContext.MobileDevice.Add(mobileDevice);
                                ppnContext.Entry(mobileDevice).Entity.ObjectState = ObjectState.Added;
                            }
                        }

                        try
                        {
                            ppnContext.SaveChanges();
                        }
                        catch (Exception ex)
                        {
                            ErrorSignal.FromCurrentContext().Raise(ex);
                        }
                    }
                }
            }
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }

        [HttpGet]
        [Route("GetCoachMenu")]
        public async Task<HttpResponseMessage> GetCoachMenu()
        {
            var data = new CommonResponseModel { IsError = false };
            var json = File.ReadAllText(HostingEnvironment.MapPath(@"~/App_Settings/menu.json"));
            data.Data = JsonConvert.DeserializeObject(json);
            return Request.CreateResponse(HttpStatusCode.OK, data);

        }
        [HttpGet]
        [Route("GetPlayerMenu")]
        public async Task<HttpResponseMessage> GetPlayerMenu()
        {
            
            var data = new CommonResponseModel { IsError = false };
            var json = File.ReadAllText(HostingEnvironment.MapPath(@"~/App_Settings/playermenu.json"));
            data.Data = JsonConvert.DeserializeObject(json);
            return Request.CreateResponse(HttpStatusCode.OK, data);

        }

        /// <summary>
        /// 
        /// </summary>
        /// <returns></returns>
        [HttpGet]
        [Route("GetCurrentWebVersion")]
        public async Task<HttpResponseMessage> GetCurrentWebVersion()
        {
            var data = new CommonResponseModel { IsError = false };
            data.Data = WebConfigurationManager.AppSettings["GetCurrentWebVersion"];
            return Request.CreateResponse(HttpStatusCode.OK, data);

        }

        /// <summary>
        /// Convert Datetime Utc To Local Datetime
        /// </summary>
        /// <param name="dateTime"></param>
        /// <param name="userTimezone"></param>
        /// <returns></returns>
        [HttpGet]
        [Route("ConvertTimeFromUtc")]
        public DateTime ConvertTimeFromUtc([FromUri]DateTime dateTime, [FromUri]string userTimezone)
        {

            var timezone = TimeZoneInfo.FindSystemTimeZoneById(userTimezone);
            try
            {
                return TimeZoneInfo.ConvertTime(dateTime, timezone);
            }
            catch (Exception ex)
            {

                return dateTime;
            }
        }

        // GET api/values
        [Route("GetCountry")]
        public List<MySelectModel> GetCountry()
        {
            var query = _countryService.Query(x => x.Published && x.DeletedDate == null).Select().OrderBy(x => x.DisplayOrder);
            var list = query.Select(x => new MySelectModel { Id = x.CountryId, Value = x.CountryName });
            return list.ToList();
        }

        [Route("GetState/{id}")]
        public List<MySelectModel> GetState(int id)
        {
            var query = _stateProvinceService.Query(x => x.CountryId == id && x.DeletedDate == null && x.Published).Select(x => new MySelectModel { Id = x.StateId, Value = x.StateName });
            return query.ToList().OrderBy(x => x.Value).ToList();
        }

        [Route("GetEthnicity")]
        public List<MySelectModel> GetEthnicity()
        {
            var query = _ethnicityService.Query(x => x.IsActive && x.DeletedDate == null).Select(x => new MySelectModel { Id = x.EthnicityId, Value = x.EthnicityName });

            return query.ToList().OrderBy(x => x.Value).ToList();
        }

        [Route("GetCurrentDate")]
        public string GetCurrentDate()
        {
            return DateTime.UtcNow.ToString("s");
        }

        [Route("GetAddressType")]
        public List<MySelectModel> GetAddressType()
        {
            var type = typeof(CommonEnums.AddressType);
            var addressTypes = Enum.GetValues(type).Cast<int>().Select(x => new MySelectModel { Id = x, Value = Enum.GetName(type, x) }).ToList();

            return addressTypes.OrderBy(x => x.Value).ToList();
        }

        [Route("GetVisibilityModes")]
        public List<MySelectModel> GetVisibilityModes()
        {
            var type = typeof(CommonEnums.VisibilityMode);
            var visibilityModes = Enum.GetValues(type).Cast<int>().Select(x => new MySelectModel { Id = x, Value = UtilityHelpers.GetEnumDescription((CommonEnums.VisibilityMode)x) }).ToList();
            return visibilityModes.OrderBy(x => x.Value).ToList();
        }

        [Authorize]
        [HttpGet]
        [Route("GetChartType")]
        public List<StringSelectModel> GetChartType()
        {
            var data = new List<StringSelectModel>();
            data = UtilityHelpers.GetDictionaryFromClass(typeof(ChartType)).Select(x => new StringSelectModel { Id = x.Key, Value = x.Value }).ToList();
            return data.OrderBy(x => x.Value).ToList();
        }


        //[Authorize]
        [HttpGet]
        [Route("GetBase64FromImageFromPath")]
        public string GetBase64FromImageFromPath(string id)
        {
            String encodedfile = "";
            if (!string.IsNullOrEmpty(id))
            {
                try
                {
                    id = id.Replace(CommonHelper.GetApiRootUrl(), "");
                    Byte[] bytes = File.ReadAllBytes(HostingEnvironment.MapPath("~" + id));
                    encodedfile = Convert.ToBase64String(bytes);
                }

                catch (Exception ex)
                {

                    ErrorSignal.FromCurrentContext().Raise(ex);
                }
            }
            return encodedfile;
        }


        //[Authorize]
        [HttpPost]
        [Route("GetBase64FromImage")]
        public string GetBase64FromImage()
        {
            var httpRequest = HttpContext.Current.Request;
            if (httpRequest.Files.Count > 0)
            {
                var docfiles = new List<string>();
                foreach (string file in httpRequest.Files)
                {
                    var postedFile = httpRequest.Files[file];
                    Byte[] b = new byte[postedFile.ContentLength];
                    postedFile.InputStream.Read(b, 0, b.Length);
                    string base64String = Convert.ToBase64String(b, 0, b.Length);
                    return base64String;
                }
            }
            return "";
        }


        public class DropMessageModel
        {
            [Required]
            public string Name { get; set; }
            [Required]
            [EmailAddress]
            public string Email { get; set; }
            [Required]
            public string Subject { get; set; }
            [Required]
            public string Message { get; set; }
            public string RecaptchaResponse { get; set; }
        }




        public class ForInformation
        {
            [Required]
            public string Name { get; set; }
            [Required]
            [EmailAddress]
            public string Email { get; set; }
            [Required]
            public string PhoneNumber { get; set; }
        }


        [HttpPost]
        [AllowAnonymous]
        [Route("DropMessage")]
        public async Task<HttpResponseMessage>DropMessage(DropMessageModel model)
        {

            var response = new CommonResponseModel() { IsError = true };
            if (model == null)
            {
                response.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Empty data." } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, response);
            }
            if (!UtilityHelpers.RecaptchaValidate(model.RecaptchaResponse))
            {
                response.Message = new List<KeyValue> { new KeyValue() { Key = "Captcha", Value = "Failed!!! Invalid Captcha" } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, response);
            }
            if (!ModelState.IsValid)
            {
                response.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Invalid Request." } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, response);
            }

            try
            {
                var adminMail = WebConfigurationManager.AppSettings["AdminMail"];
                string templateBody = CommonHelper.RenderPartial("~/Views/EmailTemplates/Common/DropMessageTemplate.cshtml", model);
                _emailService.SendEmail(model.Email, adminMail, model.Subject, templateBody, model.Name, null, null);

                response.IsError = false;
                response.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Your message has been successfully sent." } };
                return Request.CreateResponse(HttpStatusCode.OK, response);
            }catch(Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                response.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = ex.InnerException.ToString() } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, response);
            }
           
        }


        [HttpPost]
        [AllowAnonymous]
        [Route("ForInformationInquiry")]
        public IHttpActionResult ForInformationInquiry(ForInformation model)
        {
            if (model == null)
            {
                return BadRequest("Empty data");
            }
            //if (!UtilityHelpers.RecaptchaValidate(model.RecaptchaResponse))
            //{
            //    ModelState.AddModelError("Captcha", "Failed!!! Invalid Captcha");
            //    return BadRequest(ModelState);
            //}
            if (!ModelState.IsValid)
            {
                return BadRequest(ModelState);
            }
            var adminMail = WebConfigurationManager.AppSettings["AdminMail"];
            var subject = "Contact for offer";
            var message = "Contact for offer.";
            message += "<br>";
            message += "Name: " + model.Name + "<br>";
            message += "Phone:" + model.Name + "<br>";
            _emailService.SendEmail(model.Email, adminMail, subject, message, model.Name, null, null);
            return Ok();
        }

    }
}
