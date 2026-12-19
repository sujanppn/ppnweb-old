using System;
using System.Collections.Generic;
using System.Drawing;
using System.IO;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Net.Http.Headers;
using System.Text;
using System.Threading;
using System.Threading.Tasks;
using System.Web;
using System.Web.Configuration;
using System.Web.Hosting;
using System.Web.Http;
using Elmah;
using Newtonsoft.Json;
using PPN.API.Helper;
using PPN.API.Models;
using PPN.API.Models.ProgramBuilder;
using PPN.API.ViewModel;
using PPN.API.ViewModelService;
using PPN.Entities.StoredProcedures.Models.ProgramBuilder;

namespace PPN.API.Controllers
{
    [Authorize]
    [RoutePrefix("api/activitybuilder")]
    public class ActivityBuilderController : BaseApiController
    {
        private readonly IPbActivityViewModelService _activityViewModelService;
        private readonly CustomUserManager _userManager;
        private readonly IEmailService _emailService;
        public ActivityBuilderController(IPbActivityViewModelService pbActivityViewModelService, IEmailService emailService)
        {
            _activityViewModelService = pbActivityViewModelService;
            _emailService = emailService;
            _userManager = Startup.UserManagerFactory();
        }


        [HttpPost]
        [Route("PlayerDailyActivityLogUpdate")]
        public async Task<HttpResponseMessage> PlayerDailyActivityLogUpdate(PlayerDailyActivityLogUpdateViewModel model)
        {


            var modelStateErrors = ModelState.Any(n => n.Value.Errors.Count > 0);
            if (!ModelState.IsValid || modelStateErrors)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            try
            {
                var results = _activityViewModelService.PlayerDailyActivityLogUpdate(model);
                if (!results.IsError)
                    return Request.CreateResponse(HttpStatusCode.OK, results);
                return Request.CreateResponse(HttpStatusCode.BadRequest, results);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(model)));

