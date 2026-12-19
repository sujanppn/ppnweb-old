using Elmah;
using Newtonsoft.Json;
using PPN.API.Helper;
using PPN.API.Providers;
using PPN.API.ViewModel;
using PPN.Entities.Models.User;
using PPN.Service.User;
using Repository.Pattern.UnitOfWork;
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Net.Http;
using System.Threading;
using System.Threading.Tasks;
using System.Web;
using System.Web.Configuration;
using System.Web.Hosting;
using PPN.Entities.StoredProcedures.Models.Org;
using PPN.Entities.StoredProcedures.Models.Library;
using NReco.VideoConverter;
using PPN.Entities.Helper;

namespace PPN.API.ViewModelService
{
    public interface IUserLibraryViewModelService
    {
        Task<CommonResponseModel> GetLibraryFiles(int userId);
        Task<CommonResponseModel> GetLibraryFiles();
        Task<CommonResponseModel> ProfileVideoLinkUpdate(ProfileVideoLinksInputViewModel model);
        Task<CommonResponseModel> GetUserProfileVideos(int? userId, int? sportsId = 0, Guid? userguid = null);
        Task<CommonResponseModel> GetUserProfileImages(int? userId = 0, int? sportsId = 0, Guid? userguid = null);
        Task<CommonResponseModel> SetProfilePrimaryVideo(int id, int? orgId, int? userId = 0);
        Task<CommonResponseModel> DeleteLibraryFiles(int id, int? orgId, int? userId = 0);
        Task<CommonResponseModel> DeleteLeagueBracketImage(int id);
        // ProfileVideoLinkUpdate
        Task<CommonResponseModel> GetLibraryFilesForProfile(int userId);
        Task<CommonResponseModel> GetLibraryFilesForProfile();
        Task<CommonResponseModel> GetPublicLibraryFiles(int userId);
        Task<CommonResponseModel> GetPublicLibraryFiles();
        CommonResponseModel SaveLibraryFile(HttpContent httpContent, string type = "");
        CommonResponseModel SaveBracketFile(HttpContent httpContent, string type = "");
        Task<CommonResponseModel> GetLibraryFileByGuid(Guid guid);
        string GetUserLibraryFilePath(string code);
        string GetUserLibraryVideoPath(string code);
        Task<CommonResponseModel> GetUserProfileImagesV2(ProfileImageVideo_InputModel model);
        Task<CommonResponseModel> GetUserProfileVideosV2(ProfileImageVideo_InputModel model);
        Task<CommonResponseModel> GetLeagueBracketImages(int? seasonId = 0);
        Task<CommonResponseModel> GetCoachMySpace();
        Task<CommonResponseModel> GetVideoCategory(int? orgId, int? sportsId);
        Task<CommonResponseModel> GetUserVideoList(UserVideoListGetModel model);

        CommonResponseModel RenamePlayerUploadedImages(UserImageRenameModel model);
        CommonResponseModel RenamePlayerUploadedVideo(UserVideoRenameModel model);
    }

    public class UserLibraryViewModelService : IUserLibraryViewModelService
    {
        private readonly IUserLibraryService _userLibraryService;
        private readonly IBracketLibraryService _bracketLibraryService;
        private readonly IUserInfoService _userInfoService;
        private readonly IFileUploadProvider _fileUploadProvider;
        private readonly IUnitOfWorkAsync _unitOfWorkAsync;
        private readonly CustomUserManager _userManager;

        public UserLibraryViewModelService(IUserLibraryService userLibraryService, IBracketLibraryService bracketLibraryService, IUserInfoService userInfoService, IFileUploadProvider fileUploadProvider,
            IUnitOfWorkAsync unitOfWorkAsync)
        {
            _userLibraryService = userLibraryService;
            _bracketLibraryService = bracketLibraryService;
            _userInfoService = userInfoService;
            _fileUploadProvider = fileUploadProvider;
            _unitOfWorkAsync = unitOfWorkAsync;
            _userManager = Startup.UserManagerFactory();
        }

        private List<UserLibraryViewModel> EntityToViewModelMapper(IEnumerable<UserLibrary> model)
        {
            return model.Select(x => new UserLibraryViewModel()
            {
                FileName = x.FileName,
                FileGuid = x.FileGuid,
                FileType = x.FileType,
                IsPublic = x.IsPublic,
                ShowInProfile = x.ShowInProfile,
                UserLibraryId = x.UserLibraryId
            }).ToList();
        }

        public async Task<CommonResponseModel> GetLibraryFiles(int userId)
        {
            var result = new CommonResponseModel();

            var data = _userLibraryService.GetUserLibraryFiles(userId);

            result.Data = this.EntityToViewModelMapper(data);
            return result;
        }

        public async Task<CommonResponseModel> GetLibraryFiles()
        {
            var result = new CommonResponseModel();
            var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name ?? string.Empty);
            var userId = user == null ? 0 : user.UserId;

            return await this.GetLibraryFiles(userId);
        }

        public async Task<CommonResponseModel> ProfileVideoLinkUpdate(ProfileVideoLinksInputViewModel model)
        {
            var result = new CommonResponseModel();
            var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name ?? string.Empty);

            var userId = user.UserId;
            if (model.UserId.HasValue && model.UserId > 0)
            {
                userId = model.UserId ?? 0;
            }


            if (model.SportsId == 0 || model.SportsId == null)
            {
                int getSportsId = 0;
                string orgName = "";
                _userLibraryService.GetSportsIdAndNameOfOrganization(model.OrgId, ref getSportsId, ref orgName);
                model.SportsId = getSportsId;
            }

            if (!String.IsNullOrEmpty(model.FileUrl))
            {

                var urlFileCount = _userLibraryService.Queryable().Count(x => x.UserId == userId && x.FileType == "V" && x.SportsId == model.SportsId && x.IsUrl == true && x.DeletedDate == null);
                // If videos are URL type, then allow maximum 400 URL video types
                if (urlFileCount >= 400)
                {
                    result.IsError = true;
                    result.Message = new List<KeyValue> { new KeyValue { Key = "", Value = String.Format("Maximum {0} video file URL's are allowed to upload", 400) } };
                    return result;
                }
            }

