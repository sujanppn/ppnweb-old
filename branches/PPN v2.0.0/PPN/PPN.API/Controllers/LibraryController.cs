using System;
using System.Collections.Generic;
using System.IO;
using System.Net;
using System.Net.Http;
using System.Net.Http.Headers;
using System.Threading.Tasks;
using System.Web;
using System.Web.Http;
using PPN.API.Helper;
using PPN.API.ViewModel;
using PPN.API.ViewModelService;
using PPN.Entities.Models.User;

namespace PPN.API.Controllers
{
    [RoutePrefix("api/Library")]
    public class LibraryController : BaseApiController
    {
        private readonly IUserLibraryViewModelService _userLibraryViewModelService;
        private readonly IGeneralFileViewModelService _generalFileViewModelService;
        public LibraryController(IUserLibraryViewModelService userLibraryViewModelService, IGeneralFileViewModelService generalFileViewModelService)
        {
            _userLibraryViewModelService = userLibraryViewModelService;
            _generalFileViewModelService = generalFileViewModelService;
        }

        [HttpGet]
        [Route("File")]
        public async Task<HttpResponseMessage> File()
        {
            var data = await _userLibraryViewModelService.GetLibraryFiles();

            if (data.IsError)
            {
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }

        [HttpPost]
        [Authorize]
        [Route("ProfileVideoLinkUpdate")]
        public async Task<HttpResponseMessage> ProfileVideoLinkUpdate(ProfileVideoLinksInputViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var response = await _userLibraryViewModelService.ProfileVideoLinkUpdate(model);
            if (response.IsError)
            {
                return Request.CreateResponse(HttpStatusCode.BadRequest, response);
            }
            return Request.CreateResponse(HttpStatusCode.OK, response);
        }

        [HttpPost]
        [Authorize]
        [Route("SaveProfileVideo")]
        public async Task<HttpResponseMessage> SaveProfileVideo()
        {

            var response = _userLibraryViewModelService.SaveLibraryFile(Request.Content, "profileVideo");

            if (response.IsError)
            {
                return Request.CreateResponse(HttpStatusCode.BadRequest, response);
            }
            return Request.CreateResponse(HttpStatusCode.OK, response);
        }
        [HttpPost]
        [Authorize]
        [Route("SaveProfileImage")]
        public async Task<HttpResponseMessage> SaveProfileImage()
        {
            var response = _userLibraryViewModelService.SaveLibraryFile(Request.Content, "profileImage");

            if (response.IsError)
            {
                return Request.CreateResponse(HttpStatusCode.BadRequest, response);
            }
            return Request.CreateResponse(HttpStatusCode.OK, response);
        }

        [HttpPost]
        [Authorize]
        [Route("SaveLeagueBracketImage")]
        public async Task<HttpResponseMessage> SaveLeagueBracketImage()
        {
            var response = _userLibraryViewModelService.SaveBracketFile(Request.Content, "bracketImage");

            if (response.IsError)
            {
                return Request.CreateResponse(HttpStatusCode.BadRequest, response);
            }
            return Request.CreateResponse(HttpStatusCode.OK, response);
        }

        [HttpPost]
        [Authorize]
        [Route("RenameProfileImage")]
        public async Task<HttpResponseMessage> RenameProfileImage(UserImageRenameModel model)
        {
            var response = _userLibraryViewModelService.RenamePlayerUploadedImages(model);
            if (response.IsError)
            {
                return Request.CreateResponse(HttpStatusCode.BadRequest, response);
            }
            return Request.CreateResponse(HttpStatusCode.OK, response);
        }

        [HttpPost]
        [Authorize]
        [Route("RenameProfileVideo")]
        public async Task<HttpResponseMessage> RenameProfileVideo(UserVideoRenameModel model)
        {
            var response = _userLibraryViewModelService.RenamePlayerUploadedVideo(model);
            if (response.IsError)
            {
                return Request.CreateResponse(HttpStatusCode.BadRequest, response);
            }
            return Request.CreateResponse(HttpStatusCode.OK, response);
        }

        [HttpDelete]
        [Route("DeleteLibraryFiles/{id}")]
        public async Task<HttpResponseMessage> DeleteLibraryFiles(int id)
        {
            var data = await _userLibraryViewModelService.DeleteLibraryFiles(id, null);
            if (data.IsError)
            {
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }

        [HttpDelete]
        [Route("DeleteLeagueBracketImage/{id}")]
        public async Task<HttpResponseMessage> DeleteLeagueBracketImage(int id)
        {
            var data = await _userLibraryViewModelService.DeleteLeagueBracketImage(id);
            if (data.IsError)
            {
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }


        [HttpDelete]
        [Route("DeleteLibraryFiles")]
        public async Task<HttpResponseMessage> DeleteLibraryFiles([FromUri]IdOrgIdModel model)
        {
            var data = await _userLibraryViewModelService.DeleteLibraryFiles(Convert.ToInt32(model.Id), model.OrgId, model.UserId);
            if (data.IsError)
            {
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }


        [HttpGet]
        [Route("GetMyProfileVideos/{sportsId}")]
        public async Task<HttpResponseMessage> GetMyProfileVideos(int sportsId)
        {
            var data = await _userLibraryViewModelService.GetUserProfileVideos(null, sportsId);
            if (data.IsError)
            {
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }

        [HttpGet]
        [Route("GetMyProfileVideosV2")]
        public async Task<HttpResponseMessage> GetMyProfileVideosV2([FromUri] ProfileImageVideo_InputModel model)
        {
            var data = await _userLibraryViewModelService.GetUserProfileVideosV2(model);
            if (data.IsError)
            {
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }

        [HttpGet]
        [Route("GetUserProfileImages/{sportsId}")]
        public async Task<HttpResponseMessage> GetUserProfileImages(int sportsId)
        {
            var data = await _userLibraryViewModelService.GetUserProfileImages(null, sportsId);
            if (data.IsError)
            {
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }

        [HttpGet]
        [Route("GetUserProfileImagesV2")]
        public async Task<HttpResponseMessage> GetUserProfileImagesV2([FromUri] ProfileImageVideo_InputModel model)
        {
            var data = await _userLibraryViewModelService.GetUserProfileImagesV2(model);
            if (data.IsError)
            {
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }


        [AllowAnonymous]
        [HttpGet]
        [Route("GetUserProfileVideosByGuid/{guid}/{sportsId}")]
        public async Task<HttpResponseMessage> GetUserProfileVideosByGuid(Guid guid, int sportsId)
        {
            var data = await _userLibraryViewModelService.GetUserProfileVideos(null, sportsId, guid);
            if (data.IsError)
            {
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }

        [AllowAnonymous]
        [HttpGet]
        [Route("GetUserProfileImagesByGuid/{guid}/{sportsId}")]
        public async Task<HttpResponseMessage> GetUserProfileImagesByGuid(Guid guid, int sportsId)
        {
            var data = await _userLibraryViewModelService.GetUserProfileImages(null, sportsId, guid);
            if (data.IsError)
            {
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }

        [HttpGet]
        [Route("GetUserProfileVideos/{userId}/{sportsId}")]
        public async Task<HttpResponseMessage> GetUserProfileVideos(int userId, int sportsId)
        {
            var data = await _userLibraryViewModelService.GetUserProfileVideos(userId, sportsId);
            if (data.IsError)
            {
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }

        [HttpGet]
        [Route("GetUserProfileImagesByUserId/{userId}/{sportsId}")]
        public async Task<HttpResponseMessage> GetUserProfileImagesByUserId(int userId, int sportsId)
        {
            var data = await _userLibraryViewModelService.GetUserProfileImages(userId, sportsId);
            if (data.IsError)
            {
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }

        [HttpGet]
        [Route("GetLeagueBracketImagesBySeasonId/{seasonId}")]
        public async Task<HttpResponseMessage> GetLeagueBracketImagesBySeasonId(int seasonId)
        {
            var data = new CommonResponseModel();
            if (seasonId == 0)
            {
                data.IsError = true;
                data.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Please select any season" } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            data = await _userLibraryViewModelService.GetLeagueBracketImages(seasonId);
            if (data.IsError)
            {
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }

        [HttpGet]
        [Route("PlayVideo/{guid}")]
        public HttpResponseMessage PlayVideo(string guid)
        {
            var data = _userLibraryViewModelService.GetUserLibraryVideoPath(guid);
            RangeHeaderValue rangeHeader = Request.Headers.Range;
            return PlayVideo(data, rangeHeader);
        }


        [HttpGet]
        [Route("SetProfilePrimaryVideo/{id}")]
        public async Task<HttpResponseMessage> SetProfilePrimaryVideo(int id)
        {
            var data = await _userLibraryViewModelService.SetProfilePrimaryVideo(id, null);

            if (data.IsError)
            {
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }

        [HttpGet]
        [Route("SetAsProfileVideoImage")]
        public async Task<HttpResponseMessage> SetAsProfileVideoImage([FromUri]IdOrgIdModel model)
        {
            var data = await _userLibraryViewModelService.SetProfilePrimaryVideo(Convert.ToInt32(model.Id), model.OrgId,model.UserId);

            if (data.IsError)
            {
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }



        [HttpGet]
        [Route("File/{id}")]
        public async Task<HttpResponseMessage> File(int id)
        {
            var data = await _userLibraryViewModelService.GetLibraryFiles(id);

            if (data.IsError)
            {
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }

        [HttpPost]
        [Authorize]
        [Route("SaveLibraryFile")]
        public async Task<HttpResponseMessage> SaveLibraryFile()
        {
            var response = _userLibraryViewModelService.SaveLibraryFile(Request.Content);
            if (response.IsError)
            {
                return Request.CreateResponse(HttpStatusCode.BadRequest, response);
            }
            return Request.CreateResponse(HttpStatusCode.OK, response);
        }

        [HttpGet]
        [Route("DownloadUserLibraryFile/{id}")]
        public async Task<HttpResponseMessage> DownloadUserLibraryFile(string id)
        {

            var contractFilePath = _userLibraryViewModelService.GetUserLibraryFilePath(id);
            contractFilePath = _generalFileViewModelService.GetCopiedFile(contractFilePath);

            if (!string.IsNullOrEmpty(contractFilePath) && System.IO.File.Exists(contractFilePath))
            {
                HttpResponseMessage result = new HttpResponseMessage(HttpStatusCode.OK);
                var stream = new FileStream(contractFilePath, FileMode.Open);
                result.Content = new StreamContent(stream);
                result.Content.Headers.ContentDisposition = new ContentDispositionHeaderValue("Attachment")
                {
                    FileName = Path.GetFileName(contractFilePath)
                };
                result.Content.Headers.ContentType = new MediaTypeHeaderValue("application/octet-stream");
                return result;
            }
            var errorResponse = new CommonResponseModel { IsError = true, Message = new List<KeyValue> { new KeyValue { Key = "", Value = "The document does not exist or you do not have sufficient permission to access it." } } };
            return Request.CreateResponse(HttpStatusCode.NotFound, errorResponse);
        }



        private MultipartFormDataStreamProvider GetMultipartProvider()
        {

            var uploadFolder = "~/App_Data/Tmp/FileUploads"; // you could put this to web.config
            //var uploadFolder = "";
            var root = HttpContext.Current.Server.MapPath(uploadFolder);
            Directory.CreateDirectory(root);
            return new MultipartFormDataStreamProvider(root);
        }

        // Use this as kendo proxyURL for IE9, Safari, iosChrome etc which do not support local file saving directly
        [Route("DownloadPdfReport")]
        [HttpPost]
        public HttpResponseMessage DownloadPdfReport([FromBody]FileData file)
        {
            var data = Convert.FromBase64String(file.Base64);

            var result = new HttpResponseMessage(HttpStatusCode.OK)
            {
                Content = new StreamContent(new MemoryStream(data))
            };

            result.Content.Headers.ContentType = new MediaTypeHeaderValue(file.ContentType);

            result.Content.Headers.ContentDisposition = new ContentDispositionHeaderValue("attachment")
            {
                FileName = file.FileName
            };

            return result;
        }

        [HttpGet]
        [Route("GetMySpace")]
        public async Task<HttpResponseMessage> GetMySpace()
        {

            var response = _userLibraryViewModelService.GetCoachMySpace();
            //if (response.IsError)
            //{
            //    return Request.CreateResponse(HttpStatusCode.BadRequest, response);
            //}
            return Request.CreateResponse(HttpStatusCode.OK, response);


        }
        [AllowAnonymous]
        [Route("GetVideoCategory")]
        [HttpGet]
        public async Task<HttpResponseMessage> GetVideoCategory([FromUri] VideoCategoryViewModel model)
        {
            var data = await _userLibraryViewModelService.GetVideoCategory(model.OrgId, model.SportId);
            if (!data.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, data);
            return Request.CreateResponse(HttpStatusCode.BadRequest, data);
        }

        [Route("GetUserProfileVideosV2")]
        [HttpGet]
        public async Task<HttpResponseMessage> GetUserProfileVideosV2([FromUri]UserVideoListGetModel model)
        {
            var rooturl = UtilityHelpers.GetAppSettings("ApiURL");
            model.RootUrl = rooturl;
            var data = await _userLibraryViewModelService.GetUserVideoList(model);
            if (!data.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, data);
            return Request.CreateResponse(HttpStatusCode.BadRequest, data);
        }

        [AllowAnonymous]
        [Route("GetUserProfileVideosByGuidV2")]
        [HttpGet]
        public async Task<HttpResponseMessage> GetUserProfileVideosByGuidV2([FromUri]UserVideoListGetModel model)
        {
            var rooturl = UtilityHelpers.GetAppSettings("ApiURL");
            model.RootUrl = rooturl;
            var data = await _userLibraryViewModelService.GetUserVideoList(model);
            if (!data.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, data);
            return Request.CreateResponse(HttpStatusCode.BadRequest, data);
        }

    }
}