                ModelState.AddModelError("", CommonHelper.ExceptionMessage());
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);

            }


        }

        [HttpDelete]
        [Route("PlayerDailyActivityLogDelete/{id}/{userId?}/{orgId?}")]
        public async Task<HttpResponseMessage> PlayerDailyActivityLogDelete(int id, int? userId = 0, int? orgId = 0)
        {

            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var outputModel = new CommonResponseModel
            {
                Data = _activityViewModelService.PlayerDailyActivityLogDelete(id, userId, orgId),
                Message = new List<KeyValue>()
            };
            return Request.CreateResponse(HttpStatusCode.OK, outputModel);
        }


        [HttpGet]
        [Route("PlayerActivityLogAllowedGet/{orgId}")]
        public async Task<HttpResponseMessage> PlayerActivityLogAllowedGet(int orgId)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var output = _activityViewModelService.PlayerActivityLogAllowedGet(orgId);
            return Request.CreateResponse(HttpStatusCode.OK, output);
        }


        [HttpGet]
        [Route("PlayerDailyActivityLogGet")]
        public async Task<HttpResponseMessage> PlayerDailyActivityLogGet([FromUri] PlayerDailyActivityLogGetViewModel param)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var output = _activityViewModelService.PlayerDailyActivityLogGet(param);
            return Request.CreateResponse(HttpStatusCode.OK, output);
        }

        [HttpGet]
        [Route("Get")]
        public async Task<IHttpActionResult> Get([FromUri] ActivityListParamModel param)
        {
            var model = new ActivityBuilderSearchInputModel
            {
                OrganizationId = param.OrganizationId ?? 0,
                SearchText = param.SearchText,
                PageNumber = param.Page ?? 1,
                PageSize = param.PageSize ?? 10,
                Field = param.Field,
                Dir = param.Direction,
                IsMyDrill = param.IsMyDrill,
                // UserId=param.UserId
            };
            var outputModel = new CommonResponseModel
            {
                Data = _activityViewModelService.ActivityBuilderSearch(model),
                Message = new List<KeyValue>()
            };
            return Ok(outputModel);
        }

        [HttpGet]
        [Route("KPMActivity")]
        public async Task<IHttpActionResult> KPMActivity([FromUri] KPMActivityParamModel param)
        {
            var model = new KPMActivityInputModel
            {
                OrganizationId = param.OrganizationId ?? 0,
                SportsId = param.SportsId ?? 0,
                ShowAll = true,
                UserId = param.UserId ?? 0
            };
            var outputModel = new CommonResponseModel
            {
                Data = _activityViewModelService.GetKPMActivity(model),
                Message = new List<KeyValue>()
            };
            return Ok(outputModel);
        }

        [HttpGet]
        [Route("GetLookup")]
        public async Task<IHttpActionResult> GetLookup([FromUri] ActivityBuilderSearchInputModel param)
        {
            var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            param.RequestingUserId = user.UserId;

            var outputModel = new CommonResponseModel
            {
                Data = _activityViewModelService.GetActivityLookup(param),
                Message = new List<KeyValue>()
            };
            return Ok(outputModel);
        }

        [HttpGet]
        [Route("GetBodyParts")]
        public async Task<IHttpActionResult> GetBodyParts()
        {
            return Ok(_activityViewModelService.GetBodyParts());
        }

        [HttpGet]
        [Route("SearchInPb")]
        public async Task<HttpResponseMessage> SearchInPb([FromUri] ActivitySearchInPbParamModel param)
        {
            var model = new ActivitySearchPbInputModel
            {
                OrganizationId = param.OrganizationId ?? 0,
                SearchText = param.SearchText,
                PageNumber = param.Page ?? 1,
                PageSize = param.PageSize ?? 10,
                PBActivityTypeId = param.PBActivityTypeId ?? 0,
                ShowAll = param.ShowAll ?? false
            };
            var outputModel = new CommonResponseModel
            {
                Data = _activityViewModelService.ActivitySearchPb(model),
                Message = new List<KeyValue>()
            };
            return Request.CreateResponse(HttpStatusCode.OK, outputModel);
        }

        [HttpGet]
        [Route("GetDetails/{id}")]
        public async Task<HttpResponseMessage> GetDetails(int id)
        {
            var data = _activityViewModelService.GetDetails(id);

            var outputModel = new CommonResponseModel { Message = new List<KeyValue>() };
            if (data == null)
            {
                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Record doesn't exist or you do not have sufficient permission to view it." } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
            }

            outputModel.Data = data;
            return Request.CreateResponse(HttpStatusCode.OK, outputModel);
        }

        [HttpGet]
        [Route("ProgramTemplateActivityGetDetails/{pbTemplateActivityId}")]
        public async Task<IHttpActionResult> ProgramTemplateActivityGetDetails(int pbTemplateActivityId)
        {
            var data = _activityViewModelService.ProgramTemplateActivityGetDetails(pbTemplateActivityId);
            var outputModel = new CommonResponseModel { Message = new List<KeyValue>() };
            if (data == null)
            {
                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Record doesn't exist or you do not have sufficient permission to view it." } };
            }

            outputModel.Data = data;
            return Ok(outputModel);
        }

        [HttpPost]
        [Route("Update")]
        public async Task<HttpResponseMessage> Update(ActivityBuilderViewModel model)
        {

            //if (model.ActivitySportIds == null || model.ActivitySportIds.Length == 0)
            //{
            //    ModelState.AddModelError("Sports","The Sports type  field is required.");
            //    //var data = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "Sports", Value = "The Sports type  field is required." } }, IsError = true };
            //    //return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            //} 
            //if (!ModelState.IsValid)
            //{
            //    var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
            //    return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            //}

            if (model.MeasurementTypeId > 0 && model.MeasurementUnitId <= 0)
            {
                ModelState.AddModelError("MeasurementUnitId", "Measurement(1) Measurement Unit is required.");
            }
            if (model.MeasurementTypeId2 > 0 && model.MeasurementUnitId2 <= 0)
            {
                ModelState.AddModelError("MeasurementUnitId2", "Measurement(2) Measurement Unit is required.");
            }
            if (model.MeasurementTypeId3 > 0 && model.MeasurementUnitId3 <= 0)
            {
                ModelState.AddModelError("MeasurementUnitId3", "Measurement(3) Measurement Unit is required.");
            }

            var modelStateErrors = ModelState.Any(n => n.Value.Errors.Count > 0);
            if (!ModelState.IsValid || modelStateErrors)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var validSecurityType = new[] { "PR", "PU", "OR", "SY" };
            if (!validSecurityType.Contains(model.SecurityType))
            {
                var data = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "SecurityType", Value = "Invalid Security Type" } }, IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            try
            {
                var results = _activityViewModelService.ActivityBuilderUpdate(model);
                if (!results.IsError)
                    return Request.CreateResponse(HttpStatusCode.OK, results);
                return Request.CreateResponse(HttpStatusCode.BadRequest, results);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(model)));

                ModelState.AddModelError("", CommonHelper.ExceptionMessage());
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);


            }


        }
        // ActivityBuilderMedia
        [HttpDelete]
        [Route("Delete/{id}")]
        public async Task<HttpResponseMessage> Delete(int id)
        {
            var results = _activityViewModelService.ActivityBuilderDelete(id);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }





        [HttpPost] // This is from System.Web.Http, and not from System.Web.Mvc
        [Route("SaveMediaUrl")]
        public async Task<HttpResponseMessage> SaveMediaUrl(SaveMediaUrlModel model)
        {
            try
            {
                var isUrl=IsValidUri(model.FileUrl);
                if (isUrl == false)
                {
                    ModelState.AddModelError("FileUrl", "FileUrl is not valid.");
                    var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                    return Request.CreateResponse(HttpStatusCode.BadRequest, data);
                }

                var validFieldName = new[] { "V", "I", "D" };
                //V -video //I- Image //D- doc
                if (model.ActivityId <= 0)
                {
                    var data = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "activityId", Value = "Activity Id is required" } }, IsError = true };
                    return Request.CreateResponse(HttpStatusCode.BadRequest, data);
                }
                
                model.FileUrl = CommonHelper.ValidateUrlForXML(model.FileUrl);
                var sbXml = new StringBuilder();
                sbXml.Append("<ActivityFiles><ActivityFile>");
                sbXml.Append("<ActivityId> " + @model.ActivityId + "</ActivityId>");
                sbXml.Append("<ActivityFileId>" + 0 + "</ActivityFileId>");
                sbXml.Append("<FileName>" + "" + "</FileName>");
                sbXml.Append("<FileType>" + @model.FileType + "</FileType>");
                sbXml.Append("<FileExtension>" + "" + "</FileExtension>");
                sbXml.Append("<MimeType>" + "" + "</MimeType>");
                sbXml.Append("<FilePath>" + "" + "</FilePath>");
                sbXml.Append("<FileTitle>" + model.FileTitle + "</FileTitle>");
                sbXml.Append("<FileUrl>" + model.FileUrl + "</FileUrl>");
                sbXml.Append("<IsUrl>" + model.IsUrl + "</IsUrl>");
                sbXml.Append("<FileSizeInBytes> " + "" + "</FileSizeInBytes>");
                sbXml.Append("</ActivityFile></ActivityFiles>");
                var results = _activityViewModelService.ActivityBuilderMedaiUpdate(sbXml.ToString(), "INSERT");
                if (!results.IsError)
                    return Request.CreateResponse(HttpStatusCode.OK, results);

                return Request.CreateResponse(HttpStatusCode.BadRequest, results);
            }
            catch (Exception ex)
            {
                var data = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "Exception", Value = CommonHelper.ExceptionMessage() } }, IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
        }

        [HttpPost] // This is from System.Web.Http, and not from System.Web.Mvc
        [Route("UploadMedia")]
        public async Task<HttpResponseMessage> UploadMedia()
        {
            try
            {
                if (!Request.Content.IsMimeMultipartContent())
                {
                    var data = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Unsupported Media Type" } }, IsError = true };
                    return Request.CreateResponse(HttpStatusCode.UnsupportedMediaType, data);
                }
                var provider = GetMultipartProvider();
                var result = await Request.Content.ReadAsMultipartAsync(provider);
                var validFieldName = new[] { "V", "I", "D" };
                //V -video //I- Image //D- doc
                // Remove this line as well as GetFormData method if you're not
                // sending any form data with your upload request
                var activityId = 0;
                var fieldName = string.Empty;
                foreach (var key in provider.FormData.AllKeys)
                {
                    var value = provider.FormData.GetValues(key);
                    switch (key)
                    {
                        case "ActivityId":
                            if (value != null && value.Any())
                                activityId = int.Parse(value.FirstOrDefault());
                            break;
                        case "FieldName":
                            if (value != null && value.Any())
                                fieldName = value.FirstOrDefault();
                            break;
                    }
                }
                if (activityId <= 0)
                {
                    var data = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "activityId", Value = "Activity Id is required" } }, IsError = true };
                    return Request.CreateResponse(HttpStatusCode.BadRequest, data);
                }
                if (!validFieldName.Contains(fieldName))
                {
                    var data = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "FieldName", Value = "Field Name is required" } }, IsError = true };
                    return Request.CreateResponse(HttpStatusCode.BadRequest, data);
                }

                //To-do validation and size 
                if (fieldName == "I" && result.FileData.Count() > 5)
                {

                }
                //if(fieldName.)
                // var user = await _userManager.FindByNameAsync("dallas"); ;
                var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name); ;
                var sbXml = new StringBuilder();
                sbXml.Append("<ActivityFiles><ActivityFile>");

                var uploadedFileInfo = new List<FileInfo>();
                var serverFileNameList = new List<string>();

                var relativePath = "~/UserMedia/" + user.UserCode;
                var userDocPath = HttpContext.Current.Server.MapPath(relativePath);

                foreach (var item in result.FileData.ToList())
                {
                    var originalFileName = GetDeserializedFileName(item);
                    var mimeType = UtilityHelpers.GetContentType(originalFileName);
                    var extension = Path.GetExtension(originalFileName);
                    var uploadedFileInfoitem = new FileInfo(item.LocalFileName);

                    var serverFileName = Guid.NewGuid() + extension;
                    var actualDocPath = userDocPath + "/" + serverFileName;
                    if (!Directory.Exists(userDocPath))
                    {
                        Directory.CreateDirectory(userDocPath);
                    }
                    uploadedFileInfoitem.CopyTo(actualDocPath, true);
                    uploadedFileInfo.Add(uploadedFileInfoitem);
                    serverFileNameList.Add(serverFileName);

                    sbXml.Append("<ActivityId> " + activityId + "</ActivityId>");
                    sbXml.Append("<ActivityFileId>" + 0 + "</ActivityFileId>");
                    sbXml.Append("<FileName>" + originalFileName + "</FileName>");
                    sbXml.Append("<FileType>" + fieldName + "</FileType>");
                    sbXml.Append("<FileExtension>" + extension + "</FileExtension>");
                    sbXml.Append("<MimeType>" + mimeType + "</MimeType>");
                    sbXml.Append("<FilePath>" + relativePath + "/" + serverFileName + "</FilePath>");
                    sbXml.Append("<FileSizeInBytes> " + uploadedFileInfoitem.Length + "</FileSizeInBytes>");

                }
                sbXml.Append("</ActivityFile></ActivityFiles>");
                //delete temp uploaded file
                foreach (var item in uploadedFileInfo)
                {
                    item.Delete();
                }
                var results = _activityViewModelService.ActivityBuilderMedaiUpdate(sbXml.ToString(), "INSERT");
                if (!results.IsError)
                    return Request.CreateResponse(HttpStatusCode.OK, results);

                //delete file if result is not success
                foreach (var item in serverFileNameList)
                {
                    var uploadedFileInfoitem = new FileInfo(item);
                    uploadedFileInfoitem.Delete();
                }
                return Request.CreateResponse(HttpStatusCode.BadRequest, results);
            }
            catch (Exception ex)
            {
                var data = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "Exception", Value = CommonHelper.ExceptionMessage() } }, IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
        }

        [HttpDelete]
        [Route("DeleteMedia/{id}/{activityId}")]
        public async Task<HttpResponseMessage> DeleteMedia(int id, int activityId)
        {
            var sbXml = new StringBuilder();
            sbXml.Append("<ActivityFiles><ActivityFile>");
            sbXml.Append("<ActivityId> " + activityId + "</ActivityId>");
            sbXml.Append("<ActivityFileId>" + id + "</ActivityFileId>");
            sbXml.Append("<FileName>" + "" + "</FileName>");
            sbXml.Append("<FileType>" + "" + "</FileType>");
            sbXml.Append("<FileExtension>" + "" + "</FileExtension>");
            sbXml.Append("<MimeType>" + "" + "</MimeType>");
            sbXml.Append("<FilePath>" + "" + "</FilePath>");
            sbXml.Append("<FileSizeInBytes> " + "" + "</FileSizeInBytes>");
            sbXml.Append("</ActivityFile></ActivityFiles>");
            var results = _activityViewModelService.ActivityBuilderMedaiUpdate(sbXml.ToString(), "DELETE");
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);



        }
        [HttpGet]
        [Route("GetMedia/{activityId}")]
        public async Task<HttpResponseMessage> GetMedia(int activityId)
        {
            var data = _activityViewModelService.ActivityBuilderMediaGet(activityId);
            var outputModel = new CommonResponseModel { Data = data, Message = new List<KeyValue>() };
            return Request.CreateResponse(HttpStatusCode.OK, outputModel);
        }

        //[Auth]
        [HttpGet]
        [Route("GetVideo/{id}")]
        public HttpResponseMessage GetVideo(int id)
        {
            string msgType = string.Empty, msgText = string.Empty;
            var data = _activityViewModelService.ActivityBuilderMediaDetail(id, ref msgType, ref msgText);
            if (msgType == "ERROR")
            {
                var returndata = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = msgText } }, IsError = true };
                return Request.CreateResponse(HttpStatusCode.Unauthorized, returndata);
            }
            var filename = data.FilePath;
            if (filename == null)
                return new HttpResponseMessage(HttpStatusCode.BadRequest);
            var rangeHeader = Request.Headers.Range;
            return PlayVideo(filename, rangeHeader);
        }

        [HttpGet]
        [Route("GetFile/{id}")]
        public async Task<HttpResponseMessage> GetFile(int id)
        {

            string msgType = string.Empty, msgText = string.Empty;
            var data = _activityViewModelService.ActivityBuilderMediaDetail(id, ref msgType, ref msgText);
            if (msgType == "ERROR")
            {
                var returndata = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = msgText } }, IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, returndata);
            }

            if (data != null)
            {
                var path = HttpContext.Current.Server.MapPath(data.FilePath);
                var result = new HttpResponseMessage(HttpStatusCode.OK);
                var stream = new FileStream(path, FileMode.Open);
                result.Content = new StreamContent(stream);
                result.Content.Headers.ContentDisposition = new ContentDispositionHeaderValue("Attachment")
                {
                    FileName = Path.GetFileName(data.FileName)
                };
                result.Content.Headers.ContentType =
                    new MediaTypeHeaderValue("application/octet-stream");
                return result;
            }
            return Request.CreateResponse(HttpStatusCode.NotFound, "The document does not exist or you do not have sufficient permission to access it.");

        }

        [HttpGet]
        [Route("GetImage/{id}/{userId?}")]
        public async Task<HttpResponseMessage> GetImage(int id, int? userId = 0)
        {

            string msgType = string.Empty, msgText = string.Empty;
            var data = _activityViewModelService.ActivityBuilderMediaDetail(id, ref msgType, ref msgText, userId);
            if (msgType == "ERROR")
            {
                var returndata = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = msgText } }, IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, returndata);
            }

            if (data != null)
            {
                var path = HttpContext.Current.Server.MapPath(data.FilePath);

                using (var image = Image.FromFile(path))
                {
                    using (var m = new MemoryStream())
                    {
                        image.Save(m, image.RawFormat);
                        byte[] imageBytes = m.ToArray();

                        // Convert byte[] to Base64 String
                        var base64String = Convert.ToBase64String(imageBytes);
                        var outputModel = new CommonResponseModel { Data = base64String, Message = new List<KeyValue>() };
                        return Request.CreateResponse(HttpStatusCode.OK, outputModel);
                    }
                }
            }
            return Request.CreateResponse(HttpStatusCode.NotFound, "The document does not exist or you do not have sufficient permission to access it.");
        }


        [HttpGet]
        [Route("GetActivityListByPBTemplateId/{id}")]
        public async Task<HttpResponseMessage> GetActivityListByPBTemplateId(int id)
        {
            var data = _activityViewModelService.GetActivityListByPBTemplateId(id);
            if (data.IsError)
            {
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }
        //raj- to get the details of the activity
        [HttpGet]
        [Route("GetActivityDetailsByPBTemplateId/{id}")]
        public async Task<HttpResponseMessage> GetActivityDetailsByPBTemplateId(int id)
        {
            var data = _activityViewModelService.GetActivityDetailsByPBTemplateId(id);
            if (data.IsError)
            {
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }

        [HttpGet]
        [Authorize(Roles = "Player")]
        [Route("GetActivityReport")]
        public async Task<HttpResponseMessage> GetActivityReport([FromUri] ActivityReportFilterParam_Player filterParam)
        {
            var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            filterParam.RequestingUserId = user.UserId;
            var data = _activityViewModelService.GetActivityReport(filterParam);

            if (data.IsError)
            {
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }

        [HttpGet]
        [Route("GetActivityMeasurementTypesDll/{id}")]
        public async Task<HttpResponseMessage> GetActivityMeasurementTypesDll(int id)
        {
            var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);

            var data = _activityViewModelService.GetActivityMeasurementTypesDll(id);

            if (data.IsError)
            {
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }

        [HttpPost]
        [Route("SuggestActivityDropMessage")]
        public async Task<HttpResponseMessage> SuggestActivityDropMessage(SuggestActivityDropMessageModel model)
        {
            var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var response = new CommonResponseModel() { IsError = true };
            if (model == null)
            {
                var errorresult = new CommonResponseModel
                {
                    IsError = true,
                    Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Empty data" } }
                };
                return Request.CreateResponse(HttpStatusCode.BadRequest, errorresult);
            }

            if (!ModelState.IsValid)
            {
                var errorresult = new CommonResponseModel
                {
                    IsError = true,
                    Message = CommonHelper.GetModelStateError(ModelState)
                };
                return Request.CreateResponse(HttpStatusCode.BadRequest, errorresult);
            }
            var adminMail = WebConfigurationManager.AppSettings["AdminMail"];
            string templateBody = CommonHelper.RenderPartial("~/Views/EmailTemplates/Common/SuggestActivityDropMessage.cshtml", model);
            _emailService.SendEmail(user.UserEmail, adminMail, model.Subject, templateBody, user.UserEmail, null, null);

            response.IsError = false;
            response.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Your message has been successfully sent." } };
            return Request.CreateResponse(HttpStatusCode.OK, response);
        }

        static bool IsValidUri(string urlString)
        {
            try
            {
                new Uri(urlString);
                return true;
            }
            catch
            {
                return false;
            }
        }
        //sp.ActivityBuilder.GetMeasurementTypes

        #region File Component
        private string GetDeserializedFileName(MultipartFileData fileData)
        {
            var fileName = GetFileName(fileData);
            return JsonConvert.DeserializeObject(fileName).ToString();
        }
        public string GetFileName(MultipartFileData fileData)
        {
            if (fileData == null)
                return string.Empty;
            var FileName = fileData.Headers.ContentDisposition.FileName.Replace("&", "&amp;");
            return FileName;
        }
        // You could extract these two private methods to a separate utility class since
        // they do not really belong to a controller class but that is up to you
        private MultipartFormDataStreamProvider GetMultipartProvider()
        {

            var uploadFolder = "~/App_Data/Tmp/FileUploads"; // you could put this to web.config
            var root = HttpContext.Current.Server.MapPath(uploadFolder);
            Directory.CreateDirectory(root);
            return new MultipartFormDataStreamProvider(root);
        }
        #endregion





    }
}