            /*  This section is not required because this method is for uploading URL only, not physical video files.
            var count = _userLibraryService.Queryable().Count(x => x.UserId == userId && x.FileType == "V" && x.SportsId == model.SportsId && x.IsUrl == null && x.DeletedDate == null);
            // If videos are Physical Files (not URL's) then allow upto 20 physical files   -- NormalUserMaxFileAllowed = 20 is set
            if (count >= CommonHelper.NormalUserMaxFileAllowed())
            {
                result.IsError = true;
                result.Message = new List<KeyValue> { new KeyValue { Key = "", Value = String.Format("Video upload limit reached. Maximum {0} video files are allowed to upload", CommonHelper.NormalUserMaxFileAllowed()) } };
                return result;
            }
            */

            if (model.UserId != null && model.UserId > 0)
            {
                var inputModel = new CheckAllowEditPlayerProfileInputModel
                {
                    UserId = Convert.ToInt32(model.UserId),
                    RequestingUserId = user.UserId,
                    OrganizationId = Convert.ToInt32(model.OrgId ?? 0),
                    AllowEditPlayerProfile = false
                };
                _userInfoService.CheckAllowEditPlayerProfile(ref inputModel);
                if (inputModel.AllowEditPlayerProfile != true)
                {
                    result.IsError = true;
                    result.Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.PermissionMessage() } };
                    return result;
                }
            }

            if (model.UserLibraryId <= 0)
            {
                var data = new UserLibrary();
                data.IsUrl = true;
                data.IsPublic = true;
                data.ShowInProfile = true;
                data.FileTitle = model.FileTitle;
                data.FileCategoryId = model.CategoryId;
                data.FileUrl = model.FileUrl;
                data.Description = model.Description;
                data.SportsId = model.SportsId;
                data.FileType = "V";
                data.OrgId = model.OrgId;
                data.CreatedDate = DateTime.UtcNow;
                if (model.UserId != null && model.UserId > 0)
                {
                    data.UserId = Convert.ToInt32(model.UserId);
                }
                else
                {
                    data.UserId = user.UserId;
                }
                data.CreatedBy = user.UserId;
                data.DisplayOrder = model.DisplayOrder ?? 1;
                data.FileGuid = Guid.NewGuid();
                _userLibraryService.Insert(data);
                _unitOfWorkAsync.SaveChanges();
                return result;
            }

            {
                var data = _userLibraryService.Find(model.UserLibraryId);
                if (data == null || data.DeletedDate != null)
                {
                    result.IsError = true;
                    result.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Record not found " } };
                    return result;
                }
                data.FileUrl = model.FileUrl;
                data.UpdatedDate = DateTime.UtcNow;
                data.FileTitle = model.FileTitle;
                _userLibraryService.Update(data);
                _unitOfWorkAsync.SaveChanges();
            }

            return result;
        }

        public async Task<CommonResponseModel> GetUserProfileVideos(int? userId = 0, int? sportsId = 0, Guid? userguid = null)
        {
            try
            {
                if (userguid.HasValue)
                {
                    var useridfromGuid = _userInfoService.Query(x => x.UserCode == userguid).Select().FirstOrDefault();
                    if (useridfromGuid != null)
                        userId = Convert.ToInt32(useridfromGuid.Id);
                }

                var result = new CommonResponseModel();
                if (userId == null || userId <= 0)
                {

                    var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name ?? string.Empty);
                    if (user != null)
                    {
                        userId = user.UserId;
                    }
                }
                if (userId == null || userId <= 0)
                {
                    result.IsError = true;
                    result.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "No User found." } };
                    return result;
                }
                var rooturl = UtilityHelpers.GetAppSettings("ApiURL");
                var data = _userLibraryService.GetUserLibraryProfileVideos(Convert.ToInt32(userId), Convert.ToInt32(sportsId), rooturl);

                result.Data = data;
                return result;

            }
            catch (Exception ex)
            {
                var errorResponse = new CommonResponseModel
                {
                    IsError = true,
                    Message = new List<KeyValue> { new KeyValue() { Key = "InnerException", Value = CommonHelper.ExceptionMessage() } }
                };
                ErrorSignal.FromCurrentContext().Raise(ex);
                return errorResponse;
            }
        }

        public async Task<CommonResponseModel> GetUserProfileVideosV2(ProfileImageVideo_InputModel model)
        {
            try
            {
                if (model.UserGuid.HasValue)
                {
                    var useridfromGuid = _userInfoService.Query(x => x.UserCode == model.UserGuid).Select().FirstOrDefault();
                    if (useridfromGuid != null)
                        model.UserId = Convert.ToInt32(useridfromGuid.Id);
                }

                var result = new CommonResponseModel();
                if (model.UserId == null || model.UserId <= 0)
                {
                    var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name ?? string.Empty);
                    if (user != null)
                    {
                        model.UserId = user.UserId;
                    }
                }
                if (model.UserId == null || model.UserId <= 0)
                {
                    result.IsError = true;
                    result.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "No User found." } };
                    return result;
                }
                var rooturl = UtilityHelpers.GetAppSettings("ApiURL");

                var input = new ProfileImageVideo_SpInputModel
                {
                    RootUrl = rooturl,
                    UserId = model.UserId ?? 0,
                    SportsId = model.SportsId,
                    PageNumber = model.PageNumber,
                    PageSize = model.PageSize
                };
                var data = _userLibraryService.GetUserLibraryProfileVideosV2(input);

                result.Data = data;
                return result;

            }
            catch (Exception ex)
            {
                var errorResponse = new CommonResponseModel
                {
                    IsError = true,
                    Message = new List<KeyValue> { new KeyValue() { Key = "InnerException", Value = CommonHelper.ExceptionMessage() } }
                };
                ErrorSignal.FromCurrentContext().Raise(ex);
                return errorResponse;
            }
        }

        public async Task<CommonResponseModel> GetUserProfileImages(int? userId = 0, int? sportsId = 0, Guid? userguid = null)
        {

            var rooturl = UtilityHelpers.GetAppSettings("ApiURL");
            if (userguid.HasValue)
            {
                var useridfromGuid = _userInfoService.Query(x => x.UserCode == userguid).Select().FirstOrDefault();
                if (useridfromGuid != null)
                    userId = Convert.ToInt32(useridfromGuid.Id);
            }

            var result = new CommonResponseModel();
            if (userId == null || userId <= 0)
            {

                var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name ?? string.Empty);
                if (user != null)
                {
                    userId = user.UserId;
                }
            }
            if (userId == null || userId <= 0)
            {
                result.IsError = true;
                result.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "No User found." } };
                return result;
            }
            var data = _userLibraryService.GetUserLibraryProfileImages(Convert.ToInt32(userId), Convert.ToInt32(sportsId), rooturl);
            result.Data = data;
            return result;
        }

        public async Task<CommonResponseModel> GetUserProfileImagesV2(ProfileImageVideo_InputModel model)
        {

            var rooturl = UtilityHelpers.GetAppSettings("ApiURL");
            if (model.UserGuid.HasValue)
            {
                var useridfromGuid = _userInfoService.Query(x => x.UserCode == model.UserGuid).Select().FirstOrDefault();
                if (useridfromGuid != null)
                    model.UserId = Convert.ToInt32(useridfromGuid.Id);
            }

            var result = new CommonResponseModel();
            if (model.UserId == null || model.UserId <= 0)
            {

                var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name ?? string.Empty);
                if (user != null)
                {
                    model.UserId = user.UserId;
                }
            }
            if (model.UserId == null || model.UserId <= 0)
            {
                result.IsError = true;
                result.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "No User found." } };
                return result;
            }

            var input = new ProfileImageVideo_SpInputModel
            {
                RootUrl = rooturl,
                UserId = model.UserId ?? 0,
                SportsId = model.SportsId,
                PageNumber = model.PageNumber,
                PageSize = model.PageSize
            };

            var data = _userLibraryService.GetUserLibraryProfileImagesV2(input);
            result.Data = data;
            return result;
        }

        public async Task<CommonResponseModel> GetLeagueBracketImages(int? seasonId = 0)
        {
            var rooturl = UtilityHelpers.GetAppSettings("ApiURL");
            var result = new CommonResponseModel();

            var data = _bracketLibraryService.GetBracketLibraryImages(Convert.ToInt32(seasonId), rooturl);
            var output = new List<BracketLibraryForPublicModel>();
            if(data != null)
            {
                foreach(var item in data)
                {
                    var bracketLibraryForPublic = new BracketLibraryForPublicModel()
                    {
                        FilePath = item.FilePath,
                        BracketLibraryId = item.BracketLibraryId,
                        FileName = item.FileName,
                        FileType = item.FileType,
                        FileExtension = item.FileExtension,
                        MimeType = item.MimeType,
                        FileUrl = item.FileUrl,
                        IsUrl = item.IsUrl,
                        ThumbnailPath = item.ThumbnailPath,
                        CreatedDate = item.CreatedDate,
                        UpdatedDate = item.UpdatedDate,
                        FileTitle = item.FileTitle,
                        Description = item.Description
                    };
                    output.Add(bracketLibraryForPublic);
                }
            }
            result.Data = output;
            return result;
        }


        public async Task<CommonResponseModel> SetProfilePrimaryVideo(int id, int? orgId, int? userId = 0)
        {
            var result = new CommonResponseModel();
            var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name ?? string.Empty);
            var data = _userLibraryService.Find(id);
            if (data == null || data.DeletedDate != null)
            {
                result.IsError = true;
                result.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Record not found " } };
                return result;
            }
            if (data.UserId != user.UserId)
            {
                if (orgId != null && orgId >= 0)
                {
                    var model = new CheckAllowEditPlayerProfileInputModel
                    {
                        UserId = data.UserId,
                        RequestingUserId = user.UserId,
                        OrganizationId = Convert.ToInt32(orgId),
                        AllowEditPlayerProfile = false
                    };
                    _userInfoService.CheckAllowEditPlayerProfile(ref model);
                    if (model.AllowEditPlayerProfile != true)
                    {
                        result.IsError = true;
                        result.Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.PermissionMessage() } };
                        return result;
                    }

                }
                else
                {

                    if (userId != null && userId > 0)
                    {
                        var model = new CheckAllowEditPlayerProfileInputModel
                        {
                            UserId = userId ?? 0,
                            RequestingUserId = user.UserId,
                            AllowEditPlayerProfile = false
                        };
                        _userInfoService.CheckAllowEditPlayerProfile(ref model);
                    }
                    else
                    {
                        result.IsError = true;
                        result.Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.PermissionMessage() } };
                        return result;
                    }
                }

            }
            data.IsPrimary = true;
            data.UpdatedDate = DateTime.UtcNow;
            _userLibraryService.Update(data);
            var existingprimay = _userLibraryService.Queryable()
                    .Where(x => x.UserId == data.UserId && x.IsPrimary == true && x.UserLibraryId != data.UserLibraryId)
                    .ToList();
            foreach (var item in existingprimay)
            {
                item.IsPrimary = false;
                _userLibraryService.Update(item);

            }
            _unitOfWorkAsync.SaveChanges();
            return result; ;

        }

        public async Task<CommonResponseModel> DeleteLibraryFiles(int id, int? orgId, int? userId = 0)
        {
            var result = new CommonResponseModel();
            var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name ?? string.Empty);
            var data = _userLibraryService.Find(id);
            if (data == null || data.DeletedDate != null)
            {
                result.IsError = true;
                result.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Record not found " } };
                return result;
            }
            if (data.UserId != user.UserId)
            {
                if (orgId != null && orgId >= 0)
                {
                    var model = new CheckAllowEditPlayerProfileInputModel
                    {
                        UserId = data.UserId,
                        RequestingUserId = user.UserId,
                        OrganizationId = Convert.ToInt32(orgId),
                        AllowEditPlayerProfile = false
                    };
                    _userInfoService.CheckAllowEditPlayerProfile(ref model);
                    if (model.AllowEditPlayerProfile != true)
                    {
                        result.IsError = true;
                        result.Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.PermissionMessage() } };
                        return result;
                    }

                }
                else
                {
                    if (userId != null && userId > 0)
                    {
                        var model = new CheckAllowEditPlayerProfileInputModel
                        {
                            UserId = userId ?? 0,
                            RequestingUserId = user.UserId,
                            OrganizationId = Convert.ToInt32(orgId),
                            AllowEditPlayerProfile = false,
                        };
                        _userInfoService.CheckAllowEditPlayerProfile(ref model);
                    }
                    else
                    {
                        result.IsError = true;
                        result.Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.PermissionMessage() } };
                        return result;
                    }
                }

            }
            if (data.IsUrl != true)
            {
                try
                {
                    var filePath = HttpContext.Current.Server.MapPath(data.FilePath);
                    var file = new FileInfo(filePath);
                    file.Delete();
                    if (!string.IsNullOrEmpty(data.ThumbnailPath))
                    {
                        try
                        {
                            var filePath2 = HttpContext.Current.Server.MapPath(data.ThumbnailPath);
                            var file2 = new FileInfo(filePath2);
                            file2.Delete();
                        }
                        catch (Exception ex)
                        {
                            ErrorSignal.FromCurrentContext().Raise(ex); ;
                        }


                    }

                }
                catch (Exception ex)
                {

                    ErrorSignal.FromCurrentContext().Raise(ex); ;
                }
            }
            _userLibraryService.Delete(data);
            _unitOfWorkAsync.SaveChanges();
            return result; ;
        }

        public async Task<CommonResponseModel> DeleteLeagueBracketImage (int id)
        {
            var result = new CommonResponseModel();
            var data = _bracketLibraryService.Find(id);
            if (data == null || data.DeletedDate != null)
            {
                result.IsError = true;
                result.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Record not found " } };
                return result;
            }
           
            if (data.IsUrl != true)
            {
                try
                {
                    var filePath = HttpContext.Current.Server.MapPath(data.FilePath);
                    var file = new FileInfo(filePath);
                    file.Delete();
                    if (!string.IsNullOrEmpty(data.ThumbnailPath))
                    {
                        try
                        {
                            var filePath2 = HttpContext.Current.Server.MapPath(data.ThumbnailPath);
                            var file2 = new FileInfo(filePath2);
                            file2.Delete();
                        }
                        catch (Exception ex)
                        {
                            ErrorSignal.FromCurrentContext().Raise(ex); ;
                        }


                    }

                }
                catch (Exception ex)
                {

                    ErrorSignal.FromCurrentContext().Raise(ex); ;
                }
            }
            _bracketLibraryService.Delete(data);
            _unitOfWorkAsync.SaveChanges();
            return result; ;
        }

        public async Task<CommonResponseModel> GetLibraryFilesForProfile(int userId)
        {
            var result = new CommonResponseModel();

            var data = _userLibraryService.GetUserProfileLibraryFiles(userId);
            result.Data = this.EntityToViewModelMapper(data);
            return result;
        }

        public async Task<CommonResponseModel> GetLibraryFilesForProfile()
        {
            var result = new CommonResponseModel();
            var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name ?? string.Empty);
            var userId = user == null ? 0 : user.UserId;

            return await this.GetLibraryFilesForProfile(userId);
        }

        public async Task<CommonResponseModel> GetPublicLibraryFiles(int userId)
        {
            var result = new CommonResponseModel();

            var data = _userLibraryService.GetUserPublicLibraryFiles(userId);
            result.Data = this.EntityToViewModelMapper(data);
            return result;
        }

        public async Task<CommonResponseModel> GetPublicLibraryFiles()
        {
            var result = new CommonResponseModel();
            var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name ?? string.Empty);
            var userId = user == null ? 0 : user.UserId;

            return await this.GetPublicLibraryFiles(userId);
        }
        public CommonResponseModel SaveLibraryFile(HttpContent httpContent, string type = "")
        {
            var outputModel = new CommonResponseModel() { IsError = false };

            var uploadedFilePath = string.Empty;
            var actualDocPath = string.Empty;
            var tempPath = "~/temp";
            var relativePath = "/Library/User/{UserId}/";
            var relativeThumbPath = "/Library/User/{UserId}/thumbnail/";
            //  var allowedExtensions = new string[] { ".jpg", ".mp4", ".mov", ".pdf", ".jpeg", ".png" };
            var allowedExtensions = CommonHelper.AllowedFileExtensions();
            if (type == "profileVideo")
            {
                allowedExtensions = CommonHelper.AllowedVideoExtensions();
            }

            var model = new UserLibrarySaveViewModel();
            var tempUserLibraryFile = string.Empty;
            var destinationLibraryFile = string.Empty;
            var user = _userInfoService.GetUserByName(Thread.CurrentPrincipal.Identity.Name);

            try
            {
                // var inputmodel = new UploadFileViewModel();
                var fileName = Guid.NewGuid().ToString();
                var categoryId = 0;
                var errorList = _fileUploadProvider.MultiPartContentParserFileWithModel(tempPath, fileName, allowedExtensions, httpContent, out model, 26214400);
                fileName = model.SavedFileName;
                categoryId = model.CategoryId ?? 0;
                if (model.UserId != null && model.UserId > 0 && model.UserId != user.UserId)
                {
                    var inputModel = new CheckAllowEditPlayerProfileInputModel
                    {
                        UserId = Convert.ToInt32(model.UserId),
                        RequestingUserId = user.UserId,
                        OrganizationId = Convert.ToInt32(model.OrgId ?? 0),
                        AllowEditPlayerProfile = false
                    };
                    _userInfoService.CheckAllowEditPlayerProfile(ref inputModel);
                    if (inputModel.AllowEditPlayerProfile != true)
                    {
                        errorList = new List<string> { CommonHelper.PermissionMessage() };

                    }
                }
                if (errorList == null)
                {

                    var saveModel = new UserLibrary();
                    if (model.UserLibraryId == 0)
                    {
                        saveModel.CreatedBy = user.UserId;
                        saveModel.CreatedDate = DateTime.UtcNow;
                        saveModel.FileExtension = Path.GetExtension(fileName);
                        saveModel.FileGuid = Guid.NewGuid();
                        saveModel.FileName = model.FileName;
                        saveModel.FileType = model.FileType;
                        saveModel.IsPublic = model.IsPublic;
                        saveModel.FileTitle = model.FileTitle;
                        saveModel.DisplayOrder = model.DisplayOrder ?? 1;
                        saveModel.ShowInProfile = model.ShowInProfile;
                        saveModel.SportsId = model.SportsId;
                        if (model.UserId != null && model.UserId > 0)
                        {
                            //To-do validation
                            saveModel.UserId = Convert.ToInt32(model.UserId);
                        }
                        else
                        {
                            saveModel.UserId = user.UserId;
                        }


                        saveModel.FileTitle = model.FileTitle;
                        saveModel.FileName = fileName;
                        saveModel.FileCategoryId = model.CategoryId;
                        saveModel.Description = model.Description;
                        if (type == "profileVideo")
                        {
                            saveModel.IsPublic = true;
                            saveModel.ShowInProfile = true;
                            saveModel.FileType = "V";
                            if (saveModel.FileExtension != ".mp4")
                            {
                                saveModel.FileExtension = ".mp4";
                                var ffMpeg = new FFMpegConverter();
                                var tempFilePath = HttpContext.Current.Server.MapPath(Path.Combine(tempPath, fileName));
                                fileName = fileName.Split('.').FirstOrDefault() + ".mp4";
                                var tempToFilePath = HttpContext.Current.Server.MapPath(Path.Combine(tempPath, fileName));
                                ffMpeg.ConvertMedia(tempFilePath, tempToFilePath, Format.mp4);
                                try
                                {
                                    File.Delete(tempFilePath);
                                }
                                catch (Exception e)
                                {
                                }
                            }
                        }
                        else if (type == "profileImage")
                        {
                            saveModel.IsPublic = true;
                            saveModel.ShowInProfile = true;
                            saveModel.FileType = "I";

                        }
                        if (type == "profileVideo")
                        {
                            var count = _userLibraryService.Queryable().Count(x => x.UserId == saveModel.UserId && x.FileType == saveModel.FileType && x.SportsId == saveModel.SportsId && x.IsUrl == null && x.DeletedDate == null);
                            if (count >= CommonHelper.NormalUserMaxFileAllowed())
                            {
                                outputModel.IsError = true;
                                outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = String.Format("Video upload limit reached. Maximum {0} video files are allowed to upload", CommonHelper.NormalUserMaxFileAllowed()) } };
                                return outputModel;
                            }
                        }
                    }
                    else
                    {
                        saveModel = _userLibraryService.GetUserLibraryFileById(model.UserLibraryId);
                        saveModel.UpdatedDate = DateTime.UtcNow;
                        saveModel.FileExtension = Path.GetExtension(fileName);
                        saveModel.FileName = model.FileName;
                        saveModel.FileType = model.FileType;
                        saveModel.IsPublic = model.IsPublic;
                        saveModel.ShowInProfile = model.ShowInProfile;


                        if (type == "profileVideo")
                        {
                            saveModel.IsPublic = true;
                            saveModel.ShowInProfile = true;
                            saveModel.FileType = "V";

                        }
                        else if (type == "profileImage")
                        {
                            saveModel.IsPublic = true;
                            saveModel.ShowInProfile = true;
                            saveModel.FileType = "I";

                        }
                    }
                    saveModel.MimeType = MimeMapping.GetMimeMapping(fileName);

                    tempUserLibraryFile = HttpContext.Current.Server.MapPath(Path.Combine(tempPath, fileName));
                    var file = new FileInfo(tempUserLibraryFile);
                    saveModel.FileSizeInBytes = file.Length;
                    relativePath = relativePath.Replace("{UserId}", saveModel.UserId.ToString());
                    relativeThumbPath = relativeThumbPath.Replace("{UserId}", saveModel.UserId.ToString());
                    var destinationRelativePath = Path.Combine(relativePath, fileName);
                    destinationLibraryFile = HttpContext.Current.Server.MapPath(destinationRelativePath);

                    saveModel.FilePath = destinationRelativePath;

                    var directory = Path.GetDirectoryName(destinationLibraryFile);
                    if (!Directory.Exists(directory))
                    {
                        Directory.CreateDirectory(directory);
                    }


                    File.Move(tempUserLibraryFile, destinationLibraryFile);

                    if (type == "profileVideo")
                    {
                        var ffMpeg = new FFMpegConverter();
                        saveModel.ThumbnailPath = relativeThumbPath + saveModel.FileGuid + ".jpg";
                        var tempthumpath = HostingEnvironment.MapPath(saveModel.ThumbnailPath);
                        var directorythumb = Path.GetDirectoryName(tempthumpath);
                        if (!Directory.Exists(directorythumb))
                        {
                            Directory.CreateDirectory(directorythumb);
                        }
                        ffMpeg.GetVideoThumbnail(HostingEnvironment.MapPath(saveModel.FilePath), tempthumpath);

                    }

                    _userLibraryService.SaveUserLibraryFile(saveModel);
                    var success = _unitOfWorkAsync.SaveChanges();
                    if (success == 1)
                    {
                        outputModel.Data = saveModel.FileGuid;
                    }
                    else
                    {
                        File.Delete(destinationLibraryFile);
                        outputModel.IsError = true;
                        outputModel.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Error occurred while saving." } };
                    }
                }
                else
                {
                    outputModel.IsError = true;
                    var errorModel = new List<KeyValue>();
                    foreach (var item in errorList)
                    {
                        errorModel.Add(new KeyValue() { Key = "", Value = item });
                    }
                    outputModel.Message = errorModel;
                }

                return outputModel;
            }
            catch (Exception ex)
            {
                if (File.Exists(tempUserLibraryFile))
                {
                    File.Delete(tempUserLibraryFile);
                }
                if (File.Exists(destinationLibraryFile))
                {
                    File.Delete(destinationLibraryFile);
                }
                ErrorSignal.FromCurrentContext().Raise(ex);
                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Error occurred while processing." } };
                return outputModel;
            }
        }

        public CommonResponseModel SaveBracketFile(HttpContent httpContent, string type = "")
        {
            var outputModel = new CommonResponseModel() { IsError = false };

            var uploadedFilePath = string.Empty;
            var actualDocPath = string.Empty;
            var tempPath = "~/temp";
            var relativePath = "/Library/Organization/{SeasonId}/";
            var relativeThumbPath = "/Library/Organization/{SeasonId}/thumbnail/";
            //  var allowedExtensions = new string[] { ".jpg", ".mp4", ".mov", ".pdf", ".jpeg", ".png" };
            var allowedExtensions = CommonHelper.AllowedFileExtensions();
            if (type == "profileVideo")
            {
                allowedExtensions = CommonHelper.AllowedVideoExtensions();
            }

            var model = new BracketLibrarySaveViewModel();
            var tempBracketLibraryFile = string.Empty;
            var destinationLibraryFile = string.Empty;
            var user = _userInfoService.GetUserByName(Thread.CurrentPrincipal.Identity.Name);

            try
            {
                // var inputmodel = new UploadFileViewModel();
                var fileName = Guid.NewGuid().ToString();
                var categoryId = 0;
                var errorList = _fileUploadProvider.BracketLibraryMultiPartContentParserFileWithModel(tempPath, fileName, allowedExtensions, httpContent, out model, 26214400);
                fileName = model.SavedFileName;
                categoryId = model.CategoryId ?? 0;
                
                if (errorList == null)
                {

                    var saveModel = new BracketLibrary();
                    if (model.BracketLibraryId == 0)
                    {
                        saveModel.CreatedBy = user.UserId;
                        saveModel.CreatedDate = DateTime.UtcNow;
                        saveModel.FileExtension = Path.GetExtension(fileName);
                        saveModel.FileGuid = Guid.NewGuid();
                        saveModel.FileName = model.FileName;
                        saveModel.FileType = model.FileType;
                        saveModel.IsPublic = model.IsPublic;
                        saveModel.FileTitle = model.FileTitle;
                        saveModel.DisplayOrder = model.DisplayOrder ?? 1;
                        saveModel.ShowInProfile = model.ShowInProfile;
                        saveModel.SportsId = model.SportsId;
                        saveModel.OrgId = model.OrgId;
                        saveModel.SeasonId = model.SeasonId;
                        if (model.UserId != null && model.UserId > 0)
                        {
                            //To-do validation
                            saveModel.UserId = Convert.ToInt32(model.UserId);
                        }
                        else
                        {
                            saveModel.UserId = user.UserId;
                        }


                        saveModel.FileTitle = model.FileTitle;
                        saveModel.FileName = fileName;
                        saveModel.FileCategoryId = model.CategoryId;
                        saveModel.Description = model.Description;
                        if (type == "bracketVideo")
                        {
                            saveModel.IsPublic = true;
                            saveModel.ShowInProfile = true;
                            saveModel.FileType = "V";
                            if (saveModel.FileExtension != ".mp4")
                            {
                                saveModel.FileExtension = ".mp4";
                                var ffMpeg = new FFMpegConverter();
                                var tempFilePath = HttpContext.Current.Server.MapPath(Path.Combine(tempPath, fileName));
                                fileName = fileName.Split('.').FirstOrDefault() + ".mp4";
                                var tempToFilePath = HttpContext.Current.Server.MapPath(Path.Combine(tempPath, fileName));
                                ffMpeg.ConvertMedia(tempFilePath, tempToFilePath, Format.mp4);
                                try
                                {
                                    File.Delete(tempFilePath);
                                }
                                catch (Exception e)
                                {
                                }
                            }
                        }
                        else if (type == "bracketImage")
                        {
                            saveModel.IsPublic = true;
                            saveModel.ShowInProfile = true;
                            saveModel.FileType = "I";

                        }
                        if (type == "bracketVideo")
                        {
                            var count = _bracketLibraryService.Queryable().Count(x => x.UserId == saveModel.UserId && x.FileType == saveModel.FileType && x.SportsId == saveModel.SportsId && x.IsUrl == null && x.DeletedDate == null);
                            if (count >= CommonHelper.NormalUserMaxFileAllowed())
                            {
                                outputModel.IsError = true;
                                outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = String.Format("Video upload limit reached. Maximum {0} video files are allowed to upload", CommonHelper.NormalUserMaxFileAllowed()) } };
                                return outputModel;
                            }
                        }
                    }
                    else
                    {
                        saveModel = _bracketLibraryService.GetBracketLibraryFileById(model.BracketLibraryId);
                        saveModel.UpdatedDate = DateTime.UtcNow;
                        saveModel.FileExtension = Path.GetExtension(fileName);
                        saveModel.FileName = model.FileName;
                        saveModel.FileType = model.FileType;
                        saveModel.IsPublic = model.IsPublic;
                        saveModel.ShowInProfile = model.ShowInProfile;


                        if (type == "bracketVideo")
                        {
                            saveModel.IsPublic = true;
                            saveModel.ShowInProfile = true;
                            saveModel.FileType = "V";

                        }
                        else if (type == "bracketImage")
                        {
                            saveModel.IsPublic = true;
                            saveModel.ShowInProfile = true;
                            saveModel.FileType = "I";

                        }
                    }
                    saveModel.MimeType = MimeMapping.GetMimeMapping(fileName);

                    tempBracketLibraryFile = HttpContext.Current.Server.MapPath(Path.Combine(tempPath, fileName));
                    var file = new FileInfo(tempBracketLibraryFile);
                    saveModel.FileSizeInBytes = file.Length;
                    relativePath = relativePath.Replace("{SeasonId}", saveModel.SeasonId.ToString());
                    relativeThumbPath = relativeThumbPath.Replace("{SeasonId}", saveModel.SeasonId.ToString());
                    var destinationRelativePath = Path.Combine(relativePath, fileName);
                    destinationLibraryFile = HttpContext.Current.Server.MapPath(destinationRelativePath);

                    saveModel.FilePath = destinationRelativePath;

                    var directory = Path.GetDirectoryName(destinationLibraryFile);
                    if (!Directory.Exists(directory))
                    {
                        Directory.CreateDirectory(directory);
                    }


                    File.Move(tempBracketLibraryFile, destinationLibraryFile);

                    if (type == "profileVideo")
                    {
                        var ffMpeg = new FFMpegConverter();
                        saveModel.ThumbnailPath = relativeThumbPath + saveModel.FileGuid + ".jpg";
                        var tempthumpath = HostingEnvironment.MapPath(saveModel.ThumbnailPath);
                        var directorythumb = Path.GetDirectoryName(tempthumpath);
                        if (!Directory.Exists(directorythumb))
                        {
                            Directory.CreateDirectory(directorythumb);
                        }
                        ffMpeg.GetVideoThumbnail(HostingEnvironment.MapPath(saveModel.FilePath), tempthumpath);

                    }

                    _bracketLibraryService.SaveBracketLibraryFile(saveModel);
                    var success = _unitOfWorkAsync.SaveChanges();
                    if (success == 1)
                    {
                        outputModel.Data = saveModel.FileGuid;
                    }
                    else
                    {
                        File.Delete(destinationLibraryFile);
                        outputModel.IsError = true;
                        outputModel.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Error occurred while saving." } };
                    }
                }
                else
                {
                    outputModel.IsError = true;
                    var errorModel = new List<KeyValue>();
                    foreach (var item in errorList)
                    {
                        errorModel.Add(new KeyValue() { Key = "", Value = item });
                    }
                    outputModel.Message = errorModel;
                }

                return outputModel;
            }
            catch (Exception ex)
            {
                if (File.Exists(tempBracketLibraryFile))
                {
                    File.Delete(tempBracketLibraryFile);
                }
                if (File.Exists(destinationLibraryFile))
                {
                    File.Delete(destinationLibraryFile);
                }
                ErrorSignal.FromCurrentContext().Raise(ex);
                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Error occurred while processing." } };
                return outputModel;
            }
        }

        public CommonResponseModel RenamePlayerUploadedImages(UserImageRenameModel model)
        {
            var outputModel = new CommonResponseModel();

            if (model.UserId == null || model.UserId == 0)
            {
                model.UserId = CommonHelper.ReqUserId();
            }


            var inputModel = new CheckAllowEditPlayerProfileInputModel
            {
                UserId = Convert.ToInt32(model.UserId),
                RequestingUserId = CommonHelper.ReqUserId(),
                OrganizationId = Convert.ToInt32(model.OrgId ?? 0),
                AllowEditPlayerProfile = false
            };
            _userInfoService.CheckAllowEditPlayerProfile(ref inputModel);
            if (inputModel.AllowEditPlayerProfile != true)
            {
                var errorList = new List<string> { CommonHelper.PermissionMessage() };
                outputModel.IsError = true;
                var errorModel = new List<KeyValue>();
                foreach (var item in errorList)
                {
                    errorModel.Add(new KeyValue() { Key = "", Value = item });
                }
                outputModel.Message = errorModel;
                return outputModel;
            }

            var updateModel = _userLibraryService.GetUserLibraryFileById(model.UserLibraryId);
            updateModel.UpdatedDate = DateTime.UtcNow;
            updateModel.FileTitle = model.FileTitle;
            updateModel.Description = model.Description;

            _userLibraryService.SaveUserLibraryFile(updateModel);

            var success = _unitOfWorkAsync.SaveChanges();
            if (success == 1)
            {
                outputModel.Data = updateModel.FileGuid;
            }
            else
            {
                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Error occurred while saving." } };
            }
            return outputModel;
        }

        public CommonResponseModel RenamePlayerUploadedVideo(UserVideoRenameModel model)
        {
            var outputModel = new CommonResponseModel();

            if (model.UserId == null || model.UserId == 0)
            {
                model.UserId = CommonHelper.ReqUserId();
            }


            var inputModel = new CheckAllowEditPlayerProfileInputModel
            {
                UserId = Convert.ToInt32(model.UserId),
                RequestingUserId = CommonHelper.ReqUserId(),
                OrganizationId = Convert.ToInt32(model.OrgId ?? 0),
                AllowEditPlayerProfile = false
            };
            _userInfoService.CheckAllowEditPlayerProfile(ref inputModel);
            if (inputModel.AllowEditPlayerProfile != true)
            {
                var errorList = new List<string> { CommonHelper.PermissionMessage() };
                outputModel.IsError = true;
                var errorModel = new List<KeyValue>();
                foreach (var item in errorList)
                {
                    errorModel.Add(new KeyValue() { Key = "", Value = item });
                }
                outputModel.Message = errorModel;
                return outputModel;
            }

            var updateModel = _userLibraryService.GetUserLibraryFileById(model.UserLibraryId);
            updateModel.UpdatedDate = DateTime.UtcNow;
            updateModel.FileTitle = model.FileTitle;
            updateModel.Description = model.Description;
            updateModel.FileCategoryId = model.FileCategoryId;

            _userLibraryService.SaveUserLibraryFile(updateModel);

            var success = _unitOfWorkAsync.SaveChanges();
            if (success == 1)
            {
                outputModel.Data = updateModel.FileGuid;
            }
            else
            {
                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Error occurred while saving." } };
            }
            return outputModel;
        }

        public string GetUserLibraryFilePath(string code)
        {
            var user = _userInfoService.GetUserByName(Thread.CurrentPrincipal.Identity.Name ?? string.Empty);
            var userId = user == null ? 0 : user.UserId;
            var filePath = _userLibraryService.GetLibraryFileDocByCode(code, userId);
            if (!string.IsNullOrEmpty(filePath))
            {
                try
                {
                    return HttpContext.Current.Server.MapPath(filePath);
                }
                catch (Exception ex)
                {
                    ErrorSignal.FromCurrentContext().Raise(ex);
                    return string.Empty;
                }
            }
            else
            {
                return string.Empty;
            }
        }
        public string GetUserLibraryVideoPath(string code)
        {
            var user = _userInfoService.GetUserByName(Thread.CurrentPrincipal.Identity.Name ?? string.Empty);
            var userId = user == null ? 0 : user.UserId;
            var filePath = _userLibraryService.GetLibraryFileDocByCode(code, userId);
            return filePath;

        }
        public async Task<CommonResponseModel> GetLibraryFileByGuid(Guid guid)
        {
            var outputModel = new CommonResponseModel() { IsError = false };

            var user = _userInfoService.GetUserByName(Thread.CurrentPrincipal.Identity.Name ?? string.Empty);
            var userId = user == null ? 0 : user.UserId;
            outputModel.Data = _userLibraryService.GetUserLibraryFileByGuid(guid);

            return outputModel;
        }

        public async Task<CommonResponseModel> GetCoachMySpace()
        {
            var outputModel = new CommonResponseModel() { IsError = false };
            try
            {
                var user = _userInfoService.GetUserByName(Thread.CurrentPrincipal.Identity.Name ?? string.Empty);
                var data = _userLibraryService.GetCoachSpace(user.UserId);
                outputModel.Data = data;
                return outputModel;
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Error occurred while processing." } };
            }
            return outputModel;
        }


        public async Task<CommonResponseModel> GetVideoCategory(int? orgId, int? sportsId)
        {
            var outputModel = new CommonResponseModel() { IsError = false };
            try
            {
                var userId = 0;
                var user = _userInfoService.GetUserByName(Thread.CurrentPrincipal.Identity.Name ?? string.Empty);
                if (user != null)
                {
                    userId = user.UserId;
                }
                var model = new VideoCategoryModel()
                {
                    OrganizationId = orgId,
                    PageNumber = null,
                    PageSize = null,
                    RequestingUserId = userId,
                    SearchText = "",
                    ShowAll = true,
                    SportsId = sportsId
                };
                var data = _userLibraryService.GetVideoCategory(model);
                outputModel.Data = data;
                return outputModel;
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Error occurred while processing." } };
            }
            return outputModel;
        }

        public async Task<CommonResponseModel> GetUserVideoList(UserVideoListGetModel model)
        {
            var outputModel = new CommonResponseModel() { IsError = false };
            var userId = 0;
            var requestingUserId = 0;

            try
            {
                var user = _userInfoService.GetUserByName(Thread.CurrentPrincipal.Identity.Name ?? string.Empty);

                if (user != null && user.UserId > 0)
                {
                    userId = user.UserId;
                    requestingUserId = user.UserId;
                }

                if (model.UserId.HasValue && model.UserId > 0)
                {
                    userId = model.UserId ?? 0;
                }
                if (model.Guid.HasValue)
                {
                    var useridfromGuid = _userInfoService.Query(x => x.UserCode == model.Guid).Select().FirstOrDefault();
                    if (useridfromGuid != null)
                        userId = Convert.ToInt32(useridfromGuid.Id);
                }

                if (user == null && model.UserId.HasValue && model.UserId > 0)
                {
                    requestingUserId = model.UserId ?? 0;
                }
                var inputModel = new UserLibraryGetInputModel()
                {
                    FileCategoryId = model.FileCategoryId ?? 0,
                    FileType = "V",
                    OrganizationId = model.OrgId,
                    PageNumber = model.PageNumber ?? 0,
                    PageSize = model.PageSize ?? 0,
                    RequestingUserId = requestingUserId,
                    UserId = userId,
                    SearchText = model.SearchText,
                    ShowAll = model.ShowAll ?? false,
                    SportsId = model.SportsId,
                    GetVideosOfYear = model.GetVideosOfYear,
                    GetVideosOfMonth = model.GetVideosOfMonth
                };
                var data = _userLibraryService.UserLibraryVideoGetList(inputModel);

                var temp = new List<UserLibrary>();
                foreach (var item in data.Item1)
                {
                    if (!string.IsNullOrEmpty(item.FilePath))
                    {
                        item.FilePath = item.FilePath.Replace("~", "");
                        item.FilePath = model.RootUrl + item.FilePath;
                        if (!string.IsNullOrEmpty(item.ThumbnailPath))
                            item.ThumbnailPath = model.RootUrl + item.ThumbnailPath;
                    }
                    if (item.IsUrl == null)
                        item.IsUrl = false;
                    if (item.IsUrl == true)
                    {
                        item.ThumbnailPath = YoutubeHelper.GetYouTubeThumbnail(item.FileUrl);

                    }
                    // temp.Add(item);
                }
                //return temp;
                outputModel.Data = data.Item1;
                outputModel.Pagination = data.Item2;
                // outputModel.
                return outputModel;
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = ex.Message.ToString() } };
            }
            return outputModel;
        }

    }
}