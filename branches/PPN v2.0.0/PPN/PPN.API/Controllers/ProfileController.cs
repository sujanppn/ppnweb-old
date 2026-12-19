using System;
using System.Collections.Generic;
using System.Drawing.Imaging;
using System.IO;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Net.Http.Headers;
using System.Threading;
using System.Threading.Tasks;
using System.Web;
using System.Web.Configuration;
using System.Web.Http;
using Elmah;
using Microsoft.AspNet.Identity;
using Newtonsoft.Json;
using PPN.API.Helper;
using PPN.API.Models;
using PPN.API.ViewModel;
using PPN.API.ViewModelService;
using PPN.Entities.Models;
using PPN.Entities.Models.Sports;
using PPN.Entities.Models.User;
using PPN.Entities.StoredProcedures.Models;
using PPN.Entities.StoredProcedures.Models.User;
using PPN.Service;
using PPN.Service.Lookups;
using PPN.Service.Measurement;
using PPN.Service.Organization;
using PPN.Service.Sports;
using PPN.Service.User;
using Repository.Pattern.UnitOfWork;
using PPN.Entities.StoredProcedures.Models.Team;
using PPN.Entities.StoredProcedures.Models.Sports;
using System.ComponentModel.DataAnnotations;
using PPN.Entities.StoredProcedures.Models.Org;
using System.Drawing;

namespace PPN.API.Controllers
{
    //  [Authorize(Roles = "Player" + "," + "Coach"+","+"Parent")]
    [Authorize]
    [RoutePrefix("api/Profile")]
    public class ProfileController : BaseApiController
    {
        private readonly IUnitOfWorkAsync _unitOfWorkAsync;
        private readonly IUserProfileService _userProfileService;
        private readonly IAddressService _addressService;
        private readonly IFamilyInfoService _familyInfoService;
        private readonly IAcademicInfoService _academicInfoService;
        private readonly IPreviousTeamService _previousTeamService;
        private readonly IPlayerCollegeChoiceService _playerCollegeChoiceService;
        private readonly IUserAgentService _userAgentService;
        private readonly IUserDocService _userDocService;
        private readonly IPlayerPositionService _playerPositionService;
        private readonly IPlayerDraftService _playerDraftService;
        private readonly IPlayerHitterTypeService _playerHitterTypeService;
        private readonly IHitterTypeService _hitterTypeService;
        private readonly IPositionService _positionService;
        private readonly ISportsTypeService _sportsTypeService;
        private readonly IDocSharedWithService _docSharedWithService;
        private readonly IPlayerDominantSideService _playerDominantSideService;
        private readonly ISportsDominantPlaceService _sportsDominantPlaceService;
        private readonly IPreviousPositionService _previousPositionService;
        private readonly IAvailableStateService _availableStateService;
        private readonly IUserUnavailableNoteService _userUnavailableNoteService;
        private readonly CustomUserManager _userManager;
        private readonly IOrgInvitationService _orgInvitationService;
        private readonly IOrganizationInfoService _organizationInfoService;
        private readonly IDocumentTypeService _documentTypeService;
        private readonly INotificationViewModelService _notificationViewModelService;
        private readonly IUserInfoService _userInfoService;
        private readonly IGuardianViewModelService _guardianViewModelService;
        private readonly IPlayerSettingViewModelService _playerSettingViewModelService;
        private readonly IBioCategoryService _bioCategoryService;
        private readonly IOrganizationViewModelService _organizationViewModelService;
        private readonly IProfileViewModelService _profileViewModelService;
        public ProfileController(IUnitOfWorkAsync unitOfWorkAsync, ISportsTypeService sportsTypeService, IUserProfileService userProfileService, IAddressService addressService, IFamilyInfoService familyInfoService, IAcademicInfoService academicInfoService, IPreviousTeamService previousTeamService,
            IPlayerCollegeChoiceService playerCollegeChoiceService, IUserAgentService userAgentService, IUserDocService userDocService, IPlayerPositionService playerPositionService, IPlayerDraftService playerDraftService, IPlayerHitterTypeService playerHitterTypeService, IHitterTypeService hitterTypeService, IPositionService positionService, IDocSharedWithService docSharedWithService, IPlayerDominantSideService playerDominantSideService,
            ISportsDominantPlaceService sportsDominantPlaceService, IPreviousPositionService previousPositionService, IAvailableStateService availableStateService, IUserUnavailableNoteService userUnavailableNoteService, IOrgInvitationService orgInvitationService, IOrganizationInfoService organizationInfoService, IDocumentTypeService documentTypeService,
            INotificationViewModelService notificationViewModelService, IUserInfoService userInfoService, IGuardianViewModelService guardianViewModelService, IPlayerSettingViewModelService playerSettingViewModelService,
            IBioCategoryService bioCategoryService, IOrganizationViewModelService organizationViewModelService, IProfileViewModelService profileViewModelService
            )
        {
            _unitOfWorkAsync = unitOfWorkAsync;
            _userProfileService = userProfileService;
            _addressService = addressService;
            _familyInfoService = familyInfoService;
            _academicInfoService = academicInfoService;
            _previousTeamService = previousTeamService;
            _playerCollegeChoiceService = playerCollegeChoiceService;
            _userAgentService = userAgentService;
            _userDocService = userDocService;
            _playerPositionService = playerPositionService;
            _playerDraftService = playerDraftService;
            _playerHitterTypeService = playerHitterTypeService;
            _hitterTypeService = hitterTypeService;
            _positionService = positionService;
            _sportsTypeService = sportsTypeService;
            _docSharedWithService = docSharedWithService;
            _playerDominantSideService = playerDominantSideService;
            _sportsDominantPlaceService = sportsDominantPlaceService;
            _previousPositionService = previousPositionService;
            _availableStateService = availableStateService;
            _userUnavailableNoteService = userUnavailableNoteService;
            _orgInvitationService = orgInvitationService;
            _organizationInfoService = organizationInfoService;
            _documentTypeService = documentTypeService;
            _notificationViewModelService = notificationViewModelService;
            _userInfoService = userInfoService;
            _guardianViewModelService = guardianViewModelService;
            _userManager = Startup.UserManagerFactory();
            _playerSettingViewModelService = playerSettingViewModelService;
            _bioCategoryService = bioCategoryService;
            _organizationViewModelService = organizationViewModelService;
            _profileViewModelService = profileViewModelService;
        }
        #region UserProfile
        [HttpGet]
        [Route("GetPlayerSportsJson")]
        public async Task<HttpResponseMessage> GetPlayerSportsJson([FromUri] int? userId = 0)
        {
            var model = new CommonResponseModel();
            //var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            //  var _userId = user.UserId;
            var reqUserId = CommonHelper.ReqUserId();
            var _userId = CommonHelper.ReqUserId();
            if (userId > 0)
            {
                _userId = userId ?? 0;
            }

            var rolesJson = string.Empty;
            _userProfileService.GetPlayerSportsJson(_userId, reqUserId, ref rolesJson);
            try
            {
                model.Data = JsonConvert.DeserializeObject(rolesJson);
                model.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Success" } };
            }
            catch (Exception ex)
            {
                model.IsError = true;
                model.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = CommonHelper.ExceptionMessage() } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, model);
            }
            return Request.CreateResponse(HttpStatusCode.OK, model);
        }

        [HttpGet]
        [Route("GetBasicInitialInfo")]
        public async Task<IHttpActionResult> GetBasicInitialInfo()
        {
            var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var userProfile = _userProfileService.Query(x => x.UserId == user.UserId && x.DeletedDate == null).Include(x => x.AvailableState).Include(x => x.WeightUnit).Select().FirstOrDefault();
            var uri = WebConfigurationManager.AppSettings["ApiURL"];
            var userModel = new CompulsoryProfileModel()
            {
                Email = user.UserEmail,
                FirstName = user.FirstName,
                LastName = user.LastName,
            };
            userModel.IsPaidMember = true;
            if (userProfile == null) return Ok(userModel);
            var curDate = DateTime.UtcNow;
            var userUnavailableNote = _userUnavailableNoteService.Query(x => x.UserId == user.UserId && x.ToDate >= curDate).Include(x => x.AvailableState).Select().OrderBy(x => x.CreatedDate).LastOrDefault();
            userModel.DateOfBirth = userProfile.BirthDate;
            userModel.Ethnicity = userProfile.EthnicityId;
            userModel.Gender = userProfile.Gender;
            userModel.HighSchoolGraduation = userProfile.HighSchoolGraduation;
            userModel.ProfileVideoURL = userProfile.ProfileVideoURL;
            if (!string.IsNullOrEmpty(userProfile.ProfileVideoPath))
                userModel.HasProfileVideoPath = true;
            userModel.SSNumber = userProfile.SocialSecurityNumber;
            userModel.UserProfileImage = string.IsNullOrEmpty(userProfile.UserProfileImage) ? (string)null : uri + userProfile.UserProfileImage;
            if (userUnavailableNote != null)
            {
                userModel.UserAbsence = new UserAvailabilityModel()
                {
                    AvailabilityId = userUnavailableNote.AvailableId ?? 0,
                    EndDate = userUnavailableNote.ToDate,
                    Note = userUnavailableNote.Remarks,
                    StartDate = userUnavailableNote.FromDate
                };
                if (curDate >= userUnavailableNote.FromDate && curDate <= userUnavailableNote.ToDate)
                {
                    userModel.AvailableState = userUnavailableNote.AvailableState.AvailState;
                    userModel.UnAvailabilityNote = userUnavailableNote.Remarks;
                }
                else
                {
                    userModel.AvailableState = "Available";
                    userModel.UnAvailabilityNote = string.Empty;
                }
            }

            else
            {
                userModel.AvailableState = "Available";
                userModel.UnAvailabilityNote = string.Empty;
            }
            userModel.SportsId = userProfile.SportsId;
            userModel.HeightFeet = userProfile.Height / 12;
            userModel.HeightInch = userProfile.Height % 12;
            userModel.Weight = userProfile.Weight;
            userModel.WeightUnit = userProfile.WeightUnitId;
            userModel.DailyCalorieTarget = userProfile.DailyCalorie;
            userModel.PhoneNumber = userProfile.PhoneNumber;
            userModel.CellNumber = userProfile.CellNumber;
            if (userProfile.WeightUnit != null)
            {
                userModel.WeightUnitShortName = userProfile.WeightUnit.ShortName;
                userModel.WeightUnitName = userProfile.WeightUnit.UnitName;
            }

            userModel.Guardians = _familyInfoService.Query(x => x.UserId == user.UserId && x.UseAsGuardian == true && x.DeletedDate == null).Select(x => new GuardianModel()
            {
                GuardianEmail = x.Email,
                GuardianName = x.FirstName + " " + x.LastName,
                GuardianId = x.FamilyInfoId,
                ReceiveNotification = x.ReceiveNotification,
                UserId = x.UserId,
                Relation = x.Relation.RelationShip
            }).ToList();

            var address =
                _addressService.Query(x =>
                        x.IsActive && x.DeletedDate == null && x.UserId == user.UserId && x.OrganizationId == null &&
                        x.AddressType == (int)(CommonEnums.AddressType.Mailing)).Include(x => x.StateProvince).Select().FirstOrDefault();
            if (address != null)
            {
                userModel.StateId = address.StateId;
                if (address.StateProvince != null)
                    userModel.StateName = address.StateProvince.StateName;
                userModel.City = address.City;
                userModel.CountryId = address.CountryId;
            }


            return Ok(userModel);
        }


        [HttpPost]
        [Route("UpdateProfileVideo")]
        public async Task<HttpResponseMessage> UpdateProfileVideo()
        {
            var uploadedFileInfo = new List<FileInfo>();
            var serverFileNameList = new List<string>();
            try
            {
                var data = new CommonResponseModel();
                if (!Request.Content.IsMimeMultipartContent())
                {
                    data = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Unsupported Media Type" } }, IsError = true };
                    return Request.CreateResponse(HttpStatusCode.UnsupportedMediaType, data);
                }
                var multipartProviderHelper = new MultipartProviderHelper();
                var provider = multipartProviderHelper.GetMultipartProvider();
                var result = await Request.Content.ReadAsMultipartAsync(provider);
                var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                var relativePath = "~/UserMedia/" + user.UserCode + "/ProfileVideo";
                var userDocPath = HttpContext.Current.Server.MapPath(relativePath);
                var currentFile = result.FileData.FirstOrDefault();
                if (currentFile == null)
                {
                    data = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = "No Video found" } }, IsError = true };
                    return Request.CreateResponse(HttpStatusCode.BadRequest, data);
                }
                var originalFileName = GetDeserializedFileName(currentFile);
                string mimeType = UtilityHelpers.GetContentType(originalFileName);
                var extension = Path.GetExtension(originalFileName);
                var uploadedFileInfoitem = new FileInfo(currentFile.LocalFileName);

                var serverFileName = Guid.NewGuid() + extension;
                var actualDocPath = userDocPath + "/" + serverFileName;
                if (!Directory.Exists(userDocPath))
                {
                    Directory.CreateDirectory(userDocPath);
                }
                uploadedFileInfoitem.CopyTo(actualDocPath, true);
                uploadedFileInfo.Add(uploadedFileInfoitem);
                serverFileNameList.Add(serverFileName);
                uploadedFileInfoitem.Delete();

                var userprofile = _userProfileService.Query(x => x.UserId == user.UserId && x.DeletedDate == null).Select().FirstOrDefault();
                if (!string.IsNullOrEmpty(userprofile.ProfileVideoPath))
                {
                    try
                    {
                        var oldFileInfoMapPath = HttpContext.Current.Server.MapPath(userprofile.ProfileVideoPath);
                        var oldFileInfo = new FileInfo(oldFileInfoMapPath);
                        oldFileInfo.Delete();
                    }
                    catch (Exception ex)
                    {

                    }

                }
                userprofile.ProfileVideoPath = relativePath + "/" + serverFileName;
                _userProfileService.Update(userprofile);
                _unitOfWorkAsync.SaveChanges();
                return Request.CreateResponse(HttpStatusCode.OK, data);
            }
            catch (Exception ex)
            {
                var data = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "Exception", Value = CommonHelper.ExceptionMessage() } }, IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
        }

        [HttpGet]
        [Route("GetVideo/{userId}")]
        public HttpResponseMessage GetVideo(int userId)
        {
            //TO-Do permission/ get video by userid
            string msgType = string.Empty, msgText = string.Empty;
            //  var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var reqUserId = CommonHelper.ReqUserId();
            var videopath = _userProfileService.GetById(reqUserId).ProfileVideoPath;
            if (string.IsNullOrEmpty(videopath))
            {
                var returndata = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "No Video found", Value = msgText } }, IsError = true };
                return Request.CreateResponse(HttpStatusCode.Unauthorized, returndata);
            }
            var data = new object();
            if (msgType == "ERROR")
            {
                var returndata = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = msgText } }, IsError = true };
                return Request.CreateResponse(HttpStatusCode.Unauthorized, returndata);
            }

            var rangeHeader = base.Request.Headers.Range;
            return PlayVideo(videopath, rangeHeader);
        }

        [HttpGet]
        [Route("GetPlayerVideo/{userId}")]
        public HttpResponseMessage GetPlayerVideo(int userId)
        {
            //TO-Do permission/ get video by userid
            string msgType = string.Empty, msgText = string.Empty;
            // var currentUser = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var videopath = _userProfileService.GetById(userId).ProfileVideoPath;
            if (string.IsNullOrEmpty(videopath))
            {
                var returndata = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "No Video found", Value = msgText } }, IsError = true };
                return Request.CreateResponse(HttpStatusCode.Unauthorized, returndata);
            }

            var data = new object();
            if (msgType == "ERROR")
            {
                var returndata = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = msgText } }, IsError = true };
                return Request.CreateResponse(HttpStatusCode.Unauthorized, returndata);
            }

            RangeHeaderValue rangeHeader = base.Request.Headers.Range;
            return PlayVideo(videopath, rangeHeader);
        }
        [AllowAnonymous]
        [HttpGet]
        [Route("GetPlayerVideoByGuid/{userGuid}")]
        public HttpResponseMessage GetPlayerVideoByGuid(Guid userGuid)
        {
            //TO-Do permission/ get video by userid
            string msgType = string.Empty, msgText = string.Empty;
            var user = _userInfoService.Query(x => x.UserCode == userGuid).Select().FirstOrDefault();
            var videopath = _userProfileService.GetById(user.UserId).ProfileVideoPath;
            if (string.IsNullOrEmpty(videopath))
            {
                var returndata = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "No Video found", Value = msgText } }, IsError = true };
                return Request.CreateResponse(HttpStatusCode.Unauthorized, returndata);
            }

            var data = new object();
            if (msgType == "ERROR")
            {
                var returndata = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = msgText } }, IsError = true };
                return Request.CreateResponse(HttpStatusCode.Unauthorized, returndata);
            }

            RangeHeaderValue rangeHeader = base.Request.Headers.Range;
            return PlayVideo(videopath, rangeHeader);
        }
        [HttpPost]
        [Route("SaveProfileVideoUrl")]
        public async Task<HttpResponseMessage> SaveProfileVideoUrl(StringModel model)
        {
            try
            {
                var reqUserId = CommonHelper.ReqUserId();
                // var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                var userProfile = _userProfileService.Query(x => x.UserId == reqUserId && x.DeletedDate == null).Select().FirstOrDefault();

                var videoPath = userProfile.ProfileVideoPath;
                userProfile.ProfileVideoURL = model.URL;
                if (!string.IsNullOrEmpty(userProfile.ProfileVideoURL))
                {
                    userProfile.ProfileVideoPath = string.Empty;
                }
                _userProfileService.Update(userProfile);
                _unitOfWorkAsync.SaveChanges();

                //Delete actual video from the videoPath
                var physicalPath = HttpContext.Current.Server.MapPath(videoPath);
                if (File.Exists(physicalPath))
                {
                    File.Delete(physicalPath);
                }

                var data = new CommonResponseModel();
                return Request.CreateResponse(HttpStatusCode.OK, data);
            }
            catch (Exception ex)
            {
                var data = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "Exception", Value = CommonHelper.ExceptionMessage() } }, IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
        }

        [HttpPost]
        [Route("SaveInitialProfile")]
        public async Task<HttpResponseMessage> SaveInitialProfile(CompulsoryProfileModel model)
        {
            // To-Do Check Validation parent child case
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

            if (model.WeightUnit != 10)
            {
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(model)));
                model.WeightUnit = 10;
            }
            try
            {
                model.FirstName = model.FirstName.Trim();
                model.LastName = model.LastName.Trim();
                if (model.Ethnicity <= 0)
                    model.Ethnicity = null;
                var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                var userId = user.UserId;
                if (model.UserId.HasValue && model.UserId > 0)
                {
                    userId = model.UserId ?? 0;
                    if (model.UserId != user.UserId)
                    {
                        user = await _userManager.FindByEmailAsync(model.Email);

                        if (!ParentCoachEditPermissionCheck(model.UserId ?? 0, user.UserId))
                        {
                            var errorresult = new CommonResponseModel
                            {
                                IsError = true,
                                Message = new List<KeyValue> { new KeyValue() { Key = "", Value = CommonHelper.PermissionMessage() } }
                            };
                            return Request.CreateResponse(HttpStatusCode.BadRequest, errorresult);
                        }

                    }
                }
                _unitOfWorkAsync.BeginTransaction();
                if (user.FirstName != model.FirstName || user.LastName != model.LastName)
                {
                    user.FirstName = model.FirstName;
                    user.LastName = model.LastName;
                    user.UpdatedDate = DateTime.UtcNow;
                    await _userManager.UpdateAsync(user);
                }
                var userProfile = _userProfileService.Query(x => x.UserId == userId && x.DeletedDate == null).Select().FirstOrDefault();
                model.HeightInch = model.HeightInch ?? 0;
                var isBiometricChanged = false;
                string imageUrl = null;
                if (!string.IsNullOrEmpty(model.UserProfileImage) && model.UserProfileImage.Length > 1000) // 976 is the length of blank image, 985 in Safari
                {
                    //convert base64 image to Image object and save to a location 
                    //var userImage = UtilityHelpers.ConvertToImage(model.UserProfileImage);
                    //const string fileName = "profile.jpg";
                    //var phyImageLocation = HttpContext.Current.Server.MapPath("~") + "//UserProfile//" + user.UserCode;
                    //if (!Directory.Exists(phyImageLocation))
                    //{
                    //    Directory.CreateDirectory(phyImageLocation);
                    //}

                    //try
                    //{
                    //    if (File.Exists(phyImageLocation + "//" + fileName))
                    //        File.Delete(phyImageLocation + "//" + fileName);
                    //    userImage.Save(phyImageLocation + "//" + fileName, ImageFormat.Jpeg);
                    //    imageUrl = "/UserProfile/" + user.UserCode + "/" + fileName;
                    //}
                    //catch (Exception ex)
                    //{
                    //    ErrorSignal.FromCurrentContext().Raise(ex);
                    //    ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(model)));
                    //}

                    byte[] bytes = Convert.FromBase64String(model.UserProfileImage);
                    using (MemoryStream ms = new MemoryStream(bytes))
                    {
                        // var userImage = Image.FromStream(ms);
                        Image userImage;
                        const string fileName = "profile.jpg";
                        var phyImageLocation = HttpContext.Current.Server.MapPath("~") + "//UserProfile//" + user.UserCode;
                        if (!Directory.Exists(phyImageLocation))
                        {
                            Directory.CreateDirectory(phyImageLocation);
                        }
                        try
                        {
                            if (File.Exists(phyImageLocation + "//" + fileName))
                                File.Delete(phyImageLocation + "//" + fileName);
                            byte[] bitmapData = new byte[model.UserProfileImage.Length];
                            bitmapData = Convert.FromBase64String(model.UserProfileImage);
                            using (var streamBitmap = new MemoryStream(bitmapData))
                            {
                                using (userImage = Image.FromStream(streamBitmap))
                                {
                                    if (userImage.Height > 300)
                                        userImage = UtilityHelpers.ResizeImage(userImage, 200, 200);
                                    userImage.Save(phyImageLocation + "//" + fileName, ImageFormat.Jpeg);
                                    imageUrl = "/UserProfile/" + user.UserCode + "/" + fileName;
                                }
                            }
                        }
                        catch (Exception ex)
                        {
                            ErrorSignal.FromCurrentContext().Raise(ex);
                            ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(model)));
                        }
                    }

                }
                if (userProfile == null)
                {
                    userProfile = new UserProfile()
                    {
                        UserId = userId,
                        BirthDate = model.DateOfBirth,
                        EthnicityId = model.Ethnicity,
                        Gender = model.Gender,
                        SocialSecurityNumber = model.SSNumber,
                        UserProfileImage = imageUrl,
                        SportsId = model.SportsId,
                        Height = model.HeightFeet * 12 + model.HeightInch,
                        Weight = model.Weight,
                        WeightUnitId = model.WeightUnit,
                        DailyCalorie = model.DailyCalorieTarget,
                        PhoneNumber = model.PhoneNumber,
                        CellNumber = model.CellNumber,
                        HighSchoolGraduation = model.HighSchoolGraduation,
                        FacebookURL = model.FacebookURL,
                        TwitterURL = model.TwitterURL,
                        InstagramURL = model.InstagramURL,
                        NCAANumber = model.NCAANumber,
                        LacrosseNumber = model.LacrosseNumber,
                        ShowEvaluation = model.ShowEvaluation ?? false
                    };
                    // if user availability is set null, default value will be available.
                    if (userProfile.AvailableId == null || userProfile.AvailableId == 0)
                    {
                        userProfile.AvailableId = _availableStateService.Query(x => x.IsActive && x.DeletedDate == null && x.AvailState == "Available").Select(x => x.AvailableId).FirstOrDefault();
                    }
                    _userProfileService.Insert(userProfile);
                }
                else
                {
                    userProfile.BirthDate = model.DateOfBirth;
                    userProfile.EthnicityId = model.Ethnicity;
                    userProfile.Gender = model.Gender;
                    userProfile.SocialSecurityNumber = model.SSNumber;
                    if (!string.IsNullOrEmpty(model.UserProfileImage) && model.UserProfileImage.Length > 1000) // 976 is the length of blank image
                    {
                        userProfile.UserProfileImage = imageUrl;
                    }
                    if (model.RemoveProfileImage == true)
                        userProfile.UserProfileImage = string.Empty;
                    userProfile.SportsId = model.SportsId;
                    if (userProfile.Height != model.HeightFeet * 12 + model.HeightInch || userProfile.Weight != model.Weight)
                        isBiometricChanged = true;
                    userProfile.Height = model.HeightFeet * 12 + model.HeightInch;
                    userProfile.Weight = model.Weight;
                    userProfile.WeightUnitId = model.WeightUnit;
                    userProfile.DailyCalorie = model.DailyCalorieTarget;
                    userProfile.PhoneNumber = model.PhoneNumber;
                    userProfile.CellNumber = model.CellNumber;
                    userProfile.HighSchoolGraduation = model.HighSchoolGraduation;
                    userProfile.FacebookURL = model.FacebookURL;
                    userProfile.TwitterURL = model.TwitterURL;
                    userProfile.InstagramURL = model.InstagramURL;
                    userProfile.NCAANumber = model.NCAANumber;
                    userProfile.LacrosseNumber = model.LacrosseNumber;
                    userProfile.ShowEvaluation = model.ShowEvaluation ?? false;
                    _userProfileService.Update(userProfile);
                }
                // Adding dynamic PlayerDominantSides as default Right side
                var existingDomSides = _playerDominantSideService.Query(x => x.IsActive && x.DeletedDate == null && x.UserId == userId && x.SportsDominantPlace.SportsId == model.SportsId).Select().ToList();
                if (existingDomSides.Count == 0)
                {
                    var sportsDomPlaces = _sportsDominantPlaceService.Query(x => x.IsActive && x.DeletedDate == null && x.SportsId == model.SportsId).Select(x => new DominantSideModel() { DominantPlaceId = x.DominantPlaceId, DominantPlaceName = x.DominantPlaceName }).ToList();
                    var addedDomSides = new List<PlayerDominantSide>();
                    foreach (var domPlace in sportsDomPlaces)
                    {
                        var dominantSide = new PlayerDominantSide()
                        {
                            CreatedBy = user.UserId,
                            CreatedDate = DateTime.UtcNow,
                            DominantPlaceId = domPlace.DominantPlaceId,
                            DominantType = "R",

                            IsActive = true,
                            UserId = userId
                        };
                        addedDomSides.Add(dominantSide);
                    }
                    _playerDominantSideService.InsertRange(addedDomSides);
                }
                //User Mailing Address
                {
                    var address = _addressService.Query(x => x.IsActive && x.DeletedDate == null && x.UserId == userId && x.OrganizationId == null &&
                        x.AddressType == (int)(CommonEnums.AddressType.Mailing)).Include(x => x.StateProvince).Select().FirstOrDefault();
                    if (address != null && model.StateId > 0)
                    {
                        address.StateId = model.StateId;
                        address.CountryId = model.CountryId ?? 1;
                        address.City = model.City;
                        address.UpdatedDate = DateTime.UtcNow;
                        _addressService.Update(address);
                    }
                    else if (model.StateId > 0)
                    {
                        var addressNew = new Address
                        {
                            CountryId = model.CountryId ?? 1,
                            StateId = model.StateId,
                            City = model.City,
                            UserId = userId,
                            AddressType = (int)(CommonEnums.AddressType.Mailing),
                            CreatedBy = user.UserId,
                            CreatedDate = DateTime.UtcNow,
                            IsActive = true
                        };
                        _addressService.Insert(addressNew);
                    }
                }
                _unitOfWorkAsync.SaveChanges();
                _unitOfWorkAsync.Commit();
                //--- To-Do
                if (isBiometricChanged)
                {


                    int heightBioCategoryId = 0, weightBioCategoryId = 0;
                    var heightWeightCats = _bioCategoryService.Query(x => (x.LookUpName == "bodyweight" || x.LookUpName == "height")).Select().ToList();
                    foreach (var bioCat in heightWeightCats)
                    {
                        switch (bioCat.LookUpName)
                        {
                            case "bodyweight":
                                weightBioCategoryId = bioCat.BioCategoryId;
                                break;
                            case "height":
                                heightBioCategoryId = bioCat.BioCategoryId;
                                break;
                        }
                    }
                    var bioModel = new BioMeasurementViewModel();
                    bioModel.MeasurementDate = DateTime.UtcNow;
                    bioModel.RequestingUserId = CommonHelper.ReqUserId();
                    bioModel.UserId = userId;

                    bioModel.BioMeasurementViewModelList = new List<BioMeasurementViewModel>();
                    bioModel.BioMeasurementViewModelList.Add(new BioMeasurementViewModel { BioCategoryId = heightBioCategoryId, BioMeasurementValue = userProfile.Height });
                    bioModel.BioMeasurementViewModelList.Add(new BioMeasurementViewModel { BioCategoryId = weightBioCategoryId, BioMeasurementValue = userProfile.Weight });

                    _playerSettingViewModelService.SaveBiometricInformation(bioModel, false);
                }

                //Check if any accepted invitations exist and assign user to Organization
                var invitations = _orgInvitationService.Query(x => x.InviteeEmail == user.UserEmail && x.InviteStatus == "A").Select().ToList();
                foreach (var invitation in invitations)
                {
                    var modelinput = new OrgInvitationUpdateModel { InvitationGuid = invitation.InvitationGuid };
                    _organizationInfoService.UpdateOrgInvitation(ref modelinput);
                }

                var result = new CommonResponseModel { IsError = false, Message = new List<KeyValue>() };
                return Request.CreateResponse(HttpStatusCode.OK, result);
            }
            catch (Exception ex)
            {
                _unitOfWorkAsync.Rollback();
                ErrorSignal.FromCurrentContext().Raise(ex);

                var exceptionResult = new CommonResponseModel();
                exceptionResult.IsError = true;
                if (ex is FormatException)
                {
                    exceptionResult.Message = new List<KeyValue> { new KeyValue() { Key = "InnerException", Value = CommonHelper.ExceptionMessage() } };
                }
                return Request.CreateResponse(HttpStatusCode.BadRequest, exceptionResult);
            }
        }

        public bool ParentCoachEditPermissionCheck(int userid, int reqUsel, int orgid = 0)
        {
            var inputmodel = new CheckAllowEditPlayerProfileInputModel
            {
                UserId = userid,
                RequestingUserId = reqUsel,
                OrganizationId = orgid,
                AllowEditPlayerProfile = false
            };
            _userInfoService.CheckAllowEditPlayerProfile(ref inputmodel);
            return inputmodel.AllowEditPlayerProfile;

        }


        [HttpPost]
        [Route("SavePublicProfile")]
        public async Task<HttpResponseMessage> SavePublicProfile(PublicProfileSaveModel model)
        {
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
            try
            {
                model.FirstName = model.FirstName.Trim();
                model.LastName = model.LastName.Trim();
                _unitOfWorkAsync.BeginTransaction();
                var reqUser = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                var user = _userManager.FindById(model.UserId.ToString());
                if (user == null)
                {
                    var errorresult = new CommonResponseModel
                    {
                        IsError = true,
                        Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "User not found" } }
                    };
                    return Request.CreateResponse(HttpStatusCode.BadRequest, errorresult);
                }
                if (user.UserId != reqUser.UserId)
                {
                    if (!ParentCoachEditPermissionCheck(user.UserId, reqUser.UserId, model.OrgId ?? 0))
                    {
                        var errorresult = new CommonResponseModel
                        {
                            IsError = true,
                            Message = new List<KeyValue> { new KeyValue() { Key = "", Value = CommonHelper.PermissionMessage() } }
                        };
                        return Request.CreateResponse(HttpStatusCode.BadRequest, errorresult);
                    }
                }

                if (user.FirstName != model.FirstName || user.LastName != model.LastName)
                {
                    user.FirstName = model.FirstName;
                    user.LastName = model.LastName;
                    user.UpdatedDate = DateTime.UtcNow;
                    await _userManager.UpdateAsync(user);
                }
                var userProfile = _userProfileService.Query(x => x.UserId == user.UserId && x.DeletedDate == null).Select().FirstOrDefault();
                model.HeightInch = model.HeightInch ?? 0;

                string imageUrl = null;
                if (!string.IsNullOrEmpty(model.UserProfileImage) && model.UserProfileImage.Length > 1000) // 976 is the length of blank image, 985 in Safari
                {
                    //convert base64 image to Image object and save to a location 
                    //var userImage = UtilityHelpers.ConvertToImage(model.UserProfileImage);
                    Image userImage;
                    const string fileName = "profile.jpg";
                    var phyImageLocation = HttpContext.Current.Server.MapPath("~") + "//UserProfile//" + user.UserCode;
                    if (!Directory.Exists(phyImageLocation))
                    {
                        Directory.CreateDirectory(phyImageLocation);
                    }
                    try
                    {
                        if (File.Exists(phyImageLocation + "//" + fileName))
                            File.Delete(phyImageLocation + "//" + fileName);
                        var bitmapData = new byte[model.UserProfileImage.Length];
                        bitmapData = Convert.FromBase64String(model.UserProfileImage);
                        using (var streamBitmap = new MemoryStream(bitmapData))
                        {
                            using (userImage = Image.FromStream(streamBitmap))
                            {

                                userImage = UtilityHelpers.ResizeImage(userImage, 202, 202);
                                userImage.Save(phyImageLocation + "//" + fileName, ImageFormat.Jpeg);
                                imageUrl = "/UserProfile/" + user.UserCode + "/" + fileName;
                            }
                        }
                    }
                    catch (Exception ex)
                    {
                        ErrorSignal.FromCurrentContext().Raise(ex);
                        ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(model)));
                    }
                }
                var isBiometricChanged = false;
                userProfile.BirthDate = model.DateOfBirth;
                if (!string.IsNullOrEmpty(model.UserProfileImage) && model.UserProfileImage.Length > 1000) // 976 is the length of blank image
                {
                    userProfile.UserProfileImage = imageUrl;
                }
                if (userProfile.Height != model.HeightFeet * 12 + model.HeightInch || userProfile.Weight != model.Weight)
                    isBiometricChanged = true;
                userProfile.Height = model.HeightFeet * 12 + model.HeightInch;
                userProfile.Weight = model.Weight;
                userProfile.PhoneNumber = model.PhoneNumber;
                userProfile.HighSchoolGraduation = model.HighSchoolGraduation;
                userProfile.UpdatedDate = DateTime.UtcNow;
                userProfile.FacebookURL = model.FacebookURL;
                userProfile.TwitterURL = model.TwitterURL;
                userProfile.InstagramURL = model.InstagramURL;
                userProfile.NCAANumber = model.NCAANumber;

                var userInfo = _userInfoService.Query(x => x.UserId == user.UserId && x.DeletedDate == null).Select().FirstOrDefault();
                userInfo.DontSendEmail = model.DontSendEmail ?? false;
                _userInfoService.Update(userInfo);

                _userProfileService.Update(userProfile);
                _unitOfWorkAsync.SaveChanges();
                _unitOfWorkAsync.Commit();
                //--- To-Do
                if (isBiometricChanged)
                {

                    int heightBioCategoryId = 0, weightBioCategoryId = 0;
                    var heightWeightCats = _bioCategoryService.Query(x => (x.LookUpName == "bodyweight" || x.LookUpName == "height")).Select().ToList();
                    foreach (var bioCat in heightWeightCats)
                    {
                        switch (bioCat.LookUpName)
                        {
                            case "bodyweight":
                                weightBioCategoryId = bioCat.BioCategoryId;
                                break;
                            case "height":
                                heightBioCategoryId = bioCat.BioCategoryId;
                                break;
                        }
                    }
                    var bioModel = new BioMeasurementViewModel();
                    bioModel.MeasurementDate = DateTime.UtcNow;
                    bioModel.RequestingUserId = CommonHelper.ReqUserId();
                    bioModel.UserId = user.UserId;

                    bioModel.BioMeasurementViewModelList = new List<BioMeasurementViewModel>();
                    bioModel.BioMeasurementViewModelList.Add(new BioMeasurementViewModel { BioCategoryId = heightBioCategoryId, BioMeasurementValue = userProfile.Height });
                    bioModel.BioMeasurementViewModelList.Add(new BioMeasurementViewModel { BioCategoryId = weightBioCategoryId, BioMeasurementValue = userProfile.Weight });

                    _playerSettingViewModelService.SaveBiometricInformation(bioModel, false);
                }

                var result = new CommonResponseModel { IsError = false, Message = new List<KeyValue>() };
                return Request.CreateResponse(HttpStatusCode.OK, result);
            }
            catch (Exception ex)
            {
                _unitOfWorkAsync.Rollback();
                ErrorSignal.FromCurrentContext().Raise(ex);

                var exceptionResult = new CommonResponseModel { IsError = true };
                if (ex is FormatException)
                {
                    exceptionResult.Message = new List<KeyValue> { new KeyValue() { Key = "InnerException", Value = CommonHelper.ExceptionMessage() } };
                }
                return Request.CreateResponse(HttpStatusCode.BadRequest, exceptionResult);
            }
        }


        [HttpPost]
        [Route("ChangeUserAvailabilityAvailable")]
        public async Task<HttpResponseMessage> ChangeUserAvailabilityAvailable(UserAvailabilityAvailableModel model)
        {
            if (model == null)
            {
                var errorResult = new GeneralResponseModel { Error = true, Message = "Empty data" };
                return Request.CreateResponse(HttpStatusCode.BadRequest, errorResult);
            }
            if (!ModelState.IsValid)
            {
                var err = new HttpError(ModelState, false);
                return Request.CreateResponse(HttpStatusCode.BadRequest, err);
            }

            var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var inputModel = new ChangeUserAvailabilityAvailableInputModel();
            inputModel.UserId = user.UserId;
            var userModel = user;
            if (model.UserId != null && model.UserId > 0)
            {
                inputModel.UserId = model.UserId;
                userModel = await _userManager.FindByIdAsync(inputModel.UserId.ToString());
            }
            inputModel.OrganizationId = model.OrganizationId;
            inputModel.SportsId = model.SportsId;
            inputModel.AvailableDate = model.AvailableDate;
            inputModel.UserUnavailableId = model.UserUnavailableId;
            inputModel.MsgType = "";
            inputModel.TimeZoneIdentifier = model.UserTimezone;
            inputModel.MsgText = "";
            _userProfileService.ChangeUserAvailabilityAvailable(ref inputModel);

            if (inputModel.MsgType == "OK")
            {
                var curDate = DateTime.UtcNow;
                _notificationViewModelService.UserAvailabilityNotifToTeamAndAdminCoach(model, userModel, curDate);
                var result = new GeneralResponseModel { Error = false, Message = inputModel.MsgText };
                return Request.CreateResponse(HttpStatusCode.OK, result);
            }
            else
            {
                var result = new GeneralResponseModel { Error = true, Message = inputModel.MsgText };
                return Request.CreateResponse(HttpStatusCode.BadRequest, result);
            }
        }

        [HttpPost]
        [Route("ChangeUserAvailability")]
        public async Task<HttpResponseMessage> ChangeUserAvailability(UserAvailabilityModel model)
        {
            if (model == null)
            {
                var errorResult = new GeneralResponseModel { Error = true, Message = "Empty data" };
                return Request.CreateResponse(HttpStatusCode.BadRequest, errorResult);
            }
            if (!ModelState.IsValid)
            {
                var err = new HttpError(ModelState, false);
                return Request.CreateResponse(HttpStatusCode.BadRequest, err);
            }
            if (model.StartDate > model.EndDate || model.StartDate == model.EndDate)
            {
                var errorResult = new GeneralResponseModel
                {
                    Error = true,
                    Message = "Expected return date must be greater than unavailable from date."
                };
                return Request.CreateResponse(HttpStatusCode.BadRequest, errorResult);
            }
            var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var userModel = user;
            if (model.UserId != null && model.UserId > 0)
            {
                userModel = await _userManager.FindByIdAsync(model.UserId.ToString());
            }
            string msgType = string.Empty, msgText = string.Empty;
            var curDate = DateTime.UtcNow;
            var endDate = model.EndDate ?? curDate;
            // endDate = endDate.AddHours(23).AddMinutes(59);
            _userProfileService.ChangeUserAvailability(user.UserId, model.AvailabilityId ?? 0, model.StartDate, endDate, model.Note, user.UserId, DateTime.UtcNow, ref msgType, ref msgText);
            if (msgType == "OK")
            {
                _notificationViewModelService.SendUserAvailabilityChangedNotifToTeamCoach(model, userModel, curDate, endDate);
                var result = new GeneralResponseModel { Error = false, Message = msgText };
                return Request.CreateResponse(HttpStatusCode.OK, result);
            }
            else
            {
                var result = new GeneralResponseModel { Error = true, Message = msgText };
                return Request.CreateResponse(HttpStatusCode.BadRequest, result);
            }

        }

        //in use
        [HttpPost]
        [Route("ChangeUserAvailabilityV2")]
        public async Task<HttpResponseMessage> ChangeUserAvailabilityV2(UserAvailabilityModel model)
        {
            if (model == null)
            {
                var errorResult = new GeneralResponseModel { Error = true, Message = "Empty data" };
                return Request.CreateResponse(HttpStatusCode.BadRequest, errorResult);
            }
            if (model.SportsId == null || model.SportsId <= 0)
            {
                ModelState.AddModelError("", "SportsId is required.");
            }
            if (!ModelState.IsValid)
            {
                var err = new HttpError(ModelState, false);
                return Request.CreateResponse(HttpStatusCode.BadRequest, err);
            }

            if (model.StartDate > model.EndDate || model.StartDate == model.EndDate)
            {
                var errorResult = new GeneralResponseModel
                {
                    Error = true,
                    Message = "Expected return date must be greater than unavailable from date."
                };
                return Request.CreateResponse(HttpStatusCode.BadRequest, errorResult);
            }
            var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var curDate = DateTime.UtcNow;
            var endDate = model.EndDate ?? curDate;
            // endDate = endDate.AddHours(23).AddMinutes(59);

            var updatemodel = new UserUnavailableNoteUpdateInputModel
            {
                UserId = user.UserId,
                CreatedBy = user.UserId,
                CreatedDate = DateTime.UtcNow,
                ActionType = "ADD",
                AvailableId = model.AvailabilityId,
                FromDate = model.StartDate,
                ToDate = model.EndDate,
                Remarks = model.Note,
                OrganizationId = model.OrgId,
                TimeZoneIdentifier = model.UserTimezone,
                SportsId = model.SportsId,
                InjuryStatusId = model.InjuryStatusId,
                InjuryTypeId = model.InjuryTypeId
            };
            var userModel = user;
            if (model.UserId != null && model.UserId > 0)
            {
                updatemodel.UserId = model.UserId;
                userModel = await _userManager.FindByIdAsync(model.UserId.ToString());
            }

            _userProfileService.UpdateUserAvailability(ref updatemodel);
            if (updatemodel.MsgType == "OK")
            {
                _notificationViewModelService.SendUserAvailabilityChangedNotifToTeamCoach(model, userModel, curDate, endDate);
                var result = new GeneralResponseModel { Error = false, Message = updatemodel.MsgText };
                return Request.CreateResponse(HttpStatusCode.OK, result);
            }
            else
            {
                var result = new GeneralResponseModel { Error = true, Message = updatemodel.MsgText };
                return Request.CreateResponse(HttpStatusCode.BadRequest, result);
            }

        }

        [HttpGet]
        [Route("GetPlayerProfileCompletionReport")]
        public async Task<HttpResponseMessage> GetPlayerProfileCompletionReport()
        {
            var model = new CommonResponseModel();
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

            try
            {
                model.Data = _userProfileService.GetPlayerProfileCompletionReport(user.UserId);
                model.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Success" } };
            }
            catch (Exception ex)
            {
                model.IsError = true;
                model.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = CommonHelper.ExceptionMessage() } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, model);
            }
            return Request.CreateResponse(HttpStatusCode.OK, model);
        }

        #endregion

        #region UserAddress

        [HttpGet]
        [Route("GetUserAddress_v2")]
        public async Task<HttpResponseMessage> GetUserAddress_v2([FromUri] OrgIdUserIdModel model)
        {
            try
            {
                var userId = 0;
                var orgId = 0;
                if (model != null)
                {
                    //To-do Check player profile edit permission
                    if (model.UserId > 0)
                        userId = Convert.ToInt32(model.UserId);
                    if (model.OrgId > 0)
                        orgId = Convert.ToInt32(model.OrgId);
                }
                var requestingUserId = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name).UserId;
                if (userId == 0)
                    userId = requestingUserId;
                var query = _addressService.Query(x => x.IsActive && x.AddressType > 0 && x.DeletedDate == null && x.UserId == userId).Select(x => new UserAddressModel()
                {
                    AddressId = x.AddressId,
                    ApartmentSuite = x.ApartmentSuite,
                    City = x.City,
                    Country = x.CountryId,
                    CountryName = x.Country.CountryName,
                    //PhoneNumber = x.PhoneNumber,
                    PhoneNumber = x.PhoneNumber,
                    Email = x.Email,
                    FirstName = x.FirstName,
                    LastName = x.LastName,
                    StateProvince = x.StateId,
                    StateName = x.StateProvince.StateName,
                    StreetAddress = x.Address1,
                    StreetNumber = x.Address2,
                    ZipPostalCode = x.ZipCode,
                    AddressTypeId = x.AddressType

                }).OrderByDescending(x => x.AddressId).ToList();

                var outputModel = new CommonResponseModel();
                outputModel.Data = query;
                outputModel.Message = new List<KeyValue>();
                return Request.CreateResponse(HttpStatusCode.OK, outputModel);

            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                var exceptionResult = new CommonResponseModel();
                exceptionResult.IsError = true;
                exceptionResult.Message = new List<KeyValue> { new KeyValue() { Key = "InnerException", Value = CommonHelper.ExceptionMessage() } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, exceptionResult);
            }

        }

        [HttpGet]
        [Route("GetUserAddress")]
        public IEnumerable<UserAddressModel> GetUserAddress([FromUri] OrgIdUserIdModel model)
        {
            var userId = 0;
            var orgId = 0;
            if (model != null)
            {
                //To-do Check player profile edit permission
                if (model.UserId > 0)
                    userId = Convert.ToInt32(model.UserId);
                if (model.OrgId > 0)
                    orgId = Convert.ToInt32(model.OrgId);
            }
            var requestingUserId = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name).UserId;
            if (userId == 0)
                userId = requestingUserId;
            var query = _addressService.Query(x => x.IsActive && x.AddressType > 0 && x.DeletedDate == null && x.UserId == userId).Select(x => new UserAddressModel()
            {
                AddressId = x.AddressId,
                ApartmentSuite = x.ApartmentSuite,
                City = x.City,
                Country = x.CountryId,
                CountryName = x.Country.CountryName,
                //PhoneNumber = x.PhoneNumber,
                PhoneNumber = x.PhoneNumber,
                Email = x.Email,
                FirstName = x.FirstName,
                LastName = x.LastName,
                StateProvince = x.StateId,
                StateName = x.StateProvince.StateName,
                StreetAddress = x.Address1,
                StreetNumber = x.Address2,
                ZipPostalCode = x.ZipCode,
                AddressTypeId = x.AddressType

            }).OrderByDescending(x => x.AddressId).ToList();
            return query;
        }

        [HttpGet]
        [Route("GetUserAddressDdl")]
        public async Task<HttpResponseMessage> GetUserAddressDdl([FromUri] UserAddressSelectGetInputModel model)
        {

            //To-Do Validation
            var userId = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name).UserId;
            var orgId = 0;
            int? addressType = null;
            if (model != null)
            {
                //To-do Check player profile edit permission
                if (model.UserId > 0)
                    userId = Convert.ToInt32(model.UserId);
                if (model.OrgId > 0)
                    orgId = Convert.ToInt32(model.OrgId);
                if (model.AddressType != null && model.AddressType > 0)
                {
                    addressType = model.AddressType;
                }
                if (model.BillingOnly == true)
                {
                    addressType = (int)(CommonEnums.AddressType.Billing);
                }
            }

            var query = _addressService.Query(x => x.IsActive && x.AddressType > 0 && x.DeletedDate == null && x.UserId == userId);
            if (addressType != null)
            {
                query = _addressService.Query(x => x.IsActive && x.AddressType > 0 && x.DeletedDate == null && x.UserId == userId && x.AddressType == addressType);
            }

            var results = query.Select(x => new UserAddressModel()
            {
                AddressId = x.AddressId,
                ApartmentSuite = x.ApartmentSuite,
                City = x.City,
                Country = x.CountryId,
                CountryName = x.Country.CountryName,
                PhoneNumber = x.PhoneNumber,
                Email = x.Email,
                FirstName = x.FirstName,
                LastName = x.LastName,
                StateProvince = x.StateId,
                StateName = x.StateProvince.StateName,
                StreetAddress = x.Address1,
                StreetNumber = x.Address2,
                ZipPostalCode = x.ZipCode,
                AddressTypeId = x.AddressType

            }).OrderByDescending(x => x.AddressId).ToList();
            var data = new List<SelectModel>();
            foreach (var address in results)
            {
                var addressLine = "";
                addressLine += address.FirstName;
                addressLine += " " + address.LastName;
                if (!String.IsNullOrEmpty(address.StreetAddress))
                {
                    addressLine += ", " + address.StreetAddress;
                }
                if (!String.IsNullOrEmpty(address.City))
                {
                    addressLine += ", " + address.City;
                }
                if (!String.IsNullOrEmpty(address.StateName))
                {
                    addressLine += ", " + address.StateName;
                }
                if (!String.IsNullOrEmpty(address.ZipPostalCode))
                {
                    addressLine += " " + address.ZipPostalCode;
                }
                if (!String.IsNullOrWhiteSpace(address.CountryName))
                {
                    addressLine += ", " + address.CountryName;
                }
                data.Add(new SelectModel { Id = address.AddressId, Value = addressLine });
            }

            var outputModel = new CommonResponseModel { Message = new List<KeyValue>(), Data = data };
            return Request.CreateResponse(HttpStatusCode.OK, outputModel);
        }

        [HttpGet]
        [Route("GetBillingAddress")]
        public async Task<HttpResponseMessage> GetBillingAddress([FromUri] int? userId = 0)
        {
            var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);

            var _userId = user.UserId;
            if (userId > 0)
            {
                _userId = userId ?? 0;
            }
            var query = _addressService.Query(x => x.IsActive && x.DeletedDate == null && x.UserId == _userId && x.OrganizationId == null && x.AddressType == (int)(CommonEnums.AddressType.Billing)).Select(x => new CoachUserAddressModel()
            {
                AddressId = x.AddressId,
                ApartmentSuite = x.ApartmentSuite,
                City = x.City,
                Country = x.CountryId,
                CountryName = x.Country.CountryName,
                PhoneNumber = x.PhoneNumber,
                Email = x.Email,
                FirstName = x.FirstName,
                LastName = x.LastName,
                StateProvince = x.StateId,
                StateName = x.StateProvince.StateName,
                StreetAddress = x.Address1,
                StreetNumber = x.Address2,
                ZipPostalCode = x.ZipCode,
                AddressTypeId = x.AddressType

            }).OrderByDescending(x => x.AddressId).ToList();
            var data = new List<SelectModel>();
            foreach (var address in query)
            {
                var addressLine = "";
                addressLine += address.FirstName;
                addressLine += " " + address.LastName;
                if (!String.IsNullOrEmpty(address.StreetAddress))
                {
                    addressLine += ", " + address.StreetAddress;
                }
                if (!String.IsNullOrEmpty(address.City))
                {
                    addressLine += ", " + address.City;
                }
                if (!String.IsNullOrEmpty(address.StateName))
                {
                    addressLine += ", " + address.StateName;
                }
                if (!String.IsNullOrEmpty(address.ZipPostalCode))
                {
                    addressLine += " " + address.ZipPostalCode;
                }
                if (!String.IsNullOrWhiteSpace(address.CountryName))
                {
                    addressLine += ", " + address.CountryName;
                }
                data.Add(new SelectModel { Id = address.AddressId, Value = addressLine });
            }

            var outputModel = new CommonResponseModel { Message = new List<KeyValue>(), Data = data };
            return Request.CreateResponse(HttpStatusCode.OK, outputModel);
        }

        [HttpPost]
        [Route("SaveUserAddress")]
        public async Task<HttpResponseMessage> SaveUserAddress(UserAddressModel model)
        {
            var returnResult = new CommonResponseModel();
            if (model == null || !ModelState.IsValid)
            {
                returnResult.IsError = true;
                if (model == null)
                    ModelState.AddModelError("", "Empty data");
                returnResult.Message = CommonHelper.GetModelStateError(ModelState);
                return Request.CreateResponse(HttpStatusCode.BadRequest, returnResult);
            }
            var userId = 0;
            var orgId = 0;
            //To-do Check player profile edit permission
            if (model.UserId > 0)
                userId = Convert.ToInt32(model.UserId);
            if (model.OrgId > 0)
                orgId = Convert.ToInt32(model.OrgId);

            var requestingUserId = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name).UserId;
            if (userId == 0)
                userId = requestingUserId;


            var address = new Address();
            if (model.AddressId > 0)
            {
                address = _addressService.Query(x => x.IsActive && x.DeletedDate == null && x.AddressId == model.AddressId).Select()
                        .FirstOrDefault();
                if (address == null || address.AddressId == 0)
                {
                    returnResult.IsError = true;
                    ModelState.AddModelError("", "Address not found for update.");
                    returnResult.Message = CommonHelper.GetModelStateError(ModelState);
                    return Request.CreateResponse(HttpStatusCode.BadRequest, returnResult);
                }
            }
            //To-do Address and user validation 
            try
            {
                var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                var isNew = model.AddressId == 0;
                var addressTypeExists = Enum.IsDefined(typeof(CommonEnums.AddressType), model.AddressTypeId ?? 0);
                if (!addressTypeExists)
                {
                    returnResult.IsError = true;
                    ModelState.AddModelError("", "Address type not found");
                    returnResult.Message = CommonHelper.GetModelStateError(ModelState);
                    return Request.CreateResponse(HttpStatusCode.BadRequest, returnResult);
                }
                var addressIds = _addressService.Query(x => x.IsActive && x.DeletedDate == null && x.UserId == userId && x.AddressType == model.AddressTypeId && x.OrganizationId == null).Select(x => x.AddressId).ToList();

                if (model.AddressTypeId != (int)(CommonEnums.AddressType.Billing))
                {
                    if ((isNew && addressIds.Count > 0) ||
                        (!isNew && addressIds.Count > 0 && !addressIds.Contains(model.AddressId)))
                    {
                        returnResult.IsError = true;
                        ModelState.AddModelError("", "The Address type already exists.");
                        returnResult.Message = CommonHelper.GetModelStateError(ModelState);
                        return Request.CreateResponse(HttpStatusCode.BadRequest, returnResult);
                    }
                }

                address.PhoneNumber = model.PhoneNumber;
                address.FirstName = model.FirstName;
                address.LastName = model.LastName;
                address.Email = model.Email;
                address.Address1 = model.StreetAddress;
                address.Address2 = model.StreetNumber;
                address.AddressType = model.AddressTypeId;
                address.ApartmentSuite = model.ApartmentSuite;
                address.ZipCode = model.ZipPostalCode;
                address.City = model.City;
                address.StateId = model.StateProvince;
                address.CountryId = model.Country;
                address.IsActive = true;

                if (isNew)
                {
                    address.CreatedDate = DateTime.UtcNow;
                    address.CreatedBy = user.UserId;
                    address.UserId = userId;
                    address.OrganizationId = null;
                    _addressService.Insert(address);
                }
                else
                {
                    address.UpdatedDate = DateTime.UtcNow;
                    address.UpdatedBy = user.UserId;
                    _addressService.Update(address);
                }
                _unitOfWorkAsync.SaveChanges();
                returnResult.Data = address.AddressId;
                return Request.CreateResponse(HttpStatusCode.OK, returnResult);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(model)));
                returnResult.IsError = true;
                returnResult.Message = new List<KeyValue> { new KeyValue() { Key = "InnerException", Value = CommonHelper.ExceptionMessage() } };
                returnResult.Message = CommonHelper.GetModelStateError(ModelState);
                return Request.CreateResponse(HttpStatusCode.BadRequest, returnResult);
            }

        }

        [HttpDelete]
        [Route("DelUserAddress/{id}/{userId?}")]
        public async Task<IHttpActionResult> DelUserAddress(int id, int? userId = 0)
        {
            try
            {
                var getUserTask = _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                var userAddress = _addressService.Query(x => x.DeletedDate == null && x.AddressId == id).Select().FirstOrDefault();
                if (userAddress == null)
                {
                    return NotFound();
                }
                var user = await getUserTask;
                if (user.UserId != userAddress.UserId)
                {
                    Unauthorized();
                }
                // if parent
                if (userId > 0)
                {
                    userAddress.CreatedBy = userId;
                }
                //end if parent
                userAddress.DeletedDate = DateTime.UtcNow;
                _addressService.Update(userAddress);
                _unitOfWorkAsync.SaveChanges();
                return Ok();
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
                            new KeyValue()
                            {
                                Key = "InnerException",
                                Value = CommonHelper.ExceptionMessage()
                            }
                        }
                };
                return Content(HttpStatusCode.BadRequest, exceptionResult);
            }
        }
        #endregion

        #region Family

        [HttpGet]
        [Route("GetFamilyInfo")]
        public async Task<HttpResponseMessage> GetFamilyInfo([FromUri] OrgIdUserIdModel orgIdUserIdModel)
        {
            try
            {
                var userId = 0;
                var orgId = 0;
                if (orgIdUserIdModel != null)
                {
                    //To-do Check player profile edit permission
                    if (orgIdUserIdModel.UserId > 0)
                        userId = Convert.ToInt32(orgIdUserIdModel.UserId);
                    if (orgIdUserIdModel.OrgId > 0)
                        orgId = Convert.ToInt32(orgIdUserIdModel.OrgId);
                }

                var requestingUserId = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name).UserId;
                if (userId == 0)
                    userId = requestingUserId;

                var query = _familyInfoService.Query(x => x.IsActive && x.DeletedDate == null && x.UserId == userId).Select(x => new FamilyInfoModel()
                {
                    Address1 = x.Address1,
                    Address2 = x.Address2,
                    CellNumber = x.CellNumber,
                    City = x.City,
                    CountryId = x.CountryId,
                    CountryName = x.Country.CountryName,
                    Email = x.Email.ToLower().Trim(),
                    EmergencyPriority = x.EmergencyPriority,
                    FamilyInfoId = x.FamilyInfoId,
                    FirstName = x.FirstName,
                    IsEmergencyContact = x.IsEmergerncyContact,
                    LastName = x.LastName,
                    PhoneNumber = x.PhoneNumber,
                    RelationId = x.RelationId,
                    ReceiveNotification = x.ReceiveNotification,
                    Relation = x.Relation.RelationShip,
                    StateId = x.StateId,
                    StateName = x.StateProvince.StateName,
                    ZipCode = x.ZipCode,
                    AllowManageProfile = x.AllowManageProfile,
                    UseAsGuardian = x.UseAsGuardian,
                    UserId = x.UserId
                });

                var model = query.OrderByDescending(x => x.FamilyInfoId).ToList();

                var outputModel = new CommonResponseModel();
                outputModel.Data = model;
                outputModel.Message = new List<KeyValue>();
                return Request.CreateResponse(HttpStatusCode.OK, outputModel);

            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                var exceptionResult = new CommonResponseModel();
                exceptionResult.IsError = true;
                exceptionResult.Message = new List<KeyValue> { new KeyValue() { Key = "InnerException", Value = CommonHelper.ExceptionMessage() } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, exceptionResult);
            }
        }

        [HttpPost]
        [Route("SaveFamilyInfo")]
        public async Task<IHttpActionResult> SaveFamilyInfo(FamilyInfoModel model)
        {
            if (model == null)
            {
                return BadRequest("Empty data");
            }
            if (!ModelState.IsValid)
            {
                return BadRequest(ModelState);
            }
            if (model.Email == null)
                model.Email = string.Empty;
            if (model.CountryId <= 0)
                model.CountryId = 1;
            var userId = 0;
            //To-do Check player profile edit permission
            if (model.UserId > 0)
                userId = Convert.ToInt32(model.UserId);
            var requestingUserId = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name).UserId;
            if (userId == 0)
                userId = requestingUserId;
            try
            {
                if (model.FamilyInfoId <= 0 || model.FamilyInfoId == null)
                {
                    var familyInfo = _familyInfoService.Query(x => x.Email == model.Email && x.UserId == userId && x.DeletedDate == null).Select().FirstOrDefault();
                    if (familyInfo != null)
                    {
                        ModelState.AddModelError("", "Email address already have used in family information");
                        return BadRequest(ModelState);
                    }
                }
            }
            catch (Exception ex)
            {


            }

            try
            {
                var isNew = model.FamilyInfoId == 0 ? true : false;
                if (isNew)
                {
                    var familyInfo = new FamilyInfo()
                    {
                        Address1 = model.Address1,
                        Address2 = model.Address2,
                        CellNumber = model.CellNumber,
                        City = model.City,
                        CountryId = model.CountryId,
                        CreatedBy = userId,
                        CreatedDate = DateTime.UtcNow,
                        Email = model.Email.ToLower().Trim(),
                        EmergencyPriority = model.EmergencyPriority,
                        FirstName = model.FirstName,
                        IsActive = true,
                        IsEmergerncyContact = model.IsEmergencyContact ?? false,
                        LastName = model.LastName,
                        MiddleName = string.Empty,
                        PhoneNumber = model.PhoneNumber,
                        ReceiveNotification = model.ReceiveNotification,
                        RelationId = model.RelationId,
                        StateId = model.StateId,
                        UserId = userId,
                        ZipCode = model.ZipCode,
                        AllowManageProfile = model.AllowManageProfile,
                        UseAsGuardian = model.UseAsGuardian
                    };
                    _familyInfoService.Insert(familyInfo);
                }
                else
                {
                    var familyInfo = _familyInfoService.Query(x => x.FamilyInfoId == model.FamilyInfoId && x.DeletedDate == null).Select().FirstOrDefault();

                    if (familyInfo == null)
                    {
                        ModelState.AddModelError("", "Family Information not found for update");
                        return BadRequest(ModelState);
                    }
                    if (familyInfo.UserId != userId)
                    {
                        ModelState.AddModelError("", "Relation information not found for the user");
                        return BadRequest(ModelState);
                    }

                    if (ModelState.Count > 0)
                    {
                        return BadRequest(ModelState);
                    }

                    familyInfo.Address1 = model.Address1;
                    familyInfo.Address2 = model.Address2;
                    familyInfo.CellNumber = model.CellNumber;
                    familyInfo.City = model.City;
                    familyInfo.CountryId = model.CountryId;
                    familyInfo.Email = model.Email;
                    familyInfo.EmergencyPriority = model.EmergencyPriority;
                    familyInfo.FirstName = model.FirstName;
                    familyInfo.IsActive = true;
                    familyInfo.IsEmergerncyContact = model.IsEmergencyContact ?? false;
                    familyInfo.LastName = model.LastName;
                    familyInfo.MiddleName = string.Empty;
                    familyInfo.PhoneNumber = model.PhoneNumber;
                    familyInfo.ReceiveNotification = model.ReceiveNotification;
                    familyInfo.RelationId = model.RelationId;
                    familyInfo.StateId = model.StateId;
                    familyInfo.ZipCode = model.ZipCode;
                    familyInfo.UpdatedDate = DateTime.UtcNow;
                    familyInfo.UpdatedBy = userId;
                    familyInfo.AllowManageProfile = model.AllowManageProfile;
                    familyInfo.UseAsGuardian = model.UseAsGuardian;
                    _familyInfoService.Update(familyInfo);
                }
                _unitOfWorkAsync.SaveChanges();
                return Ok();
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(model)));
                ErrorSignal.FromCurrentContext().Raise(ex);
                var exceptionResult = new CommonResponseModel();
                exceptionResult.IsError = true;
                exceptionResult.Message = new List<KeyValue> { new KeyValue() { Key = "InnerException", Value = CommonHelper.ExceptionMessage() } };
                return Content(HttpStatusCode.BadRequest, exceptionResult);
            }
        }

        [HttpDelete]
        [Route("DelFamilyInfo/{id}/{userId?}")]
        public async Task<IHttpActionResult> DelFamilyInfo(int id, int? userId = 0)
        {
            try
            {
                var getUserTask = _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                var familyInfo = _familyInfoService.Query(x => x.DeletedDate == null && x.FamilyInfoId == id).Select().FirstOrDefault();
                if (familyInfo == null)
                {
                    return NotFound();
                }
                var user = await getUserTask;
                if (user.UserId != familyInfo.UserId)
                {
                    Unauthorized();
                }
                var _userId = user.UserId;
                if (userId > 0)
                {
                    _userId = userId ?? 0;
                    familyInfo.CreatedBy = user.UserId;
                }
                familyInfo.DeletedBy = user.UserId;
                familyInfo.DeletedDate = DateTime.UtcNow;
                _familyInfoService.Update(familyInfo);
                _unitOfWorkAsync.SaveChanges();
                return Ok();
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                var exceptionResult = new CommonResponseModel();
                exceptionResult.IsError = true;
                exceptionResult.Message = new List<KeyValue> { new KeyValue() { Key = "InnerException", Value = CommonHelper.ExceptionMessage() } };
                return Content(HttpStatusCode.BadRequest, exceptionResult);
            }
        }
        #endregion

        #region Academic

        [HttpGet]
        [Route("GetAcademicInfo")]
        public async Task<HttpResponseMessage> GetAcademicInfo([FromUri] OrgIdUserIdModel orgIdUserIdModel)
        {
            try
            {
                var userId = 0;
                var orgId = 0;
                if (orgIdUserIdModel != null)
                {
                    //To-do Check player profile edit permission
                    if (orgIdUserIdModel.UserId > 0)
                        userId = Convert.ToInt32(orgIdUserIdModel.UserId);
                    if (orgIdUserIdModel.OrgId > 0)
                        orgId = Convert.ToInt32(orgIdUserIdModel.OrgId);
                }
                var requestingUserId = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name).UserId;
                if (userId == 0)
                    userId = requestingUserId;

                var query = _academicInfoService.Query(x => x.IsActive && x.DeletedDate == null && x.UserId == userId).Select(x => new AcademicInfoModel()
                {
                    AcademicInfoId = x.AcademicInfoId,
                    Acheivement = x.Acheivement,
                    ACTScore = x.ACTScore,
                    Address1 = x.Address1,
                    Address2 = x.Address2,
                    City = x.City,
                    ClassRank = x.ClassRank.ToString(),
                    Counselor = x.Counselor,
                    CounselorEmail = x.CounselorEmail,
                    CounselorPhoneNumber = x.CounselorPhoneNumber,
                    CountryId = x.CountryId ?? 0,
                    CountryName = x.Country.CountryName,
                    ExtraActivity = x.ExtraActivity,
                    GPA = x.GPA,
                    CompletedYear = x.GraduationYear,
                    PhoneNumber = x.PhoneNumber,
                    SATScore = x.SATScore,
                    InstitutionName = x.SchoolName,
                    InstitutionType = x.SchoolType,
                    Starr = x.Starr,
                    StateId = x.StateId,
                    StateName = x.StateProvince.StateName,
                    VisibilityMode = x.VisibilityMode,
                    Volunteer = x.Volunteer,
                    ZipCode = x.ZipCode
                });

                var data = query.ToList();
                var resultModel = new CommonResponseModel();
                resultModel.Data = data;
                resultModel.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Success" } };
                return Request.CreateResponse(HttpStatusCode.OK, resultModel);
            }
            catch (Exception ex)
            {
                var exceptionResult = new CommonResponseModel();
                exceptionResult.IsError = true;
                if (ex is FormatException)
                {
                    exceptionResult.Message = new List<KeyValue> { new KeyValue() { Key = "InnerException", Value = CommonHelper.ExceptionMessage() } };
                }
                return Request.CreateResponse(HttpStatusCode.BadRequest, exceptionResult);
            }
        }


        [AllowAnonymous]
        [HttpGet]
        [Route("GetAcademicInfoByGuId")]
        public async Task<HttpResponseMessage> GetAcademicInfoByGuId([FromUri] OrgIdUserIdModel orgIdUserIdModel)
        {

            try
            {
                var userId = 0;
                var orgId = 0;
                if (orgIdUserIdModel != null)
                {
                    //To-do Check player profile edit permission
                    if (orgIdUserIdModel.UserId > 0)
                        userId = Convert.ToInt32(orgIdUserIdModel.UserId);
                    if (orgIdUserIdModel.OrgId > 0)
                        orgId = Convert.ToInt32(orgIdUserIdModel.OrgId);

                    if (orgIdUserIdModel.UserGuid != null)
                    {
                        var user = _userInfoService.Query(x => x.UserCode == orgIdUserIdModel.UserGuid).Select().FirstOrDefault();
                        userId = user.UserId;
                    }
                }

                var query = _academicInfoService.Query(x => x.IsActive && x.DeletedDate == null && x.UserId == userId).Select(x => new AcademicInfoModel()
                {
                    AcademicInfoId = x.AcademicInfoId,
                    Acheivement = x.Acheivement,
                    ACTScore = x.ACTScore,
                    Address1 = x.Address1,
                    Address2 = x.Address2,
                    City = x.City,
                    ClassRank = x.ClassRank.ToString(),
                    Counselor = x.Counselor,
                    CounselorEmail = x.CounselorEmail,
                    CounselorPhoneNumber = x.CounselorPhoneNumber,
                    CountryId = x.CountryId ?? 0,
                    CountryName = x.Country.CountryName,
                    ExtraActivity = x.ExtraActivity,
                    GPA = x.GPA,
                    CompletedYear = x.GraduationYear,
                    PhoneNumber = x.PhoneNumber,
                    SATScore = x.SATScore,
                    InstitutionName = x.SchoolName,
                    InstitutionType = x.SchoolType,
                    Starr = x.Starr,
                    StateId = x.StateId,
                    StateName = x.StateProvince.StateName,
                    VisibilityMode = x.VisibilityMode,
                    Volunteer = x.Volunteer,
                    ZipCode = x.ZipCode
                });

                var data = query.ToList();
                var resultModel = new CommonResponseModel();
                resultModel.Data = data;
                resultModel.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Success" } };
                return Request.CreateResponse(HttpStatusCode.OK, resultModel);

            }
            catch (Exception e)
            {
                var exceptionResult = new CommonResponseModel();
                exceptionResult.IsError = true;
                if (e is FormatException)
                {
                    exceptionResult.Message = new List<KeyValue> { new KeyValue() { Key = "InnerException", Value = CommonHelper.ExceptionMessage() } };
                }
                return Request.CreateResponse(HttpStatusCode.BadRequest, exceptionResult);
            }
        }


        [HttpPost]
        [Route("SaveAcademicInfo")]
        public async Task<IHttpActionResult> SaveAcademicInfo(AcademicInfoModel model)
        {
            if (model == null)
            {
                return BadRequest("Empty data");
            }
            if (!ModelState.IsValid)
            {
                return BadRequest(ModelState);
            }
            var userId = 0;

            //To-do Check player profile edit permission
            if (model.UserId > 0)
                userId = Convert.ToInt32(model.UserId);
            var requestingUserId = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name).UserId;
            if (userId == 0)
                userId = requestingUserId;
            try
            {
                var isNew = model.AcademicInfoId == 0 ? true : false;

                if (isNew)
                {
                    var academicInfo = new AcademicInfo()
                    {
                        Acheivement = model.Acheivement,
                        ACTScore = model.ACTScore,
                        Address1 = model.Address1,
                        Address2 = model.Address2,
                        City = model.City,
                        ClassRank = string.IsNullOrEmpty(model.ClassRank) ? (decimal?)null : Convert.ToDecimal(model.ClassRank),
                        Counselor = model.Counselor,
                        CounselorEmail = model.CounselorEmail,
                        CounselorPhoneNumber = model.CounselorPhoneNumber,
                        CountryId = model.CountryId,
                        CreatedBy = userId,
                        CreatedDate = DateTime.UtcNow,
                        ExtraActivity = model.ExtraActivity,
                        GPA = model.GPA,
                        GraduationYear = model.CompletedYear,
                        IsActive = true,
                        PhoneNumber = model.PhoneNumber,
                        SATScore = model.SATScore,
                        SchoolName = model.InstitutionName,
                        SchoolType = model.InstitutionType,
                        Starr = model.Starr,
                        StateId = model.StateId,
                        UserId = userId,
                        VisibilityMode = Enum.IsDefined(typeof(CommonEnums.VisibilityMode), model.VisibilityMode) ? model.VisibilityMode : (int?)null,
                        Volunteer = model.Volunteer,
                        ZipCode = model.ZipCode
                    };
                    _academicInfoService.Insert(academicInfo);
                }
                else
                {
                    var academicInfo = _academicInfoService.Query(x => x.AcademicInfoId == model.AcademicInfoId && x.IsActive && x.DeletedDate == null).Select().FirstOrDefault();
                    if (academicInfo == null || academicInfo.UserId != userId)
                    {
                        ModelState.AddModelError("", "Academic Information not found for update");
                        return BadRequest(ModelState);
                    }
                    academicInfo.Acheivement = model.Acheivement;
                    academicInfo.ACTScore = model.ACTScore;
                    academicInfo.Address1 = model.Address1;
                    academicInfo.Address2 = model.Address2;
                    academicInfo.City = model.City;
                    academicInfo.ClassRank = string.IsNullOrEmpty(model.ClassRank) ? (decimal?)null : Convert.ToDecimal(model.ClassRank);
                    academicInfo.Counselor = model.Counselor;
                    academicInfo.CounselorEmail = model.CounselorEmail;
                    academicInfo.CounselorPhoneNumber = model.CounselorPhoneNumber;
                    academicInfo.CountryId = model.CountryId;
                    academicInfo.ExtraActivity = model.ExtraActivity;
                    academicInfo.GPA = model.GPA;
                    academicInfo.GraduationYear = model.CompletedYear;
                    academicInfo.IsActive = true;
                    academicInfo.PhoneNumber = model.PhoneNumber;
                    academicInfo.SATScore = model.SATScore;
                    academicInfo.SchoolName = model.InstitutionName;
                    academicInfo.SchoolType = model.InstitutionType;
                    academicInfo.Starr = model.Starr;
                    academicInfo.StateId = model.StateId;
                    academicInfo.UserId = userId;
                    academicInfo.VisibilityMode = Enum.IsDefined(typeof(CommonEnums.VisibilityMode), model.VisibilityMode) ? model.VisibilityMode : (int?)null;
                    academicInfo.Volunteer = model.Volunteer;
                    academicInfo.ZipCode = model.ZipCode;
                    academicInfo.UpdatedDate = DateTime.UtcNow;
                    academicInfo.UpdatedBy = userId;
                    _academicInfoService.Update(academicInfo);
                }
                _unitOfWorkAsync.SaveChanges();
                return Ok();
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(model)));
                var exceptionResult = new CommonResponseModel();
                exceptionResult.IsError = true;
                exceptionResult.Message = new List<KeyValue> { new KeyValue() { Key = "InnerException", Value = CommonHelper.ExceptionMessage() } };
                return Content(HttpStatusCode.BadRequest, exceptionResult);
            }
        }

        [HttpDelete]
        [Route("DelAcademicInfo/{id}/{userId?}")]
        public async Task<IHttpActionResult> DelAcademicInfo(int id, int? userId = 0)
        {
            try
            {
                var getUserTask = _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                var academicInfo = _academicInfoService.Query(x => x.DeletedDate == null && x.AcademicInfoId == id).Select().FirstOrDefault();
                if (academicInfo == null)
                {
                    return NotFound();
                }
                var user = await getUserTask;
                if ((user.UserId != academicInfo.UserId) && (userId != null && userId < 0))
                {
                    return Unauthorized();
                }
                if (userId > 0)
                {
                    academicInfo.CreatedBy = user.UserId;
                }
                academicInfo.DeletedBy = user.UserId;
                academicInfo.DeletedDate = DateTime.UtcNow;
                _academicInfoService.Update(academicInfo);
                _unitOfWorkAsync.SaveChanges();
                return Ok();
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
                            new KeyValue()
                            {
                                Key = "InnerException",
                                Value = CommonHelper.ExceptionMessage()
                            }
                        }
                };
                return Content(HttpStatusCode.BadRequest, exceptionResult);
            }
        }
        #endregion

        #region PreviousTeam

        [HttpGet]
        [Route("GetPreviousTeam/{sportsId}/{userId}")]
        public async Task<HttpResponseMessage> GetPreviousTeam(int sportsId, int userId = 0)
        {
            try
            {
                var requestingUserId = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name).UserId;
                if (userId > 0)
                    requestingUserId = userId;
                var query = _previousTeamService.Query(x => x.IsActive && x.DeletedDate == null && x.UserId == requestingUserId && x.PrevSportsId == sportsId).Select(x => new PreviousTeamModel()
                {
                    PreviousTeamId = x.PreviousTeamId,
                    CoachPhoneNumber = x.CoachPhoneNumber,
                    OrganizationName = x.PrevOrganizationName,
                    PrevCoachName = x.PrevCoachName,
                    AgeLevelId = x.AgeLevelId,
                    AgeLevelName = x.AgeGroup.GroupName,
                    TeamSkillLevelId = x.TeamSkillLevelId,
                    TeamSkillLevelName = x.TeamSkillLevel.TeamSkillName,
                    //PrevPositionId = x.PrevPositionId,
                    //PrevPositionName = x.Position.PositionName,
                    PrevSportsId = x.PrevSportsId ?? 0,
                    PrevSportsName = x.SportsType.SportsName,
                    PrevTeamName = x.PrevTeamName,
                    VisibilityMode = x.VisibilityMode
                });

                var model = query.ToList();
                var previousTeamIds = model.Select(x => x.PreviousTeamId).ToList();

                var prevPositions = _previousPositionService.Query(x => x.IsActive && x.DeletedDate == null && previousTeamIds.Contains(x.PreviousTeamId)).Select(x => new KeyPairs() { Key1 = x.PreviousTeamId, Key2 = x.PositionId }).ToList();
                var positionIds = prevPositions.Select(x => x.Key2).ToList();
                var positions = _positionService.Query(x => positionIds.Contains(x.PositionId)).Select(x => new SelectModel() { Id = x.PositionId, Value = x.PositionName }).ToList();

                foreach (var previousTeam in model)
                {
                    previousTeam.PrevPositionIds = prevPositions.Where(x => x.Key1 == previousTeam.PreviousTeamId).Select(x => x.Key2).ToArray();
                    previousTeam.PrevPositionName = string.Join(",", positions.Where(x => previousTeam.PrevPositionIds.Contains(x.Id)).Select(x => x.Value).ToArray());
                }

                var resultModel = new CommonResponseModel
                {
                    Data = model,
                    Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Success" } }
                };
                return Request.CreateResponse(HttpStatusCode.OK, resultModel);

            }
            catch (Exception e)
            {
                var exceptionResult = new CommonResponseModel();
                exceptionResult.IsError = true;
                if (e is FormatException)
                {
                    exceptionResult.Message = new List<KeyValue> { new KeyValue() { Key = "InnerException", Value = CommonHelper.ExceptionMessage() } };
                }
                return Request.CreateResponse(HttpStatusCode.BadRequest, exceptionResult);
            }

        }

        [AllowAnonymous]
        [HttpGet]
        [Route("GetPreviousTeamByGuId/{sportsId}/{guId}")]
        public async Task<HttpResponseMessage> GetPreviousTeamByGuId(int sportsId, Guid guId)
        {
            try
            {
                var user = _userInfoService.Query(x => x.UserCode == guId).Select().FirstOrDefault();
                var query = _previousTeamService.Query(x => x.IsActive && x.DeletedDate == null && x.UserId == user.UserId && x.PrevSportsId == sportsId).Select(x => new PreviousTeamModel()
                {
                    PreviousTeamId = x.PreviousTeamId,
                    CoachPhoneNumber = x.CoachPhoneNumber,
                    OrganizationName = x.PrevOrganizationName,
                    PrevCoachName = x.PrevCoachName,
                    AgeLevelId = x.AgeLevelId,
                    AgeLevelName = x.AgeGroup.GroupName,
                    TeamSkillLevelId = x.TeamSkillLevelId,
                    TeamSkillLevelName = x.TeamSkillLevel.TeamSkillName,
                    //PrevPositionId = x.PrevPositionId,
                    //PrevPositionName = x.Position.PositionName,
                    PrevSportsId = x.PrevSportsId ?? 0,
                    PrevSportsName = x.SportsType.SportsName,
                    PrevTeamName = x.PrevTeamName,
                    VisibilityMode = x.VisibilityMode
                });

                var model = query.ToList();
                var previousTeamIds = model.Select(x => x.PreviousTeamId).ToList();

                var prevPositions = _previousPositionService.Query(x => x.IsActive && x.DeletedDate == null && previousTeamIds.Contains(x.PreviousTeamId)).Select(x => new KeyPairs() { Key1 = x.PreviousTeamId, Key2 = x.PositionId }).ToList();
                var positionIds = prevPositions.Select(x => x.Key2).ToList();
                var positions = _positionService.Query(x => positionIds.Contains(x.PositionId)).Select(x => new SelectModel() { Id = x.PositionId, Value = x.PositionName }).ToList();

                foreach (var previousTeam in model)
                {
                    previousTeam.PrevPositionIds = prevPositions.Where(x => x.Key1 == previousTeam.PreviousTeamId).Select(x => x.Key2).ToArray();
                    previousTeam.PrevPositionName = string.Join(",", positions.Where(x => previousTeam.PrevPositionIds.Contains(x.Id)).Select(x => x.Value).ToArray());
                }
                var resultModel = new CommonResponseModel();
                resultModel.Data = model;
                resultModel.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Success" } };
                return Request.CreateResponse(HttpStatusCode.OK, resultModel);

            }
            catch (Exception e)
            {
                var exceptionResult = new CommonResponseModel();
                exceptionResult.IsError = true;
                if (e is FormatException)
                {
                    exceptionResult.Message = new List<KeyValue> { new KeyValue() { Key = "InnerException", Value = CommonHelper.ExceptionMessage() } };
                }
                return Request.CreateResponse(HttpStatusCode.BadRequest, exceptionResult);
            }

        }



        [HttpPost]
        [Route("SavePreviousTeam")]
        public async Task<IHttpActionResult> SavePreviousTeam(PreviousTeamModel model)
        {
            if (model == null)
            {
                return BadRequest("Empty data");
            }
            if (!ModelState.IsValid)
            {
                return BadRequest(ModelState);
            }
            try
            {
                if (model.TeamSkillLevelId <= 0)
                    model.TeamSkillLevelId = null;

                var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);

                var userId = user.UserId;
                if (model.UserId.HasValue && model.UserId > 0)
                {
                    userId = model.UserId ?? 0;
                }

                var isNew = model.PreviousTeamId == 0 ? true : false;
                _unitOfWorkAsync.BeginTransaction();
                if (isNew)
                {
                    var previousTeam = new PreviousTeam
                    {
                        CoachPhoneNumber = model.CoachPhoneNumber,
                        CreatedBy = user.UserId,
                        CreatedDate = DateTime.UtcNow,
                        IsActive = true,
                        PrevOrganizationName = model.OrganizationName,
                        PrevCoachName = model.PrevCoachName,
                        AgeLevelId = model.AgeLevelId,
                        TeamSkillLevelId = model.TeamSkillLevelId,
                        PrevSportsId = model.PrevSportsId,
                        PrevTeamName = model.PrevTeamName,
                        UserId = userId,
                        VisibilityMode = Enum.IsDefined(typeof(CommonEnums.VisibilityMode), model.VisibilityMode) ? model.VisibilityMode : (int?)null
                    };
                    _previousTeamService.Insert(previousTeam);
                }
                else
                {
                    var previousTeam = _previousTeamService.Query(x => x.PreviousTeamId == model.PreviousTeamId && x.IsActive && x.DeletedDate == null).Select().FirstOrDefault();
                    if (previousTeam == null || previousTeam.UserId != userId)
                    {
                        ModelState.AddModelError("", "Team information not found for update");
                        return BadRequest(ModelState);
                    }
                    previousTeam.CoachPhoneNumber = model.CoachPhoneNumber;
                    previousTeam.IsActive = true;
                    previousTeam.PrevOrganizationName = model.OrganizationName;
                    previousTeam.PrevCoachName = model.PrevCoachName;
                    previousTeam.AgeLevelId = model.AgeLevelId;
                    previousTeam.TeamSkillLevelId = model.TeamSkillLevelId;
                    previousTeam.PrevSportsId = model.PrevSportsId;
                    previousTeam.PrevTeamName = model.PrevTeamName;
                    previousTeam.UserId = userId;
                    previousTeam.VisibilityMode = Enum.IsDefined(typeof(CommonEnums.VisibilityMode), model.VisibilityMode) ? model.VisibilityMode : (int?)null;
                    previousTeam.UpdatedBy = user.UserId;
                    previousTeam.UpdatedDate = DateTime.UtcNow;
                    _previousTeamService.Update(previousTeam);
                }

                var prevPositions = model.PrevPositionIds.ToList();
                var existingPositions = _previousPositionService.Query(x => x.IsActive && x.PreviousTeamId == model.PreviousTeamId && x.DeletedDate == null).Select().ToList();
                var addedPositions = new List<PreviousPosition>();
                foreach (var positionId in prevPositions)
                {
                    var dbPosition = existingPositions.FirstOrDefault(x => x.PositionId == positionId);
                    if (dbPosition == null)
                    {
                        var playerPosition = new PreviousPosition()
                        {
                            CreatedBy = user.UserId,
                            CreatedDate = DateTime.UtcNow,
                            IsActive = true,
                            PositionId = positionId,
                            PreviousTeamId = model.PreviousTeamId
                        };
                        addedPositions.Add(playerPosition);
                    }
                }
                _previousPositionService.InsertRange(addedPositions);
                var nonexistingPositions = existingPositions.Where(x => !prevPositions.Contains(x.PositionId)).ToList();
                foreach (var playerposition in nonexistingPositions)
                {
                    _previousPositionService.DeleteTemp(playerposition, userId);
                }
                _unitOfWorkAsync.SaveChanges();
                _unitOfWorkAsync.Commit();
                return Ok();
            }
            catch (Exception ex)
            {
                _unitOfWorkAsync.Rollback();
                ErrorSignal.FromCurrentContext().Raise(ex);
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(model)));
                var exceptionResult = new CommonResponseModel();
                exceptionResult.IsError = true;
                exceptionResult.Message = new List<KeyValue> { new KeyValue() { Key = "InnerException", Value = CommonHelper.ExceptionMessage() } };
                return Content(HttpStatusCode.BadRequest, exceptionResult);

            }
        }

        [HttpDelete]
        [Route("DelPreviousTeam/{id}/{userId?}")]
        public async Task<IHttpActionResult> DelPreviousTeam(int id, int? userId = 0)
        {
            try
            {
                var getUserTask = _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                var previousTeam = _previousTeamService.Query(x => x.DeletedDate == null && x.PreviousTeamId == id).Select().FirstOrDefault();
                if (previousTeam == null)
                {
                    return NotFound();
                }
                var user = await getUserTask;
                if (user.UserId != previousTeam.UserId)
                {
                    Unauthorized();
                }
                var _userId = user.UserId;

                if (userId > 0)
                {
                    _userId = userId ?? 0;
                    previousTeam.CreatedBy = user.UserId;

                }
                previousTeam.DeletedBy = user.UserId;
                previousTeam.DeletedDate = DateTime.UtcNow;
                _previousTeamService.Update(previousTeam);
                _unitOfWorkAsync.SaveChanges();
                return Ok();
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                var exceptionResult = new CommonResponseModel
                {
                    IsError = true,
                    Message = new List<KeyValue>
                        {
                            new KeyValue() {Key = "InnerException", Value = CommonHelper.ExceptionMessage()}
                        }
                };
                return Content(HttpStatusCode.BadRequest, exceptionResult);
            }
        }
        #endregion

        #region PlayerCollegeChoice

        [HttpGet]
        [Route("GetCollegeChoice/{userId}")]
        public async Task<HttpResponseMessage> GetCollegeChoice(int userId = 0)
        {
            try
            {
                var requestingUserId = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name).UserId;
                if (userId > 0)
                    requestingUserId = userId;
                var query = _playerCollegeChoiceService.Query(x => x.IsActive && x.DeletedDate == null && x.UserId == requestingUserId).Select(x => new CollegeChoiceModel()
                {
                    CollegeChoiceId = x.CollegeChoiceId,
                    CollegeName = x.TopCollegeName,
                    CollegePriority = x.CollegePriority,
                    FinancialAid = x.FinancialAid,
                    MajorSubject = x.MajorSubject,
                    VisibilityMode = x.VisibilityMode
                });
                var model = query.OrderBy(x => x.CollegePriority).ToList();

                var outputModel = new CommonResponseModel();
                outputModel.Data = model;
                outputModel.Message = new List<KeyValue>();
                return Request.CreateResponse(HttpStatusCode.OK, outputModel);

            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                var exceptionResult = new CommonResponseModel();
                exceptionResult.IsError = true;
                exceptionResult.Message = new List<KeyValue> { new KeyValue() { Key = "InnerException", Value = CommonHelper.ExceptionMessage() } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, exceptionResult);

            }

        }

        [AllowAnonymous]
        [HttpGet]
        [Route("GetCollegeChoiceByGuId/{userGuId}")]
        public async Task<HttpResponseMessage> GetCollegeChoiceByGuId(Guid userGuId)
        {
            // UserInfo user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            try
            {
                var user = _userInfoService.Query(x => x.UserCode == userGuId).Select().FirstOrDefault();

                var query = _playerCollegeChoiceService.Query(x => x.IsActive && x.DeletedDate == null && x.UserId == user.UserId).Select(x => new CollegeChoiceModel()
                {
                    CollegeChoiceId = x.CollegeChoiceId,
                    CollegeName = x.TopCollegeName,
                    CollegePriority = x.CollegePriority,
                    FinancialAid = x.FinancialAid,
                    MajorSubject = x.MajorSubject,
                    VisibilityMode = x.VisibilityMode
                });

                var model = query.OrderBy(x => x.CollegePriority).ToList();

                var resultModel = new CommonResponseModel();
                resultModel.Data = model;
                resultModel.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Success" } };
                return Request.CreateResponse(HttpStatusCode.OK, resultModel);

            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                var errorResult = new CommonResponseModel();
                errorResult.IsError = true;
                errorResult.Message = new List<KeyValue> { new KeyValue() { Key = "InnerException", Value = CommonHelper.ExceptionMessage() } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, errorResult);
            }
        }


        [HttpPost]
        [Route("SaveCollegeChoice")]
        public async Task<IHttpActionResult> SaveCollegeChoice(CollegeChoiceModel model)
        {
            bool isNew = false;

            if (model == null)
            {
                return BadRequest("Empty data");
            }
            if (!ModelState.IsValid)
            {
                return BadRequest(ModelState);
            }

            try
            {
                var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                var userId = user.UserId;

                if (model.UserId.HasValue && model.UserId > 0)
                {
                    userId = model.UserId ?? 0;
                }
                isNew = model.CollegeChoiceId == 0 ? true : false;
                if (isNew)
                {
                    var totalCollegeCount = _playerCollegeChoiceService.Query(x => x.UserId == userId && x.IsActive == true && x.DeletedDate == null).Select().Count();
                    if (totalCollegeCount < 10)
                    {
                        var playerCollegeChoice = new PlayerCollegeChoice
                        {
                            CollegePriority = model.CollegePriority,
                            CreatedBy = user.UserId,
                            CreatedDate = DateTime.UtcNow,
                            FinancialAid = model.FinancialAid,
                            IsActive = true,
                            MajorSubject = model.MajorSubject,
                            TopCollegeName = model.CollegeName,
                            UserId = userId,
                            VisibilityMode =
                                Enum.IsDefined(typeof(CommonEnums.VisibilityMode), model.VisibilityMode)
                                    ? model.VisibilityMode
                                    : (int?)null
                        };
                        _playerCollegeChoiceService.Insert(playerCollegeChoice);
                    }
                    else
                    {
                        ModelState.AddModelError("", "Max number of College/University has reached. Please remove any one to add new one.");
                        return BadRequest(ModelState);
                    }
                }
                else
                {
                    var playerCollegeChoice = _playerCollegeChoiceService.Query(x => x.CollegeChoiceId == model.CollegeChoiceId && x.IsActive && x.DeletedDate == null).Select().FirstOrDefault();
                    if (playerCollegeChoice == null || playerCollegeChoice.UserId != userId)
                    {
                        ModelState.AddModelError("", "College information not found");
                        return BadRequest(ModelState);
                    }
                    playerCollegeChoice.CollegePriority = model.CollegePriority;
                    playerCollegeChoice.FinancialAid = model.FinancialAid;
                    playerCollegeChoice.IsActive = true;
                    playerCollegeChoice.MajorSubject = model.MajorSubject;
                    playerCollegeChoice.TopCollegeName = model.CollegeName;
                    playerCollegeChoice.VisibilityMode = Enum.IsDefined(typeof(CommonEnums.VisibilityMode), model.VisibilityMode) ? model.VisibilityMode : (int?)null;
                    playerCollegeChoice.UpdatedBy = user.UserId;
                    playerCollegeChoice.UpdatedDate = DateTime.UtcNow;
                    _playerCollegeChoiceService.Update(playerCollegeChoice);
                }
                _unitOfWorkAsync.SaveChanges();
                return Ok();
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(model)));
                var exceptionResult = new CommonResponseModel
                {
                    IsError = true,
                    Message = new List<KeyValue> { new KeyValue() { Key = "InnerException", Value = CommonHelper.ExceptionMessage() } }
                };
                return Content(HttpStatusCode.BadRequest, exceptionResult);
            }
        }

        [HttpDelete]
        [Route("DelCollegeChoice/{id}/{userId?}")]
        public async Task<IHttpActionResult> DelCollegeChoice(int id, int? userId = 0)
        {
            try
            {
                var getUserTask = _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                var collegeChoice = _playerCollegeChoiceService.Query(x => x.DeletedDate == null && x.CollegeChoiceId == id).Select().FirstOrDefault();
                if (collegeChoice == null)
                {
                    NotFound();
                }
                UserInfo user = await getUserTask;
                if (user.UserId != collegeChoice.UserId)
                {
                    Unauthorized();
                }

                if (userId > 0)
                {
                    collegeChoice.CreatedBy = user.UserId;
                }
                collegeChoice.DeletedBy = user.UserId;
                collegeChoice.DeletedDate = DateTime.UtcNow;
                _playerCollegeChoiceService.Update(collegeChoice);
                _unitOfWorkAsync.SaveChanges();
                return Ok();
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                var exceptionResult = new CommonResponseModel();
                exceptionResult.IsError = true;
                exceptionResult.Message = new List<KeyValue> { new KeyValue() { Key = "InnerException", Value = CommonHelper.ExceptionMessage() } };
                return Content(HttpStatusCode.BadRequest, exceptionResult);
            }
        }
        #endregion

        #region UserAgent

        [HttpGet]
        [Route("GetUserAgent")]
        public async Task<HttpResponseMessage> GetUserAgent([FromUri] int? userId = 0)
        {
            try
            {
                var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                var _userId = user.UserId;
                if (userId > 0)
                {
                    _userId = userId ?? 0;
                }
                var query = _userAgentService.Query(x => x.IsActive && x.DeletedDate == null && x.UserId == _userId).Select(x => new UserAgentModel()
                {
                    AgentId = x.AgentId,
                    Address1 = x.Address1,
                    Address2 = x.Address2,
                    AgentCompany = x.AgentCompany,
                    AgentFirstName = x.AgentFirstName,
                    AgentLastName = x.AgentLastName,
                    CellNumber = x.CellNumber,
                    City = x.City,
                    CountryId = x.CountryId ?? 0,
                    CountryName = x.Country.CountryName,
                    Email = x.Email,
                    IsCurrentAgent = x.IsCurrentAgent ?? false,
                    PhoneNumber = x.PhoneNumber,
                    StateId = x.StateId,
                    StateName = x.StateProvince.StateName,
                    VisibilityMode = x.VisibilityMode,
                    ZipCode = x.ZipCode
                });

                var model = query.ToList();
                var outputModel = new CommonResponseModel();
                outputModel.Data = model;
                outputModel.Message = new List<KeyValue>();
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
                            new KeyValue()
                            {
                                Key = "InnerException",
                                Value =CommonHelper.ExceptionMessage()
                            }
                        }
                };
                return Request.CreateResponse(HttpStatusCode.BadRequest, exceptionResult);
            }
        }

        [HttpPost]
        [Route("SaveUserAgent")]
        public async Task<IHttpActionResult> SaveUserAgent(UserAgentModel model)
        {
            bool isNew = false;

            if (model == null)
            {
                return BadRequest("Empty data");
            }
            if (!ModelState.IsValid)
            {
                return BadRequest(ModelState);
            }

            try
            {
                UserInfo user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);

                var userId = user.UserId;

                if (model.UserId.HasValue && model.UserId > 0)
                {
                    userId = model.UserId ?? 0;
                }

                isNew = model.AgentId == 0 ? true : false;

                if (isNew)
                {
                    UserAgent userAgent = new UserAgent();
                    userAgent.AgentId = model.AgentId;
                    userAgent.Address1 = model.Address1;
                    userAgent.Address2 = model.Address2;
                    userAgent.AgentCompany = model.AgentCompany;
                    userAgent.AgentFirstName = model.AgentFirstName;
                    userAgent.AgentLastName = model.AgentLastName;
                    userAgent.CellNumber = model.CellNumber;
                    userAgent.City = model.City;
                    userAgent.CountryId = model.CountryId;
                    userAgent.CreatedBy = user.UserId;
                    userAgent.CreatedDate = DateTime.UtcNow;
                    userAgent.Email = model.Email;
                    userAgent.IsActive = true;
                    userAgent.IsCurrentAgent = model.IsCurrentAgent;
                    userAgent.PhoneNumber = model.PhoneNumber;
                    userAgent.StateId = model.StateId;
                    userAgent.UserId = userId;
                    userAgent.VisibilityMode = Enum.IsDefined(typeof(CommonEnums.VisibilityMode), model.VisibilityMode) ? model.VisibilityMode : (int?)null;
                    userAgent.ZipCode = model.ZipCode;

                    _userAgentService.Insert(userAgent);
                }
                else
                {
                    UserAgent userAgent = _userAgentService.Query(x => x.AgentId == model.AgentId && x.IsActive && x.DeletedDate == null).Select().FirstOrDefault();

                    if (userAgent == null || userAgent.UserId != userId)
                    {
                        ModelState.AddModelError("", "Agent Information not found for update");
                        return BadRequest(ModelState);
                    }
                    if (userId > 0)
                    {
                        userAgent.CreatedBy = user.UserId;
                    }
                    userAgent.AgentId = model.AgentId;
                    userAgent.Address1 = model.Address1;
                    userAgent.Address2 = model.Address2;
                    userAgent.AgentCompany = model.AgentCompany;
                    userAgent.AgentFirstName = model.AgentFirstName;
                    userAgent.AgentLastName = model.AgentLastName;
                    userAgent.CellNumber = model.CellNumber;
                    userAgent.City = model.City;
                    userAgent.CountryId = model.CountryId;
                    userAgent.Email = model.Email;
                    userAgent.IsActive = true;
                    userAgent.IsCurrentAgent = model.IsCurrentAgent;
                    userAgent.PhoneNumber = model.PhoneNumber;
                    userAgent.StateId = model.StateId;
                    userAgent.VisibilityMode = Enum.IsDefined(typeof(CommonEnums.VisibilityMode), model.VisibilityMode) ? model.VisibilityMode : (int?)null;
                    userAgent.ZipCode = model.ZipCode;
                    userAgent.UpdatedDate = DateTime.UtcNow;
                    userAgent.UpdatedBy = user.UserId;
                    _userAgentService.Update(userAgent);
                }
                _unitOfWorkAsync.SaveChanges();
                return Ok();
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(model)));
                var exceptionResult = new CommonResponseModel();
                exceptionResult.IsError = true;
                exceptionResult.Message = new List<KeyValue> { new KeyValue() { Key = "InnerException", Value = CommonHelper.ExceptionMessage() } };
                return Content(HttpStatusCode.BadRequest, exceptionResult);
            }
        }

        [HttpDelete]
        [Route("DelUserAgent/{id}/{userId?}")]
        public async Task<IHttpActionResult> DelUserAgent(int id, int? userId = 0)
        {
            try
            {
                Task<UserInfo> getUserTask = _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                UserAgent userAgent = _userAgentService.Query(x => x.DeletedDate == null && x.AgentId == id).Select().FirstOrDefault();
                if (userAgent == null)
                {
                    NotFound();
                }
                UserInfo user = await getUserTask;
                if (user.UserId != userAgent.UserId)
                {
                    Unauthorized();
                }
                if (userId > 0)
                {
                    userAgent.CreatedBy = user.UserId;
                }
                userAgent.DeletedBy = user.UserId;
                userAgent.DeletedDate = DateTime.UtcNow;
                _userAgentService.Update(userAgent);
                _unitOfWorkAsync.SaveChanges();
                return Ok();
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                var exceptionResult = new CommonResponseModel();
                exceptionResult.IsError = true;
                exceptionResult.Message = new List<KeyValue> { new KeyValue() { Key = "InnerException", Value = CommonHelper.ExceptionMessage() } };
                return Content(HttpStatusCode.BadRequest, exceptionResult);
            }
        }
        #endregion


        #region UserDocument

        private MultipartFormDataStreamProvider GetMultipartProvider(string folderPath)
        {
            var uploadFolder = folderPath; // you could put this to web.config
            if (!Directory.Exists(uploadFolder))
                Directory.CreateDirectory(uploadFolder);
            return new MultipartFormDataStreamProvider(uploadFolder);
        }

        // Extracts Request FormatData as a strongly typed model
        private object GetFormData<T>(MultipartFormDataStreamProvider result)
        {
            if (result.FormData.HasKeys())
            {
                var unescapedFormData = Uri.UnescapeDataString(result.FormData
                    .GetValues(0).FirstOrDefault() ?? String.Empty);
                if (!String.IsNullOrEmpty(unescapedFormData))
                    return JsonConvert.DeserializeObject<T>(unescapedFormData);
            }

            return null;
        }

        private string GetDeserializedFileName(MultipartFileData fileData)
        {
            var fileName = FileNameGet(fileData);
            return JsonConvert.DeserializeObject(fileName).ToString();
        }

        public string FileNameGet(MultipartFileData fileData)
        {
            if (fileData == null)
                return string.Empty;
            return fileData.Headers.ContentDisposition.FileName;
        }

        private class UserOrganizations
        {
            public int OrgId { get; set; }
            public int UserDocId { get; set; }
            public string OrgName { get; set; }
        }

        [HttpGet]
        [Route("GetUserDocument")]
        public async Task<HttpResponseMessage> GetUserDocument([FromUri] int? userId = 0)
        {
            try
            {
                var uri = HttpContext.Current.Request.Url.Scheme + "://" + HttpContext.Current.Request.Url.Authority + HttpContext.Current.Request.ApplicationPath;
                var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                var _userId = user.UserId;
                if (userId > 0)
                {
                    _userId = userId ?? 0;
                }
                var query = _userDocService.Query(x => x.IsActive && x.DeletedDate == null && (x.UserInfo.UserId == _userId || x.IsSystemDoc == true)).Select(x => new UserDocumentModel()
                {
                    UserDocId = x.UserDocId,
                    DocumentPath = uri + x.DocumentPath,
                    DocTypeId = x.DocumentTypeId ?? 0,
                    DocumentTypeName = x.DocumentType.DocumentName,
                    DocName = x.DocumentTypeName,
                    FileType = x.FileType,
                    IsSystemDoc = x.IsSystemDoc ?? false,
                    ShareWithRecCoach = x.ShareWithRecCoach ?? false,
                    //VisibilityMode= x.VisibilityMode,
                    FileName = x.PhysicalDocumentName
                }).OrderByDescending(x => x.IsSystemDoc).ThenBy(x => x.UserDocId).ToList();

                var docIds = query.Select(x => x.UserDocId).ToArray();
                var sharedOrgs = _docSharedWithService.Query(x => x.IsActive && x.DeletedDate == null && docIds.Contains(x.UserDocId)).Select(x => new UserOrganizations() { OrgId = x.OrganizationId ?? 0, UserDocId = x.UserDocId, OrgName = x.OrganizationInfo.OrganizationName }).ToList();
                foreach (var item in query)
                {
                    var extension = Path.GetExtension(item.DocumentPath);
                    string imagefile;
                    switch (extension)
                    {
                        case ".doc":
                        case ".docx":
                        case ".ppt":
                        case ".pptx":

                            imagefile = "doc.png";
                            break;
                        case ".pdf":
                            imagefile = "pdf.png";
                            break;
                        case ".xls":
                        case ".xlsx":
                            imagefile = "excel.png";
                            break;
                        case ".XLS":
                        case ".XLSX":
                            imagefile = "excel.png";
                            break;
                        case ".jpg":
                        case ".jpeg":
                        case ".png":
                            imagefile = "img.png";
                            break;
                        default:
                            imagefile = "doc.png";
                            break;
                    }

                    item.ThumbImagePath = uri + "Content/images/" + imagefile;
                    var docwiseOrgs = sharedOrgs.Where(x => x.UserDocId == item.UserDocId);
                    item.DocSharedOrgs = docwiseOrgs.Select(x => x.OrgId).ToArray();
                    item.DocSharedOrgNames = string.Join(", ", docwiseOrgs.Select(x => x.OrgName).ToArray());
                }

                var outputModel = new CommonResponseModel();
                outputModel.Data = query;
                outputModel.Message = new List<KeyValue>();
                return Request.CreateResponse(HttpStatusCode.OK, outputModel);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                var exceptionResult = new CommonResponseModel();
                exceptionResult.IsError = true;
                exceptionResult.Message = new List<KeyValue> { new KeyValue() { Key = "InnerException", Value = CommonHelper.ExceptionMessage() } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, exceptionResult);
            }
        }

        [AllowAnonymous]
        [HttpGet]
        [Route("GetUserDocumentByGuId/{guId}")]
        public async Task<HttpResponseMessage> GetUserDocumentByGuId(Guid guId)
        {
            try
            {
                var user = _userInfoService.Query(x => x.UserCode == guId).Select().FirstOrDefault();
                var uri = HttpContext.Current.Request.Url.Scheme + "://" + HttpContext.Current.Request.Url.Authority + HttpContext.Current.Request.ApplicationPath;

                var query = _userDocService.Query(x => x.IsActive && x.DeletedDate == null && (x.UserInfo.UserId == user.UserId) && x.ShareWithRecCoach == true).Select(x => new UserDocumentModel()
                {
                    UserDocId = x.UserDocId,
                    DocumentPath = uri + x.DocumentPath,
                    DocTypeId = x.DocumentTypeId ?? 0,
                    DocumentTypeName = x.DocumentType.DocumentName,
                    DocName = x.DocumentTypeName,
                    FileType = x.FileType,
                    //IsSystemDoc = x.IsSystemDoc ?? false,
                    ShareWithRecCoach = x.ShareWithRecCoach ?? false,
                    DocumentGUID = x.DocumentGUID,
                    FileName = x.PhysicalDocumentName
                }).OrderByDescending(x => x.UserDocId).ToList();

                var docIds = query.Select(x => x.UserDocId).ToArray();
                var sharedOrgs = _docSharedWithService.Query(x => x.IsActive && x.DeletedDate == null && docIds.Contains(x.UserDocId)).Select(x => new UserOrganizations() { OrgId = x.OrganizationId ?? 0, UserDocId = x.UserDocId, OrgName = x.OrganizationInfo.OrganizationName }).ToList();
                foreach (var item in query)
                {
                    var extension = Path.GetExtension(item.DocumentPath);
                    string imagefile;
                    switch (extension)
                    {
                        case ".doc":
                        case ".docx":
                        case ".ppt":
                        case ".pptx":

                            imagefile = "doc.png";
                            break;
                        case ".pdf":
                            imagefile = "pdf.png";
                            break;
                        case ".xls":
                        case ".xlsx":
                            imagefile = "excel.png";
                            break;
                        case ".XLS":
                        case ".XLSX":
                            imagefile = "excel.png";
                            break;
                        case ".jpg":
                        case ".jpeg":
                        case ".png":
                            imagefile = "img.png";
                            break;
                        default:
                            imagefile = "doc.png";
                            break;
                    }

                    item.ThumbImagePath = uri + "Content/images/" + imagefile;
                    var docwiseOrgs = sharedOrgs.Where(x => x.UserDocId == item.UserDocId);
                    item.DocSharedOrgs = docwiseOrgs.Select(x => x.OrgId).ToArray();
                    item.DocSharedOrgNames = string.Join(", ", docwiseOrgs.Select(x => x.OrgName).ToArray());
                }

                var outputModel = new CommonResponseModel();
                outputModel.Data = query;
                outputModel.Message = new List<KeyValue>();
                return Request.CreateResponse(HttpStatusCode.OK, outputModel);
            }
            catch (Exception e)
            {
                var exceptionResult = new CommonResponseModel();
                exceptionResult.IsError = true;
                if (e is FormatException)
                {
                    exceptionResult.Message = new List<KeyValue> { new KeyValue() { Key = "InnerException", Value = CommonHelper.ExceptionMessage() } };
                }
                return Request.CreateResponse(HttpStatusCode.BadRequest, exceptionResult);
            }

        }

        [AllowAnonymous]
        [HttpGet]
        [Route("DownloadPlayerDocByGuid/{guId}")]
        public async Task<HttpResponseMessage> DownloadPlayerDocByGuid(Guid guId)
        {
            var orgPlayerDoc = _userDocService.Query(x => x.IsActive && x.DeletedDate == null && x.DocumentGUID == guId).Select().FirstOrDefault();
            if (orgPlayerDoc == null)
                return Request.CreateResponse(HttpStatusCode.NotFound, "File not found!");

            var path = HttpContext.Current.Server.MapPath("~/" + orgPlayerDoc.DocumentPath);
            var result = new HttpResponseMessage(HttpStatusCode.OK);
            var stream = new FileStream(path, FileMode.Open);
            result.Content = new StreamContent(stream);
            result.Content.Headers.ContentDisposition = new ContentDispositionHeaderValue("Attachment")
            {
                FileName = Path.GetFileName(orgPlayerDoc.PhysicalDocumentName)
            };
            result.Content.Headers.ContentType =
                new MediaTypeHeaderValue("application/octet-stream");
            return result;
        }


        [HttpGet]
        [Route("GetUserDocumentV2")]
        public async Task<HttpResponseMessage> GetUserDocumentV2([FromUri] UserDocParmsModel model)
        {
            try
            {
                var uri = HttpContext.Current.Request.Url.Scheme + "://" + HttpContext.Current.Request.Url.Authority + HttpContext.Current.Request.ApplicationPath;
                var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                var _userId = user.UserId;
                if (model.UserId > 0)
                {
                    _userId = model.UserId ?? 0;
                }

                string msgType = "", msgText = "";
                var playerDocViewModel = new OrgPlayerDocsViewModel()
                {
                    UserId = _userId,
                    OrgId = null,
                    PageNumber = model.PageNumber,
                    PageSize = model.PageSize,
                    PlayerId = null,
                    Url = uri
                };

                var data = _organizationViewModelService.GetPlayerDocAndOrgPlayerDocViewModelkSrvV2(playerDocViewModel);

                var docListData = (List<OrgPlayerDocModel>)data.Data;

                //var query = _userDocService.Query(x => x.IsActive && x.DeletedDate == null && x.UserInfo.UserId == _userId).Select(x => new UserDocumentModel()
                //{
                //    UserDocId = x.UserDocId,
                //    DocumentPath = uri + x.DocumentPath,
                //    DocTypeId = x.DocumentTypeId ?? 0,
                //    DocumentTypeName = x.DocumentType.DocumentName,
                //    DocName = x.DocumentTypeName,
                //    FileType = x.FileType,
                //    //VisibilityMode= x.VisibilityMode,
                //    FileName = x.PhysicalDocumentName
                //}).ToList();

                var docIds = docListData.Select(x => x.UserDocId).ToArray();
                var sharedOrgs = _docSharedWithService.Query(x => x.IsActive && x.DeletedDate == null && docIds.Contains(x.UserDocId)).Select(x => new UserOrganizations() { OrgId = x.OrganizationId ?? 0, UserDocId = x.UserDocId, OrgName = x.OrganizationInfo.OrganizationName }).ToList();
                foreach (var item in docListData)
                {
                    var extension = Path.GetExtension(item.DocumentPath);
                    string imagefile;
                    switch (extension)
                    {
                        case ".doc":
                        case ".docx":
                        case ".ppt":
                        case ".pptx":

                            imagefile = "doc.png";
                            break;
                        case ".pdf":
                            imagefile = "pdf.png";
                            break;
                        case ".xls":
                        case ".xlsx":
                            imagefile = "excel.png";
                            break;
                        case ".XLS":
                        case ".XLSX":
                            imagefile = "excel.png";
                            break;
                        case ".jpg":
                        case ".jpeg":
                        case ".png":
                            imagefile = "img.png";
                            break;
                        default:
                            imagefile = "doc.png";
                            break;
                    }

                    item.ThumbImagePath = uri + "Content/images/" + imagefile;
                    var docwiseOrgs = sharedOrgs.Where(x => x.UserDocId == item.UserDocId);
                    // item.DocSharedOrgs = docwiseOrgs.Select(x => x.OrgId).ToArray();
                    // item.DocSharedOrgNames = string.Join(", ", docwiseOrgs.Select(x => x.OrgName).ToArray());
                }

                var outputModel = new CommonResponseModel();
                outputModel.Data = docListData;
                outputModel.Pagination = data.Pagination;
                outputModel.Message = new List<KeyValue>();
                return Request.CreateResponse(HttpStatusCode.OK, outputModel);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                var exceptionResult = new CommonResponseModel();
                exceptionResult.IsError = true;
                exceptionResult.Message = new List<KeyValue> { new KeyValue() { Key = "InnerException", Value = CommonHelper.ExceptionMessage() } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, exceptionResult);
            }
        }

        [HttpGet]
        [Route("DownloadUserDocument/{id}")]
        public async Task<HttpResponseMessage> DownloadUserDocument(int id)
        {
            var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var userDoc = _userDocService.Query(x => (x.UserId == user.UserId || x.IsSystemDoc == true) && x.UserDocId == id && x.IsActive && x.DeletedDate == null).Select().FirstOrDefault();
            if (userDoc != null)
            {
                var path = HttpContext.Current.Server.MapPath("~/" + userDoc.DocumentPath);
                HttpResponseMessage result = new HttpResponseMessage(HttpStatusCode.OK);
                var stream = new FileStream(path, FileMode.Open);
                result.Content = new StreamContent(stream);
                result.Content.Headers.ContentDisposition = new ContentDispositionHeaderValue("Attachment")
                {
                    FileName = Path.GetFileName(userDoc.PhysicalDocumentName)
                };
                result.Content.Headers.ContentType =
                    new MediaTypeHeaderValue("application/octet-stream");
                return result;
            }
            return this.Request.CreateResponse(HttpStatusCode.NotFound, "The document does not exist or you do not have sufficient permission to access it.");

        }

        [HttpPost]
        [Route("UploadUserDocument")]
        public async Task<HttpResponseMessage> UploadUserDocument()
        {
            if (!Request.Content.IsMimeMultipartContent())
            {
                return this.Request.CreateResponse(HttpStatusCode.UnsupportedMediaType);
            }
            var uploadedFilePath = string.Empty;
            var actualDocPath = string.Empty;
            try
            {
                var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                string relativePath = "~/UserDocuments/" + user.UserCode;
                var userDocPath = HttpContext.Current.Server.MapPath(relativePath);
                var provider = GetMultipartProvider(userDocPath);
                var multiPartResult = await Request.Content.ReadAsMultipartAsync(provider);
                // On upload, files are given a generic name like "BodyPart_26d6abe1-3ae1-416a-9429-b35f15e6e5d5"
                // so this is how you can get the original file name
                var originalFileName = GetDeserializedFileName(multiPartResult.FileData.First());
                string mimeType = UtilityHelpers.GetContentType(originalFileName);
                //This is formData
                UploadDocumentModel documentModel = (UploadDocumentModel)GetFormData<UploadDocumentModel>(multiPartResult);
                var userId = user.UserId;
                if (documentModel.UserId.HasValue && documentModel.UserId > 0)
                {
                    userId = documentModel.UserId ?? 0;
                }
                var keyValueError = new List<KeyValue>();
                if (string.IsNullOrEmpty(documentModel.DocName))
                {
                    // return Request.CreateResponse(HttpStatusCode.BadRequest, "Document Name is required");
                    keyValueError.Add(new KeyValue { Value = "Document Name is required" });
                }
                if (documentModel.DocTypeId == null || documentModel.DocTypeId <= 0)
                {
                    //return Request.CreateResponse(HttpStatusCode.BadRequest, "Doc Type is required");
                    keyValueError.Add(new KeyValue { Value = "Doc Type is required" });
                }
                var allowedExtensions = new string[] { ".jpeg", ".jpg", ".png", ".xls", ".xlsx", ".pdf", ".doc", ".docx", ".ppt", ".pptx" };
                var extension = Path.GetExtension(originalFileName).ToLower();
                if (!allowedExtensions.Contains(extension.ToLower()))
                {
                    // File.Delete(multiPartResult.FileData.First().LocalFileName);
                    //return Request.CreateResponse(HttpStatusCode.BadRequest, "File type is not allowed.");
                    keyValueError.Add(new KeyValue { Value = "File type is not allowed." });
                }
                // uploadedFileInfo object will give you some additional stuff like file length,
                // creation time, directory name, a few filesystem methods etc..
                var uploadedFileInfo = new FileInfo(multiPartResult.FileData.First().LocalFileName);
                uploadedFilePath = uploadedFileInfo.FullName;
                if (uploadedFileInfo.Length > CommonHelper.ConvertMegabytesToBytes(CommonHelper.UserDocumentMaxSizeInMb())) // file size should not be greater than 6 MB
                {
                    keyValueError.Add(new KeyValue { Value = string.Format("File size should not exceed {0} MB.", CommonHelper.UserDocumentMaxSizeInMb()) });
                    // uploadedFileInfo.Delete();
                    // return Request.CreateResponse(HttpStatusCode.BadRequest, string.Format("File size should not exceed {0} MB.", CommonHelper.UserDocumentMaxSizeInMb()));
                }
                if (keyValueError.Any())
                {
                    File.Delete(multiPartResult.FileData.First().LocalFileName);
                    var output = new CommonResponseModel();
                    output.IsError = true;
                    output.Message = keyValueError;
                    return Request.CreateResponse(HttpStatusCode.BadRequest, output);
                }

                string msgType = string.Empty, msgText = string.Empty;
                _userProfileService.GetDocumentValidation(userId, documentModel.DocTypeId ?? 0, ref msgType, ref msgText);
                if (msgType != "OK" && msgType != "")
                {
                    //ModelState.AddModelError("", msgText);
                    uploadedFileInfo.Delete();
                    return Request.CreateResponse(HttpStatusCode.BadRequest, msgText);
                }
                _unitOfWorkAsync.BeginTransaction();
                var serverFileName = Guid.NewGuid().ToString() + extension;
                actualDocPath = userDocPath + "/" + serverFileName;
                uploadedFileInfo.CopyTo(actualDocPath, true);
                // save to DB
                UserDoc userDoc = new UserDoc()
                {
                    CreatedBy = user.UserId,
                    CreatedDate = DateTime.UtcNow,
                    DocumentPath = relativePath.Substring(2, relativePath.Length - 2) + "/" + serverFileName,
                    DocumentTypeId = documentModel.DocTypeId,
                    FileType = mimeType ?? Path.GetExtension(originalFileName),
                    IsActive = true,
                    PhysicalDocumentName = originalFileName,
                    DocumentTypeName = documentModel.DocName,
                    UserId = userId,
                    DocumentGUID = Guid.NewGuid(),
                    ShareWithRecCoach = documentModel.ShareWithRecCoach ?? false
                    //VisibilityMode =Enum.IsDefined(typeof(CommonEnums.VisibilityMode), documentModel.VisibilityMode) ? documentModel.VisibilityMode : (int?)null
                };
                _userDocService.Insert(userDoc);
                var docSharedWith = new List<DocSharedWith>();
                foreach (var item in documentModel.DocSharedOrgs)
                {
                    var sharedOrganization = new DocSharedWith()
                    {
                        CreatedBy = user.UserId,
                        CreatedDate = DateTime.UtcNow,
                        IsActive = true,
                        OrganizationId = item,
                        UserDocId = userDoc.UserDocId
                    };
                    _docSharedWithService.Insert(sharedOrganization);
                }

                _unitOfWorkAsync.SaveChanges();
                _unitOfWorkAsync.Commit();
                uploadedFileInfo.Delete();

                // send notification for each organization
                foreach (var item in documentModel.DocSharedOrgs)
                {
                    var docTypeName = userDoc.DocumentType != null ? userDoc.DocumentType.DocumentName : _documentTypeService.Query(x => x.IsActive && x.DeletedDate == null && x.DocumentTypeId == documentModel.DocTypeId).Select(x => x.DocumentName).FirstOrDefault();
                    _notificationViewModelService.SendUserDocAddedNotif(docTypeName, user, item);
                }
                return this.Request.CreateResponse(HttpStatusCode.OK);
            }
            catch (Exception ex)
            {
                _unitOfWorkAsync.Rollback();
                if (File.Exists(uploadedFilePath))
                {
                    File.Delete(uploadedFilePath);
                }
                if (File.Exists(actualDocPath))
                {
                    File.Delete(actualDocPath);
                }
                ErrorSignal.FromCurrentContext().Raise(ex);
                return Request.CreateResponse(HttpStatusCode.BadRequest, CommonHelper.ExceptionMessage());
            }

        }

        [HttpPost]
        [Route("EditUserDocument")]
        public async Task<IHttpActionResult> EditUserDocument(UploadDocumentModel model)
        {
            if (!ModelState.IsValid)
            {
                return BadRequest(ModelState);
            }
            try
            {
                var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                var userDoc = _userDocService.Query(x => x.UserDocId == model.UserDocId).Select().FirstOrDefault();
                if (userDoc == null)
                {
                    return NotFound();
                }
                if (userDoc.IsSystemDoc == true)
                {
                    ModelState.AddModelError("", "System documents cannot be modified or deleted!");
                    return BadRequest(ModelState);
                }

                var docTypeLimit = _documentTypeService.Queryable().Where(x => x.DocumentTypeId == model.DocTypeId).Select(x => x.MaxNumber).FirstOrDefault();

                var existingSharedDocsInOrgs = _userDocService.Query(x => x.DocumentTypeId == model.DocTypeId && x.UserInfo.UserId == user.UserId && x.DeletedDate == null).Select().ToList();

                if (model.DocTypeId != model.PreviousDocTypeId)
                {
                    if (existingSharedDocsInOrgs.Count() == docTypeLimit)
                    {
                        ModelState.AddModelError("", "Document with same type already exists! Please delete existing one to upload new document.");
                        return BadRequest(ModelState);
                    }
                }

                //Check if other document exist with same type for same user: if exists, send already exist validation message
                //var checkDocTypeExists = _userDocService.Query(x => x.DocumentTypeId == model.DocTypeId && x.UserDocId != model.UserDocId && x.UserInfo.UserName == Thread.CurrentPrincipal.Identity.Name && x.DeletedDate == null).Select().ToList();
                //if (checkDocTypeExists.Count > 0)
                //{
                //    if (model.DocTypeName != "Others")
                //    {
                //        ModelState.AddModelError("", "Document with same type already exists! Please delete existing one to upload new document.");
                //        return BadRequest(ModelState);
                //    }
                //}


                //check if user is linked to organizations
                //var userOrganizations = _organizationInfoService.GetOrganizationListModelSelectModelByUserId(user.UserId).Select(x => x.Id).ToList();
                //bool containsAllOrgs = model.DocSharedOrgs.Except(userOrganizations).Any(); //checking if DocSharedOrgs has any element except that in userOrganizations
                //if (!containsAllOrgs)
                //{
                //    ModelState.AddModelError("", "Organization list contains invalid organizations");
                //    return BadRequest(ModelState);
                //}

                var userId = user.UserId;

                if (model.UserId.HasValue && model.UserId > 0)
                {
                    userId = model.UserId ?? 0;
                }

                userDoc.ShareWithRecCoach = model.ShareWithRecCoach;
                userDoc.DocumentTypeId = model.DocTypeId;
                userDoc.DocumentTypeName = model.DocName;
                _userDocService.Update(userDoc);


                var existingSharedOrgs = _docSharedWithService.Query(x => x.IsActive && x.UserDocId == model.UserDocId && x.DeletedDate == null).Select().ToList();
                var addedSharedOrgs = new List<DocSharedWith>();
                _unitOfWorkAsync.BeginTransaction();
                foreach (var orgId in model.DocSharedOrgs)
                {
                    var dbSharedOrgs = existingSharedOrgs.FirstOrDefault(x => x.OrganizationId == orgId);
                    if (dbSharedOrgs != null) continue;
                    var sharedOrg = new DocSharedWith()
                    {
                        CreatedBy = user.UserId,
                        CreatedDate = DateTime.UtcNow,
                        IsActive = true,
                        OrganizationId = orgId,
                        UserDocId = model.UserDocId
                    };
                    addedSharedOrgs.Add(sharedOrg);
                }
                _docSharedWithService.InsertRange(addedSharedOrgs);
                var nonexistingItems = existingSharedOrgs.Where(x => !model.DocSharedOrgs.Contains(x.OrganizationId ?? 0)).ToList();
                foreach (var item in nonexistingItems)
                {
                    _docSharedWithService.DeleteTemp(item, userId);
                }
                _unitOfWorkAsync.SaveChanges();
                _unitOfWorkAsync.Commit();

                var organization = _organizationInfoService.Queryable().Where((x => model.DocSharedOrgs.Contains(x.OrganizationId))).Select(x => x.OrganizationName).ToList<string>();
                var tempAdminCoachList = new List<int>();
                //var count = 1;
                List<int> AdminCoachList = new List<int>();
                foreach (var item in model.DocSharedOrgs)
                {
                    //var AdminCoachList = _organizationViewModelService.OrgAdminCoachListGet(item);
                    AdminCoachList = _organizationViewModelService.OrgAdminCoachListGetByCode(item);
                    tempAdminCoachList = tempAdminCoachList.Concat(AdminCoachList).ToList<int>();

                }

                var docTypeName = _documentTypeService.Queryable().Where(x => x.DocumentTypeId == model.DocTypeId).Select(x => x.DocumentName).FirstOrDefault().ToString();
                var organizationName = string.Join(", ", organization.ToArray()); ;

                // var AdminCoachList = _organizationViewModelService.OrgAdminCoachListGet(model.OrganizationId ?? 0);
                //var playerName = model.FirstName + " " + model.LastName;
                _notificationViewModelService.SendDocSharedNotification(tempAdminCoachList, organizationName, docTypeName, user.FullName, user.UserId);
                return Ok();
            }
            catch (Exception ex)
            {
                _unitOfWorkAsync.Rollback();
                ErrorSignal.FromCurrentContext().Raise(ex);
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(model)));
                ModelState.AddModelError("", CommonHelper.ExceptionMessage());
                return BadRequest(ModelState);
            }
        }

        [HttpDelete]
        [Route("DelUserDocument/{id}/{userId?}")]
        public async Task<IHttpActionResult> DelUserDocument(int id, int? userId = 0)
        {
            try
            {
                var getUserTask = _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                var userDoc = _userDocService.Query(x => x.DeletedDate == null && x.UserDocId == id).Select().FirstOrDefault();
                if (userDoc == null)
                {
                    return NotFound();
                }

                if (userDoc.IsSystemDoc == true)
                {
                    var exceptionResult = new CommonResponseModel();
                    exceptionResult.IsError = true;
                    exceptionResult.Message = new List<KeyValue> { new KeyValue() { Key = "InnerException", Value = "System Documents cannot be deleted!" } };
                    return Content(HttpStatusCode.BadRequest, exceptionResult);
                }
                var user = await getUserTask;
                var _userId = user.UserId;

                if (user.UserId != userDoc.UserId)
                {
                    Unauthorized();
                }

                if (userId > 0)
                {
                    _userId = userId ?? 0;
                    userDoc.CreatedBy = user.UserId;
                }

                userDoc.DeletedBy = user.UserId;
                userDoc.DeletedDate = DateTime.UtcNow;

                _userDocService.Update(userDoc);

                var sharedDocs = _docSharedWithService.Query(x => x.IsActive && x.UserDocId == id && x.DeletedDate == null).Select().ToList();

                foreach (var sharedItem in sharedDocs)
                {
                    sharedItem.DeletedBy = user.UserId;
                    if (userId > 0)
                        sharedItem.CreatedBy = user.UserId;
                    sharedItem.DeletedDate = DateTime.UtcNow;
                    _docSharedWithService.Update(sharedItem);
                }

                _unitOfWorkAsync.SaveChanges();

                try
                {
                    var delUserDoc = _userDocService.Query(x => x.DeletedDate != null && x.UserDocId == id && x.DeletedBy == _userId).Select().FirstOrDefault();
                    var delSharedDocs = _docSharedWithService.Query(x => x.UserDocId == id && x.DeletedDate != null && x.CreatedBy == _userId && x.DeletedBy != _userId).Select().ToList();
                    if (delSharedDocs != null && delSharedDocs.Count > 0)
                    {
                        var path = HttpContext.Current.Server.MapPath("~/" + delUserDoc.DocumentPath);

                        if (File.Exists(path))
                        {
                            File.Delete(path);
                        }
                    }
                    else
                    {
                        if (sharedDocs.Count == 0)
                        {
                            var path = HttpContext.Current.Server.MapPath("~/" + delUserDoc.DocumentPath);

                            if (File.Exists(path))
                            {
                                File.Delete(path);
                            }
                        }

                    }

                }
                catch (Exception ex)
                {
                    ErrorSignal.FromCurrentContext().Raise(ex);
                    var exceptionResult = new CommonResponseModel();
                    exceptionResult.IsError = true;
                    exceptionResult.Message = new List<KeyValue> { new KeyValue() { Key = "InnerException", Value = CommonHelper.ExceptionMessage() } };
                    return Content(HttpStatusCode.BadRequest, exceptionResult);
                }


                //To do: Move user document file to deleted folder
                return Ok();
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                var exceptionResult = new CommonResponseModel();
                exceptionResult.IsError = true;
                exceptionResult.Message = new List<KeyValue> { new KeyValue() { Key = "InnerException", Value = CommonHelper.ExceptionMessage() } };
                return Content(HttpStatusCode.BadRequest, exceptionResult);
            }
        }

        [HttpDelete]
        [Route("DelUserDocumentByORG/{id}/{userId?}/{orgId?}")]
        public async Task<IHttpActionResult> DelUserDocumentByORG(int id, int? userId = 0, int? orgId = 0)
        {
            try
            {
                var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);

                var cData = _organizationViewModelService.DeleteOrgUploadedDocForPlayer(userId, orgId, id);

                if (!cData.IsError)
                {
                    try
                    {
                        var userDoc = _userDocService.Query(x => x.DeletedDate != null && x.UserDocId == id).Select().FirstOrDefault();
                        var sharedDocs = _docSharedWithService.Query(x => x.UserDocId == id && x.OrganizationId == orgId && x.DeletedDate != null).Select().FirstOrDefault();

                        if (sharedDocs != null && userDoc != null)
                        {
                            var path = HttpContext.Current.Server.MapPath("~/" + userDoc.DocumentPath);

                            if (File.Exists(path))
                            {
                                File.Delete(path);
                            }
                        }
                    }
                    catch (Exception ex)
                    {
                        var exceptionResult = new CommonResponseModel();
                        exceptionResult.IsError = true;
                        exceptionResult.Message = new List<KeyValue> { new KeyValue() { Key = "Exception", Value = ex.Message.ToString() } };
                        return Content(HttpStatusCode.BadRequest, exceptionResult);
                    }

                    return Ok();
                }
                else
                {
                    var exceptionResult = new CommonResponseModel();
                    exceptionResult.IsError = true;
                    // exceptionResult.Message = new List<KeyValue> { new KeyValue() { Key = "Error Message", Value = cData.Message[0].Value.ToString() } };
                    foreach (var item in cData.Message)
                    {
                        exceptionResult.Message = new List<KeyValue> { new KeyValue() { Key = "Error Message", Value = item.Value.ToString() } };
                    }
                    return Content(HttpStatusCode.BadRequest, exceptionResult);
                }

            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                var exceptionResult = new CommonResponseModel();
                exceptionResult.IsError = true;
                exceptionResult.Message = new List<KeyValue> { new KeyValue() { Key = "InnerException", Value = CommonHelper.ExceptionMessage() } };
                return Content(HttpStatusCode.BadRequest, exceptionResult);
            }
        }


        [HttpDelete]
        [Route("DeletePlayerProfile/{currentPassword}")]
        public async Task<HttpResponseMessage> DeletePlayerProfile(string currentPassword)
        {
            if (currentPassword == "" || currentPassword == null)
            {
                var model = new CommonResponseModel();
                model.IsError = true;
                model.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Current password is required." } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, model);
            }

            var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var d = _userManager.IsVerifyCurrentPassword(user, currentPassword);
            if (d)
            {

                //return Request.CreateResponse(HttpStatusCode.OK, "");
                var data = _profileViewModelService.UserProfileInactivate();
                if (!data.IsError)
                {
                    return Request.CreateResponse(HttpStatusCode.OK, data);
                }
                else
                {
                    return Request.CreateResponse(HttpStatusCode.BadRequest, data);
                }
            }
            else
            {
                var model = new CommonResponseModel();
                model.IsError = true;
                model.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Invalid Data!" } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, model);
            }
        }



        #endregion

        #region Sport Preferred Positions

        [HttpGet]
        [Route("GetSportsInfo/{sportsId}/{userId}")]
        public async Task<HttpResponseMessage> GetSportsInfo(int sportsId, int userId = 0)
        {
            try
            {
                var requestingUserId = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name).UserId;

                if (userId <= 0)
                {
                    userId = requestingUserId;
                }

                var data = GetSportsInfoCommon(sportsId, userId);
                return Request.CreateResponse(HttpStatusCode.OK, data);

            }
            catch (Exception ex)
            {
                var outputModel = new CommonResponseModel();
                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Invalid Request" } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
            }

        }

        private CommonResponseModel GetSportsInfoCommon(int sportsId, int requestingUserId)
        {

            var sportPositions = _playerPositionService.Query(x => x.IsActive && x.DeletedDate == null && x.UserId == requestingUserId && x.OrganizationId == null && x.SportsId == sportsId).Select(x => new KeyPairs() { Key1 = x.SportsId ?? 0, Key2 = x.PositionId ?? 0, DisplayOrder = x.DisplayOrder ?? 0 }).OrderBy(x => x.DisplayOrder).ToList();
            var positionIds = sportPositions.Select(x => x.Key2).ToList();

            var positions = _positionService.Query(x => positionIds.Contains(x.PositionId)).Select(x => new SelectModel() { Id = x.PositionId, Value = x.PositionName }).ToList();
            //var orderedPositions = from sp in sportPositions
            //                       join p in positions
            //                           on sp.Key2 equals p.Id
            //                       orderby sp.DisplayOrder
            //                       select new SelectModel { Id = p.Id, Value = p.Value };
            var sportHitterTypes = _playerHitterTypeService.Query(x => x.IsActive && x.DeletedDate == null && x.UserId == requestingUserId && x.OrganizationId == null && x.SportsId == sportsId).Select(x => new KeyPairs() { Key1 = x.SportsId ?? 0, Key2 = x.HitterTypeId ?? 0, DisplayOrder = x.DisplayOrder ?? 0 }).OrderBy(x => x.DisplayOrder).ToList();
            var hitterTypeIds = sportHitterTypes.Select(x => x.Key2).ToList();
            var hitterTypes = _hitterTypeService.Query(x => hitterTypeIds.Contains(x.HitterTypeId)).Select(x => new SelectModel() { Id = x.HitterTypeId, Value = x.HitterTypeName }).ToList();
            var orderedHitterTypes = from sh in sportHitterTypes
                                     join h in hitterTypes
                                     on sh.Key2 equals h.Id
                                     orderby sh.DisplayOrder
                                     select new SelectModel { Id = h.Id, Value = h.Value };
            var draft = _playerDraftService.Query(x => x.IsActive && x.DeletedDate == null && x.UserId == requestingUserId && x.OrganizationId == null && x.SportsId == sportsId).Include(x => x.Position).Include(x => x.SportsType).Select().LastOrDefault();
            var model = new SportsInfoModel();

            /*
             Important Note:
             Previously, only parameter PlayerPositionIds was there. But SecondaryPositionIds was add later.
             Now new logic is that PlayerPositionIds will behave like PrimaryPosition logically.
             We will continue to save/get primary positions in PlayerPositionIds. And secondary position related data will be saved/get with word secondary. E.g SecondaryPositionId
             */

            var primaryPosition = _playerPositionService.Query(x => x.IsActive && x.DeletedDate == null && x.UserId == requestingUserId && x.OrganizationId == null && x.SportsId == sportsId && x.DisplayOrder == 1 && (x.IsSecondary == null || x.IsSecondary == false)).Select().FirstOrDefault();
            if(primaryPosition != null && primaryPosition.PositionId.Value > 0)
            {
                int primaryPositionId = primaryPosition.PositionId.Value;

                var primaryPositionIdsList = new List<int>();
                primaryPositionIdsList.Add(primaryPositionId);
                model.PlayerPositionIds = primaryPositionIdsList;

                var primaryPositionNameList = new List<string>();
                string primaryPositionName = _positionService.Query(x => x.PositionId == primaryPositionId).Select(x => x.PositionName).FirstOrDefault();
                primaryPositionNameList.Add(primaryPositionName);
                model.PlayerPositionNames = primaryPositionNameList;
            }

            var secondaryPosition = _playerPositionService.Query(x => x.IsActive && x.DeletedDate == null && x.UserId == requestingUserId && x.OrganizationId == null && x.SportsId == sportsId && x.DisplayOrder == 1 && x.IsSecondary == true).Select().FirstOrDefault();
            if (secondaryPosition != null && secondaryPosition.PositionId.Value > 0)
            {
                int secondaryPositionId = secondaryPosition.PositionId.Value;

                var secondaryPositionIdsList = new List<int>();
                secondaryPositionIdsList.Add(secondaryPositionId);
                model.PlayerPositionIdsSecondary = secondaryPositionIdsList;

                var secondaryPositionNameList = new List<string>();
                string secondaryPositionName = _positionService.Query(x => x.PositionId == secondaryPositionId).Select(x => x.PositionName).FirstOrDefault();
                secondaryPositionNameList.Add(secondaryPositionName);
                model.PlayerPositionNamesSecondary = secondaryPositionNameList;
            }

            model.HitterTypeIds = sportHitterTypes.Where(x => x.Key1 == sportsId).Select(x => x.Key2).ToList();
            model.HitterTypeNames = orderedHitterTypes.Where(x => model.HitterTypeIds.Contains(x.Id)).Select(x => x.Value).ToList();
            if (draft != null)
            {
                model.Biography = draft.Biography;
                model.SportId = draft.SportsId ?? 0;
                model.SportName = draft.SportsType.SportsName;
                model.DraftLeague = draft.DraftLeague;
                model.DraftPosition = draft.DraftPositionId ?? 0;
                if (draft.Position != null)
                    model.DraftPositionName = draft.Position.PositionName;
                model.DraftTeam = draft.DraftTeam;
                model.DraftYear = draft.DraftYear ?? 0;
                model.PreferredJerseyNumber = draft.PreferredJerseyNumber;
            }
            model.CommittedCollegeUniversity = "College/University/Organization";
            model.CommittedCollegeUniversityStatus = "Not Committed";

            var dominantPlaces = _sportsDominantPlaceService.Query(x => x.IsActive && x.DeletedDate == null && x.SportsId == sportsId);
            var playerSides = _playerDominantSideService.Query(x => x.IsActive && x.DeletedDate == null && x.UserId == requestingUserId);
            var sportsDomPlaces = dominantPlaces.Select(x => new DominantSideModel() { DominantPlaceId = x.DominantPlaceId, DominantPlaceName = x.DominantPlaceName }).ToList();
            var playerDomSides = playerSides.Select().ToList();
            var sportsDomSides = new List<DominantSideModel>();
            foreach (var item in sportsDomPlaces)
            {
                var dominantPlace = playerDomSides.FirstOrDefault(x => x.DominantPlaceId == item.DominantPlaceId);
                if (dominantPlace != null)
                {
                    item.DominantType = dominantPlace.DominantType;
                }

                sportsDomSides.Add(item);
            }
            model.PlayerDominantSides = sportsDomSides;

            var outputModel = new CommonResponseModel();
            outputModel.Data = model;
            outputModel.Message = new List<KeyValue>();
            return outputModel;

        }

        [HttpGet]
        [Route("GetSportsInfo/{sportsId}")]
        [Authorize]
        public async Task<HttpResponseMessage> GetSportsInfo(int sportsId)
        {
            var requestingUserId = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name).UserId;
            var data = GetSportsInfoCommon(sportsId, requestingUserId);
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }

        [AllowAnonymous]
        [HttpGet]
        [Route("GetSportsInfoByGuId/{sportsId}/{userGuId}")]
        public async Task<HttpResponseMessage> GetSportsInfoByGuId(int sportsId, Guid userGuId)
        {

            var user = _userInfoService.Query(x => x.UserCode == userGuId).Select().FirstOrDefault();

            var sportPositions = _playerPositionService.Query(x => x.IsActive && x.DeletedDate == null && x.UserId == user.UserId && x.OrganizationId == null && x.SportsId == sportsId).Select(x => new KeyPairs() { Key1 = x.SportsId ?? 0, Key2 = x.PositionId ?? 0, DisplayOrder = x.DisplayOrder ?? 0 }).OrderBy(x => x.DisplayOrder).ToList();
            var positionIds = sportPositions.Select(x => x.Key2).ToList();

            var positions = _positionService.Query(x => positionIds.Contains(x.PositionId)).Select(x => new SelectModel() { Id = x.PositionId, Value = x.PositionName }).ToList();
            var orderedPositions = from sp in sportPositions
                                   join p in positions
                                       on sp.Key2 equals p.Id
                                   orderby sp.DisplayOrder
                                   select new SelectModel { Id = p.Id, Value = p.Value };
            var sportHitterTypes = _playerHitterTypeService.Query(x => x.IsActive && x.DeletedDate == null && x.UserId == user.UserId && x.OrganizationId == null && x.SportsId == sportsId).Select(x => new KeyPairs() { Key1 = x.SportsId ?? 0, Key2 = x.HitterTypeId ?? 0, DisplayOrder = x.DisplayOrder ?? 0 }).OrderBy(x => x.DisplayOrder).ToList();
            var hitterTypeIds = sportHitterTypes.Select(x => x.Key2).ToList();
            var hitterTypes = _hitterTypeService.Query(x => hitterTypeIds.Contains(x.HitterTypeId)).Select(x => new SelectModel() { Id = x.HitterTypeId, Value = x.HitterTypeName }).ToList();
            var orderedHitterTypes = from sh in sportHitterTypes
                                     join h in hitterTypes
                                     on sh.Key2 equals h.Id
                                     orderby sh.DisplayOrder
                                     select new SelectModel { Id = h.Id, Value = h.Value };
            var draft = _playerDraftService.Query(x => x.IsActive && x.DeletedDate == null && x.UserId == user.UserId && x.OrganizationId == null && x.SportsId == sportsId).Include(x => x.Position).Include(x => x.SportsType).Select().LastOrDefault();
            var model = new SportsInfoModel
            {
                PlayerPositionIds = sportPositions.Where(x => x.Key1 == sportsId).Select(x => x.Key2).ToList()
            };
            model.PlayerPositionNames = orderedPositions.Where(x => model.PlayerPositionIds.Contains(x.Id)).Select(x => x.Value).ToList();
            model.HitterTypeIds = sportHitterTypes.Where(x => x.Key1 == sportsId).Select(x => x.Key2).ToList();
            model.HitterTypeNames = orderedHitterTypes.Where(x => model.HitterTypeIds.Contains(x.Id)).Select(x => x.Value).ToList();
            if (draft != null)
            {
                model.Biography = draft.Biography;
                model.SportId = draft.SportsId ?? 0;
                model.SportName = draft.SportsType.SportsName;
                model.DraftLeague = draft.DraftLeague;
                model.DraftPosition = draft.DraftPositionId ?? 0;
                if (draft.Position != null)
                    model.DraftPositionName = draft.Position.PositionName;
                model.DraftTeam = draft.DraftTeam;
                model.DraftYear = draft.DraftYear ?? 0;
                model.PreferredJerseyNumber = draft.PreferredJerseyNumber;
            }

            var dominantPlaces = _sportsDominantPlaceService.Query(x => x.IsActive && x.DeletedDate == null && x.SportsId == sportsId);
            var playerSides = _playerDominantSideService.Query(x => x.IsActive && x.DeletedDate == null && x.UserId == user.UserId);
            var sportsDomPlaces = dominantPlaces.Select(x => new DominantSideModel() { DominantPlaceId = x.DominantPlaceId, DominantPlaceName = x.DominantPlaceName }).ToList();
            var playerDomSides = playerSides.Select().ToList();
            var sportsDomSides = new List<DominantSideModel>();
            foreach (var item in sportsDomPlaces)
            {
                var dominantPlace = playerDomSides.FirstOrDefault(x => x.DominantPlaceId == item.DominantPlaceId);
                if (dominantPlace != null)
                {
                    item.DominantType = dominantPlace.DominantType;
                }

                sportsDomSides.Add(item);
            }
            model.PlayerDominantSides = sportsDomSides;

            var outputModel = new CommonResponseModel { Data = model, Message = new List<KeyValue>() };
            return Request.CreateResponse(HttpStatusCode.OK, outputModel);

        }
        [HttpGet]
        [Route("GetDominantPlaces/{sportsId}/{userId?}")]
        public async Task<HttpResponseMessage> GetDominantPlaces(int sportsId, int? userId = 0)
        {
            try
            {
                // var userName = Thread.CurrentPrincipal.Identity.Name;

                var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                var _userId = user.UserId;
                if (userId > 0)
                    _userId = userId ?? 0;

                var dominantPlaces = _sportsDominantPlaceService.Query(x => x.IsActive && x.DeletedDate == null && x.SportsId == sportsId);

                var playerSides = _playerDominantSideService.Query(x => x.IsActive && x.DeletedDate == null && x.UserInfo.UserId == _userId);

                var sportsDomPlaces = dominantPlaces.Select(x => new DominantSideModel() { DominantPlaceId = x.DominantPlaceId, DominantPlaceName = x.DominantPlaceName }).ToList();

                var playerDomSides = playerSides.Select().ToList();

                var result = new List<DominantSideModel>();
                foreach (var item in sportsDomPlaces)
                {
                    var dominantPlace = playerDomSides.FirstOrDefault(x => x.DominantPlaceId == item.DominantPlaceId);
                    if (dominantPlace != null)
                    {
                        item.DominantType = dominantPlace.DominantType;
                    }

                    result.Add(item);
                }

                var outputModel = new CommonResponseModel();
                outputModel.Data = result;
                outputModel.Message = new List<KeyValue>();
                return Request.CreateResponse(HttpStatusCode.OK, outputModel);

            }
            catch (Exception ex)
            {

                ErrorSignal.FromCurrentContext().Raise(ex);
                var exceptionResult = new CommonResponseModel();
                exceptionResult.IsError = true;
                exceptionResult.Message = new List<KeyValue> { new KeyValue() { Key = "InnerException", Value = CommonHelper.ExceptionMessage() } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, exceptionResult);

            }

        }



        [HttpGet]
        [Route("GetDominantPlacesByUserId/{sportsId}/{userId}")]
        public async Task<HttpResponseMessage> GetDominantPlacesByUserId(int sportsId, int userId)
        {
            try
            {
                var userName = Thread.CurrentPrincipal.Identity.Name;
                var dominantPlaces = _sportsDominantPlaceService.Query(x => x.IsActive && x.DeletedDate == null && x.SportsId == sportsId);
                var playerSides = _playerDominantSideService.Query(x => x.IsActive && x.DeletedDate == null && x.UserInfo.UserId == userId);
                var sportsDomPlaces = dominantPlaces.Select(x => new DominantSideModel() { DominantPlaceId = x.DominantPlaceId, DominantPlaceName = x.DominantPlaceName }).ToList();
                var playerDomSides = playerSides.Select().ToList();
                var result = new List<DominantSideModel>();
                foreach (var item in sportsDomPlaces)
                {
                    var dominantPlace = playerDomSides.FirstOrDefault(x => x.DominantPlaceId == item.DominantPlaceId);
                    if (dominantPlace != null)
                    {
                        item.DominantType = dominantPlace.DominantType;
                    }

                    result.Add(item);
                }

                var outputModel = new CommonResponseModel();
                outputModel.Data = result;
                outputModel.Message = new List<KeyValue>();
                return Request.CreateResponse(HttpStatusCode.OK, outputModel);

            }
            catch (Exception ex)
            {

                ErrorSignal.FromCurrentContext().Raise(ex);
                var exceptionResult = new CommonResponseModel();
                exceptionResult.IsError = true;
                exceptionResult.Message = new List<KeyValue> { new KeyValue() { Key = "InnerException", Value = CommonHelper.ExceptionMessage() } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, exceptionResult);

            }

        }


        [HttpPost]
        [Route("SaveSportsInfo")]
        public async Task<IHttpActionResult> SaveSportsInfo(PlayerPositionModel model)
        {
            if (!ModelState.IsValid)
            {
                return BadRequest(ModelState);
            }
            /*  if (model.PlayerPositionIds.Count == 0)
              {
                  ModelState.AddModelError("", "At least one preferred playing position should be selected.");
                  return BadRequest(ModelState);
              }*/
            var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var reqUser = user;
            if (model.UserId.HasValue && model.UserId > 0 && model.UserId != user.UserId)
            {
                //TO-Validation
                //Check requesting user have permission to change sports info or not.
                user = _userInfoService.Find(model.UserId);

                var inputmodel = new CheckAllowEditPlayerProfileInputModel
                {
                    UserId = user.UserId,
                    RequestingUserId = reqUser.UserId,
                    OrganizationId = model.OrgId ?? 0,
                    AllowEditPlayerProfile = false
                };
                _userInfoService.CheckAllowEditPlayerProfile(ref inputmodel);

                if (inputmodel.AllowEditPlayerProfile != true)
                {
                    var errorresult = new CommonResponseModel
                    {
                        IsError = true,
                        Message = new List<KeyValue> { new KeyValue() { Key = "", Value = CommonHelper.PermissionMessage() } }
                    };
                    ModelState.AddModelError("", CommonHelper.PermissionMessage());
                    return BadRequest(ModelState);
                }
            }

            try
            {

                var sportsTypeName = _sportsTypeService.Query(x => x.SportsId == model.SportId).Select(x => x.SportsName).SingleOrDefault();
                _unitOfWorkAsync.BeginTransaction();
                //region PlayerPosition Start
                //taking first 3 primary positions only
                var threePositions = model.PlayerPositionIds.Take(3).ToList();

                //taking first 3 secondary positions only
                var threePositionsSecondary = model.PlayerPositionIdsSecondary.Take(3).ToList();

                // For getting existing primary position
                var existingPositions = _playerPositionService.Query(x => x.IsActive && x.SportsId == model.SportId && x.UserId == user.UserId && x.OrganizationId == null && x.DeletedDate == null).Select().ToList();

                // For getting existing secondary position
                var existingPositionsSecondary = _playerPositionService.Query(x => x.IsActive && x.SportsId == model.SportId && x.UserId == user.UserId && x.OrganizationId == null && x.DeletedDate == null && x.IsSecondary == true).Select().ToList();

                var addedPositions = new List<PlayerPosition>();
                var positionOrder = 0;
                foreach (var positionId in threePositions)
                {
                    positionOrder++;
                    var dbPosition = existingPositions.FirstOrDefault(x => x.PositionId == positionId);
                    if (dbPosition == null)
                    {
                        var playerPosition = new PlayerPosition()
                        {
                            CreatedBy = reqUser.UserId,
                            CreatedDate = DateTime.UtcNow,
                            IsActive = true,
                            PositionId = positionId,
                            SportsId = model.SportId,
                            UserId = user.UserId,
                            DisplayOrder = positionOrder,
                            IsSecondary = false     // As this is for primary position only
                        };
                        addedPositions.Add(playerPosition);
                    }
                    else
                    {
                        dbPosition.DisplayOrder = positionOrder;
                        dbPosition.UpdatedBy = reqUser.UserId;
                        dbPosition.UpdatedDate = DateTime.UtcNow;
                        _playerPositionService.Update(dbPosition);
                    }
                }

                _playerPositionService.InsertRange(addedPositions);

                positionOrder = 0;
                addedPositions = new List<PlayerPosition>();
                foreach (var positionId in threePositionsSecondary)
                {
                    positionOrder++;
                    var dbPosition = existingPositionsSecondary.FirstOrDefault(x => x.PositionId == positionId);
                    if (dbPosition == null)
                    {
                        var playerPosition = new PlayerPosition()
                        {
                            CreatedBy = reqUser.UserId,
                            CreatedDate = DateTime.UtcNow,
                            IsActive = true,
                            PositionId = positionId,
                            SportsId = model.SportId,
                            UserId = user.UserId,
                            DisplayOrder = positionOrder,
                            IsSecondary = true
                        };
                        addedPositions.Add(playerPosition);
                    }
                    else
                    {
                        dbPosition.DisplayOrder = positionOrder;
                        dbPosition.UpdatedBy = reqUser.UserId;
                        dbPosition.UpdatedDate = DateTime.UtcNow;
                        _playerPositionService.Update(dbPosition);
                    }
                }

                _playerPositionService.InsertRange(addedPositions);
                var nonexistingPositions = existingPositions.Where(x => !threePositions.Contains(x.PositionId ?? 0)).ToList();
                foreach (var playerposition in nonexistingPositions)
                {
                    _playerPositionService.DeleteTemp(playerposition, user.UserId);
                }

                var nonexistingPositionsSecondary = existingPositionsSecondary.Where(x => !threePositionsSecondary.Contains(x.PositionId ?? 0)).ToList();
                foreach (var playerposition in nonexistingPositionsSecondary)
                {
                    _playerPositionService.DeleteTemp(playerposition, user.UserId);
                }

                // Adding and/or deleting dynamic PlayerDominantSides
                var existingDomSides = _playerDominantSideService.Query(x => x.IsActive && x.DeletedDate == null && x.UserId == user.UserId && x.SportsDominantPlace.SportsId == model.SportId).Select().ToList();
                var givenDomSideIds = model.PlayerDominantSides.Select(x => x.DominantPlaceId).ToList();
                var addedDomSides = new List<PlayerDominantSide>();
                foreach (var side in model.PlayerDominantSides)
                {
                    var dbSide = existingDomSides.FirstOrDefault(x => x.DominantPlaceId == side.DominantPlaceId);
                    if (dbSide == null)
                    {
                        var dominantSide = new PlayerDominantSide()
                        {
                            CreatedBy = reqUser.UserId,
                            CreatedDate = DateTime.UtcNow,
                            DominantPlaceId = side.DominantPlaceId,
                            DominantType = side.DominantType,
                            IsActive = true,
                            UserId = user.UserId
                        };
                        addedDomSides.Add(dominantSide);
                    }
                    else if (dbSide.DominantType != side.DominantType)
                    {
                        dbSide.DominantType = side.DominantType;
                        dbSide.UpdatedBy = reqUser.UserId;
                        dbSide.UpdatedDate = DateTime.UtcNow;
                        _playerDominantSideService.Update(dbSide);
                    }
                }
                _playerDominantSideService.InsertRange(addedDomSides);
                var nonexistingDomSides = existingDomSides.Where(x => !givenDomSideIds.Contains(x.DominantPlaceId)).ToList();
                foreach (var item in nonexistingDomSides)
                {
                    _playerDominantSideService.DeleteTemp(item, user.UserId);
                }

                if (sportsTypeName.ToLower() == "baseball")
                {
                    /* if (model.HitterTypeIds.Count == 0)
                     {
                         _unitOfWorkAsync.Rollback();
                         ModelState.AddModelError("", "At least one hitter type should be selected.");
                         return BadRequest(ModelState);
                     }*/
                    //region PlayerHitterType Start
                    var threeHitterTypes = model.HitterTypeIds.Take(3).ToList();
                    var existingHitterTypes = _playerHitterTypeService.Query(x => x.IsActive && x.SportsId == model.SportId && x.UserId == user.UserId && x.OrganizationId == null && x.DeletedDate == null).Select().ToList();
                    var addedHitterTypes = new List<PlayerHitterType>();
                    foreach (var hittertypeId in threeHitterTypes)
                    {
                        var dbPosition = existingHitterTypes.FirstOrDefault(x => x.HitterTypeId == hittertypeId);
                        if (dbPosition != null) continue;
                        var playerHitterType = new PlayerHitterType()
                        {
                            CreatedBy = reqUser.UserId,
                            CreatedDate = DateTime.UtcNow,
                            IsActive = true,
                            HitterTypeId = hittertypeId,
                            SportsId = model.SportId,
                            UserId = user.UserId
                        };
                        addedHitterTypes.Add(playerHitterType);
                    }
                    _playerHitterTypeService.InsertRange(addedHitterTypes);
                    var nonexistingHitterTypes = existingHitterTypes.Where(x => !threeHitterTypes.Contains(x.HitterTypeId ?? 0)).ToList();
                    foreach (var delhitterType in nonexistingHitterTypes)
                    {
                        _playerHitterTypeService.DeleteTemp(delhitterType, user.UserId);
                    }
                }
                //region PlayerDraft Start
                var existingPlayerDraft = _playerDraftService.Query(x => x.IsActive && x.SportsId == model.SportId && x.UserId == user.UserId && x.OrganizationId == null && x.DeletedDate == null).Select().FirstOrDefault();
                if (existingPlayerDraft == null)
                {
                    var playerDraft = new PlayerDraft()
                    {
                        Biography = model.Biography,
                        CreatedBy = reqUser.UserId,
                        CreatedDate = DateTime.UtcNow,
                        DraftLeague = model.DraftLeague,
                        DraftPositionId = model.DraftPosition,
                        DraftTeam = model.DraftTeam,
                        DraftYear = model.DraftYear,
                        IsActive = true,
                        SportsId = model.SportId,
                        UserId = user.UserId,
                        PreferredJerseyNumber = model.PreferredJerseyNumber
                    };
                    _playerDraftService.Insert(playerDraft);
                }
                else
                {
                    existingPlayerDraft.Biography = model.Biography;
                    existingPlayerDraft.DraftLeague = model.DraftLeague;
                    existingPlayerDraft.DraftPositionId = model.DraftPosition;
                    existingPlayerDraft.DraftTeam = model.DraftTeam;
                    existingPlayerDraft.DraftYear = model.DraftYear;
                    existingPlayerDraft.UpdatedBy = reqUser.UserId;
                    existingPlayerDraft.UpdatedDate = DateTime.UtcNow;
                    existingPlayerDraft.PreferredJerseyNumber = model.PreferredJerseyNumber;
                    _playerDraftService.Update(existingPlayerDraft);
                }
                _unitOfWorkAsync.SaveChanges();
                _unitOfWorkAsync.Commit();
                return Ok();
            }
            catch (Exception ex)
            {
                _unitOfWorkAsync.Rollback();
                ErrorSignal.FromCurrentContext().Raise(ex);
                ModelState.AddModelError("", CommonHelper.ExceptionMessage());
                return BadRequest(ModelState);
            }
        }

        [HttpDelete]
        [Route("DelSportsInfo/{id}")]
        public async Task<IHttpActionResult> DelSportsInfo(int id)
        {
            try
            {
                var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                var playerPositions = _playerPositionService.Query(x => x.DeletedDate == null && x.SportsId == id && x.UserId == user.UserId).Select().ToList();
                if (playerPositions.Count == 0)
                {
                    return NotFound();
                }
                _unitOfWorkAsync.BeginTransaction();

                foreach (var playerPosition in playerPositions)
                {
                    _playerPositionService.DeleteTemp(playerPosition, user.UserId);
                }

                var playerDraft = _playerDraftService.Query(x => x.DeletedDate == null && x.SportsId == id && x.UserId == user.UserId).Select().FirstOrDefault();
                if (playerDraft == null)
                {
                    _unitOfWorkAsync.Rollback();
                    return NotFound();
                }
                _playerDraftService.DeleteTemp(playerDraft, user.UserId);

                var playerHitters = _playerHitterTypeService.Query(x => x.DeletedDate == null && x.SportsId == id && x.UserId == user.UserId).Select().ToList();
                if (playerHitters.Count > 0)
                {
                    foreach (var playerHitter in playerHitters)
                    {
                        _playerHitterTypeService.DeleteTemp(playerHitter, user.UserId);
                    }
                }
                _unitOfWorkAsync.SaveChanges();
                _unitOfWorkAsync.Commit();
                return Ok();
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                var exceptionResult = new CommonResponseModel();
                exceptionResult.IsError = true;
                exceptionResult.Message = new List<KeyValue> { new KeyValue() { Key = "InnerException", Value = CommonHelper.ExceptionMessage() } };
                return Content(HttpStatusCode.BadRequest, exceptionResult);
            }
        }
        #endregion

        #region Uniform

        [HttpGet]
        [Route("GetUniformLookup/{sportsid}")]
        public async Task<IHttpActionResult> GetUniformLookup(int sportsid)
        {
            return null;

        }
        #endregion

        #region Guardian

        [HttpGet]
        [Route("GetGuardians")]
        public async Task<HttpResponseMessage> GetGuardians()
        {
            var result = _guardianViewModelService.GetGuardians().Result;
            if (!result.IsError)
            {
                return Request.CreateResponse(HttpStatusCode.OK, result);
            }
            else
            {
                return Request.CreateResponse(HttpStatusCode.BadRequest, result);
            }
        }
        #endregion

        #region My Teams By -Sunil

        [HttpGet]
        [Route("GetMyTeams")]
        public async Task<IHttpActionResult> GetMyTeams()
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = _userProfileService.GetMyTeams(userId: user.UserId, showAll: 1, rootUrl: WebConfigurationManager.AppSettings["ApiURL"], sportsId: 0);
            return Ok(data);
        }

        [HttpGet]
        [Route("GetMyTeams/{sportsId}/{userId?}")]
        public async Task<IHttpActionResult> GetMyTeams(int sportsId, int userId = 0)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            if (userId > 0)
            {
                user.UserId = userId;
            }
            var data = _userProfileService.GetMyTeams(userId: user.UserId, showAll: 1, rootUrl: WebConfigurationManager.AppSettings["ApiURL"], sportsId: sportsId);
            return Ok(data);
        }
        [HttpGet]
        [Route("GetMyTeamDetails/{seasonTeamId}/{userId?}")]
        public async Task<IHttpActionResult> GetMyTeamDetails(int seasonTeamId, int userId = 0)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            if (userId > 0)
            {
                user.UserId = userId;
            }
            var data = _userProfileService.GetMyTeamDetails(user.UserId, seasonTeamId: seasonTeamId, showAll: 1, rootUrl: WebConfigurationManager.AppSettings["ApiURL"]);
            return Ok(data);
        }


        [HttpGet]
        [Route("GetPlayerOrganizationAndTeam")]
        public async Task<HttpResponseMessage> GetPlayerOrganizationAndTeam([FromUri]  PlayerOrganizationAndTeamGetInputViewModel model)
        {
            var data = new CommonResponseModel();
            if (model.OrganizationId == null && model.SportsId == null)
            {
                data = new CommonResponseModel { Message = new List<KeyValue>() { new KeyValue { Key = "", Value = "Sports Id is required." } }, IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var inputmodel = new PlayerOrganizationAndTeamGetInputModel
            {
                OrganizationId = model.OrganizationId,
                RequestingUserId = user.UserId,
                RootUrl = WebConfigurationManager.AppSettings["ApiURL"],
                UserId = model.UserId
            };
            if (inputmodel.UserId == null || inputmodel.UserId <= 0)
                inputmodel.UserId = user.UserId;
            inputmodel.SportsId = model.SportsId;

            var retundata = _userProfileService.GetPlayerOrganizationAndTeam(ref inputmodel);
            if (inputmodel.MsgType == "Error")
            {
                data = new CommonResponseModel { Message = new List<KeyValue>() { new KeyValue { Key = "", Value = inputmodel.MsgText } }, IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            data.Data = retundata;
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }





        [HttpPost]
        [Route("UpdateMyTeamInfo")]
        public async Task<IHttpActionResult> UpdateMyTeamInfo(MyTeamUpdateModel model)
        {
            string msgType = string.Empty, msgText = string.Empty;
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            if (model.JerseyNumber == 0)
            {
                model.JerseyNumber = null;
            }
            _userProfileService.UpdateMyTeamInfo(user.UserId, model.SeasonTeamId, model.MemberType, model.JerseyNumber, ref msgType, ref msgText);
            if (msgType == "OK")
                return Ok(msgType);
            return BadRequest(msgText);
        }
        #endregion

        #region Mobile API

        [HttpGet]
        [Route("PlayerPublicProfile")]

        public async Task<HttpResponseMessage> PlayerPublicProfile([FromUri] PlayerProfileGetInputModel model)
        {
            var context = new ValidationContext(model, null, null);
            var results = new List<ValidationResult>();
            Validator.TryValidateObject(model, context, results, true);
            if (results.Any())
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetValidationResultError(results), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var resultsdata = _profileViewModelService.PlayerPublicProfile(model);
            if (!resultsdata.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, resultsdata);
            return Request.CreateResponse(HttpStatusCode.BadRequest, resultsdata);
        }
        [HttpGet]
        [Route("PlayerOrganizationsGet")]

        public async Task<HttpResponseMessage> PlayerOrganizationsGet([FromUri] int? userId = 0)
        {
            var resultsdata = _profileViewModelService.PlayerOrganizationsGet(userId);
            if (!resultsdata.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, resultsdata);
            return Request.CreateResponse(HttpStatusCode.BadRequest, resultsdata);
        }


        [HttpGet]
        [Route("GetPublicProfile")]
        public async Task<IHttpActionResult> GetPublicProfile(int sportsId = 0, string userTimezone = "")
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var curDate = DateTime.UtcNow;
            var data = _userProfileService.GetPlayerPublicProfile(user.UserId, user.UserId, rootUrl: WebConfigurationManager.AppSettings["ApiURL"], sportsId: sportsId);
            data.Guardian = _familyInfoService.Query(x => x.UserId == user.UserId && x.UseAsGuardian == true && x.DeletedDate == null)
                    .Select(x => new GuardianModel()
                    {
                        GuardianEmail = x.Email,
                        GuardianName = x.FirstName + " " + x.LastName,
                        GuardianId = x.FamilyInfoId,
                        ReceiveNotification = x.ReceiveNotification,
                        UserId = x.UserId,
                        Relation = x.Relation.RelationShip
                    }).ToList();

            data.UserUnavailable = _userProfileService.UserUnavailableGet(user.UserId, user.UserId, sportsId, null, userTimezone);
            var userUnavailableNote = _userUnavailableNoteService.Query(x => x.UserId == user.UserId && x.ToDate >= curDate).Include(x => x.AvailableState).Select().OrderBy(x => x.CreatedDate).LastOrDefault();
            if (userUnavailableNote != null)
            {
                var userAbsence = new CoachUserAvailabilityModel()
                {
                    AvailabilityId = userUnavailableNote.AvailableId ?? 0,
                    EndDate = userUnavailableNote.ToDate,
                    Note = userUnavailableNote.Remarks,
                    StartDate = userUnavailableNote.FromDate
                };
                data.UserAbsence = userAbsence;
                if (curDate >= userUnavailableNote.FromDate && curDate <= userUnavailableNote.ToDate)
                {
                    data.AvailableState = userUnavailableNote.AvailableState.AvailState;
                    data.UnAvailabilityNote = userUnavailableNote.Remarks;
                }
                else
                {
                    data.AvailableState = "Available";
                    data.UnAvailabilityNote = string.Empty;
                }
            }
            else
            {
                data.AvailableState = "Available";
                data.UnAvailabilityNote = string.Empty;
            }
            data.IsPaidMember = true;
            return Ok(data);
        }

        [HttpGet]
        [Route("GetPublicProfileByPlayerId/{id}/{sportsId}")]
        public async Task<IHttpActionResult> GetPublicProfileByPlayerId(int id, int sportsId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var curDate = DateTime.UtcNow;
            var data = _userProfileService.GetPlayerPublicProfile(id, user.UserId, rootUrl: WebConfigurationManager.AppSettings["ApiURL"], sportsId: sportsId);
            data.Guardian =
               _familyInfoService.Query(
                   x => x.UserId == user.UserId && x.UseAsGuardian == true && x.DeletedDate == null)
                   .Select(x => new GuardianModel()
                   {
                       GuardianEmail = x.Email,
                       GuardianName = x.FirstName + " " + x.LastName,
                       GuardianId = x.FamilyInfoId,
                       ReceiveNotification = x.ReceiveNotification,
                       UserId = x.UserId,
                       Relation = x.Relation.RelationShip
                   }).ToList();
            var userUnavailableNote = _userUnavailableNoteService.Query(x => x.UserId == user.UserId && x.ToDate >= curDate).Include(x => x.AvailableState).Select().OrderBy(x => x.CreatedDate).LastOrDefault();
            if (userUnavailableNote != null)
            {
                var userAbsence = new CoachUserAvailabilityModel()
                {
                    AvailabilityId = userUnavailableNote.AvailableId ?? 0,
                    EndDate = userUnavailableNote.ToDate,
                    Note = userUnavailableNote.Remarks,
                    StartDate = userUnavailableNote.FromDate
                };
                data.UserAbsence = userAbsence;
                if (curDate >= userUnavailableNote.FromDate && curDate <= userUnavailableNote.ToDate)
                {
                    //userModel.Availability = userUnavailableNote.AvailableId;
                    data.AvailableState = userUnavailableNote.AvailableState.AvailState;
                    data.UnAvailabilityNote = userUnavailableNote.Remarks;
                }
                else
                {
                    data.AvailableState = "Available";
                    data.UnAvailabilityNote = string.Empty;
                }
            }
            else
            {
                data.AvailableState = "Available";
                data.UnAvailabilityNote = string.Empty;
            }
            return Ok(data);

        }

        [AllowAnonymous]
        [HttpGet]
        [Route("GetPublicProfileByPlayerGuid/{id}/{sportsId}/{organizationId}")]
        public async Task<HttpResponseMessage> GetPublicProfileByPlayerGuid(Guid id, int sportsId, int organizationId = 0)
        {
            var returnModel = new CommonResponseModel();
            var publicuser = _userInfoService.Query(x => x.UserCode == id).Select().FirstOrDefault();
            if (publicuser == null)
            {
                returnModel.IsError = true;
                ModelState.AddModelError("", "Invalid  User");
                returnModel.Message = CommonHelper.GetModelStateError(ModelState);
                return Request.CreateResponse(HttpStatusCode.BadRequest, returnModel);
            }
            var curDate = DateTime.UtcNow;
            var data = _userProfileService.GetPlayerPublicProfile(publicuser.UserId, publicuser.UserId, rootUrl: WebConfigurationManager.AppSettings["ApiURL"], sportsId: sportsId, organizationId: organizationId);

            data.Guardian = _familyInfoService.Query(
                   x => x.UserId == publicuser.UserId && x.UseAsGuardian == true && x.DeletedDate == null)
                   .Select(x => new GuardianModel()
                   {
                       GuardianEmail = x.Email,
                       GuardianName = x.FirstName + " " + x.LastName,
                       GuardianId = x.FamilyInfoId,
                       ReceiveNotification = x.ReceiveNotification,
                       UserId = x.UserId,
                       Relation = x.Relation.RelationShip
                   }).ToList();
            var userUnavailableNote = _userUnavailableNoteService.Query(x => x.UserId == publicuser.UserId && x.ToDate >= curDate).Include(x => x.AvailableState).Select().OrderBy(x => x.CreatedDate).LastOrDefault();
            if (userUnavailableNote != null)
            {
                var userAbsence = new CoachUserAvailabilityModel()
                {
                    AvailabilityId = userUnavailableNote.AvailableId ?? 0,
                    EndDate = userUnavailableNote.ToDate,
                    Note = userUnavailableNote.Remarks,
                    StartDate = userUnavailableNote.FromDate
                };
                data.UserAbsence = userAbsence;
                if (curDate >= userUnavailableNote.FromDate && curDate <= userUnavailableNote.ToDate)
                {

                    data.AvailableState = userUnavailableNote.AvailableState.AvailState;
                    data.UnAvailabilityNote = userUnavailableNote.Remarks;
                }
                else
                {
                    data.AvailableState = "Available";
                    data.UnAvailabilityNote = string.Empty;
                }
            }

            else
            {
                data.AvailableState = "Available";
                data.UnAvailabilityNote = string.Empty;
            }
            returnModel.Data = data;
            returnModel.IsError = false;
            return Request.CreateResponse(HttpStatusCode.OK, returnModel);

        }
        /// <summary>
        /// 
        /// </summary>
        /// <param name="username"></param>
        /// <returns></returns>

        [HttpGet]
        [Route("GetPublicProfileByUserName/{username}")]
        public async Task<IHttpActionResult> GetPublicProfileByUserName(string username)
        {
            return Ok("");

        }

        [HttpGet]
        [Route("GetPublicProfile/{userId}/{orgId}")]
        public PlayerPublicProfile GetPublicProfile(int userId, int orgId = 0)
        {
            var currentUser = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var user = _userInfoService.GetUserById(userId);
            var curDate = DateTime.UtcNow;
            var data = _userProfileService.GetPlayerPublicProfile(user.UserId, currentUser.UserId, WebConfigurationManager.AppSettings["ApiURL"], orgId);
            data.Guardian =
                _familyInfoService.Query(
                    x => x.UserId == user.UserId && x.UseAsGuardian == true && x.DeletedDate == null)
                    .Select(x => new GuardianModel()
                    {
                        GuardianEmail = x.Email,
                        GuardianName = x.FirstName + " " + x.LastName,
                        GuardianId = x.FamilyInfoId,
                        ReceiveNotification = x.ReceiveNotification,
                        UserId = x.UserId,
                        Relation = x.Relation.RelationShip
                    }).ToList();

            var userUnavailableNote = _userUnavailableNoteService.Query(x => x.UserId == user.UserId && x.ToDate >= curDate).Include(x => x.AvailableState).Select().OrderBy(x => x.CreatedDate).LastOrDefault();
            if (userUnavailableNote != null)
            {
                var userAbsence = new CoachUserAvailabilityModel()
                {
                    AvailabilityId = userUnavailableNote.AvailableId ?? 0,
                    EndDate = userUnavailableNote.ToDate,
                    Note = userUnavailableNote.Remarks,
                    StartDate = userUnavailableNote.FromDate
                };
                data.UserAbsence = userAbsence;
                if (curDate >= userUnavailableNote.FromDate && curDate <= userUnavailableNote.ToDate)
                {
                    data.AvailableState = userUnavailableNote.AvailableState.AvailState;
                    data.UnAvailabilityNote = userUnavailableNote.Remarks;
                }
                else
                {
                    data.AvailableState = "Available";
                    data.UnAvailabilityNote = string.Empty;
                }
            }

            else
            {
                data.AvailableState = "Available";
                data.UnAvailabilityNote = string.Empty;
            }
            return data;

        }

        [HttpGet]
        [Route("GetPublicProfileByUserId/{userId}")]
        public async Task<IHttpActionResult> GetPublicProfileByUserId(int userId)
        {
            var data = GetPublicProfile(userId, 0);
            return Ok(data);
        }

        [HttpGet]
        [Route("GetPublicProfileCoachByUserName/{username}")]
        public async Task<IHttpActionResult> GetPublicProfileCoachByUserName(string username)
        {
            var user = _userManager.FindByName(username);
            var userReq = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var curDate = DateTime.UtcNow;
            var orgid = 0;
            var data = _userProfileService.GetCoachPublicProfile(user.UserId, userReq.UserId, WebConfigurationManager.AppSettings["ApiURL"], orgid);
            var userUnavailableNote = _userUnavailableNoteService.Query(x => x.UserId == user.UserId && x.ToDate >= curDate).Include(x => x.AvailableState).Select().OrderBy(x => x.CreatedDate).LastOrDefault();
            if (userUnavailableNote != null)
            {
                var userAbsence = new CoachUserAvailabilityModel()
                {
                    AvailabilityId = userUnavailableNote.AvailableId ?? 0,
                    EndDate = userUnavailableNote.ToDate,
                    Note = userUnavailableNote.Remarks,
                    StartDate = userUnavailableNote.FromDate
                };
                data.UserAbsence = userAbsence;
                if (curDate >= userUnavailableNote.FromDate && curDate <= userUnavailableNote.ToDate)
                {
                    data.AvailableState = userUnavailableNote.AvailableState.AvailState;
                    data.UnAvailabilityNote = userUnavailableNote.Remarks;
                }
                else
                {
                    data.AvailableState = "Available";
                    data.UnAvailabilityNote = string.Empty;
                }
            }
            else
            {
                data.AvailableState = "Available";
                data.UnAvailabilityNote = string.Empty;
            }
            return Ok(data);
        }


        [HttpGet]
        [Route("GetCoachPublicProfile/{userId}/{orgId}")]
        public async Task<IHttpActionResult> GetCoachPublicProfile(int userId, int orgId = 0)
        {
            var currentUser = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var curDate = DateTime.UtcNow;
            var data = _userProfileService.GetCoachPublicProfile(userId, currentUser.UserId, WebConfigurationManager.AppSettings["ApiURL"], orgId);
            var userUnavailableNote = _userUnavailableNoteService.Query(x => x.UserId == userId && x.ToDate >= curDate).Include(x => x.AvailableState).Select().OrderBy(x => x.CreatedDate).LastOrDefault();
            if (userUnavailableNote != null)
            {
                var userAbsence = new CoachUserAvailabilityModel()
                {
                    AvailabilityId = userUnavailableNote.AvailableId ?? 0,
                    EndDate = userUnavailableNote.ToDate,
                    Note = userUnavailableNote.Remarks,
                    StartDate = userUnavailableNote.FromDate
                };
                data.UserAbsence = userAbsence;
                if (curDate >= userUnavailableNote.FromDate && curDate <= userUnavailableNote.ToDate)
                {
                    data.AvailableState = userUnavailableNote.AvailableState.AvailState;
                    data.UnAvailabilityNote = userUnavailableNote.Remarks;
                }
                else
                {
                    data.AvailableState = "Available";
                    data.UnAvailabilityNote = string.Empty;
                }
            }

            else
            {
                data.AvailableState = "Available";
                data.UnAvailabilityNote = string.Empty;
            }

            return Ok(data);
        }

        [AllowAnonymous]
        [HttpGet]
        [Route("GetCoachPublicProfileByGuid/{userId}/{orgId}")]
        public async Task<HttpResponseMessage> GetCoachPublicProfileByGuid(Guid userId, int orgId = 0)
        {
            var user = _userInfoService.Query(x => x.UserCode == userId && x.DeletedDate == null).Select().FirstOrDefault();
            var returnModel = new CommonResponseModel();
            if (user == null)
            {
                returnModel.IsError = true;
                ModelState.AddModelError("", "Invalid  Request");
                returnModel.Message = CommonHelper.GetModelStateError(ModelState);
                return Request.CreateResponse(HttpStatusCode.BadRequest, returnModel);
            }
            var curDate = DateTime.UtcNow;
            var data = _userProfileService.GetCoachPublicProfile(user.UserId, user.UserId, WebConfigurationManager.AppSettings["ApiURL"], orgId);
            var userUnavailableNote = _userUnavailableNoteService.Query(x => x.UserId == user.UserId && x.ToDate >= curDate).Include(x => x.AvailableState).Select().OrderBy(x => x.CreatedDate).LastOrDefault();
            if (userUnavailableNote != null)
            {
                var userAbsence = new CoachUserAvailabilityModel()
                {
                    AvailabilityId = userUnavailableNote.AvailableId ?? 0,
                    EndDate = userUnavailableNote.ToDate,
                    Note = userUnavailableNote.Remarks,
                    StartDate = userUnavailableNote.FromDate
                };
                data.UserAbsence = userAbsence;
                if (curDate >= userUnavailableNote.FromDate && curDate <= userUnavailableNote.ToDate)
                {
                    data.AvailableState = userUnavailableNote.AvailableState.AvailState;
                    data.UnAvailabilityNote = userUnavailableNote.Remarks;
                }
                else
                {
                    data.AvailableState = "Available";
                    data.UnAvailabilityNote = string.Empty;
                }
            }

            else
            {
                data.AvailableState = "Available";
                data.UnAvailabilityNote = string.Empty;
            }
            returnModel.IsError = false;
            returnModel.Data = data;
            return Request.CreateResponse(HttpStatusCode.OK, returnModel);
        }

        [HttpGet]
        [Route("GetSportsWiseInfo/{sportsId}")]
        public async Task<SportsInfoModel> GetSportsWiseInfo(int sportsId)
        {
            var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var sportPositions = _playerPositionService.Query(x => x.IsActive && x.DeletedDate == null && x.UserId == user.UserId && x.OrganizationId == null && x.SportsId == sportsId).Select(x => new KeyPairs() { Key1 = x.SportsId ?? 0, Key2 = x.PositionId ?? 0, DisplayOrder = x.DisplayOrder ?? 0 }).OrderBy(x => x.DisplayOrder).ToList();
            var positionIds = sportPositions.Select(x => x.Key2).ToList();

            var positions = _positionService.Query(x => positionIds.Contains(x.PositionId)).Select(x => new SelectModel() { Id = x.PositionId, Value = x.PositionName }).ToList();
            var orderedPositions = from sp in sportPositions
                                   join p in positions
                                   on sp.Key2 equals p.Id
                                   orderby sp.DisplayOrder
                                   select new SelectModel { Id = p.Id, Value = p.Value };
            var sportHitterTypes = _playerHitterTypeService.Query(x => x.IsActive && x.DeletedDate == null && x.UserId == user.UserId && x.OrganizationId == null && x.SportsId == sportsId).Select(x => new KeyPairs() { Key1 = x.SportsId ?? 0, Key2 = x.HitterTypeId ?? 0, DisplayOrder = x.DisplayOrder ?? 0 }).OrderBy(x => x.DisplayOrder).ToList();
            var hitterTypeIds = sportHitterTypes.Select(x => x.Key2).ToList();
            var hitterTypes = _hitterTypeService.Query(x => hitterTypeIds.Contains(x.HitterTypeId)).Select(x => new SelectModel() { Id = x.HitterTypeId, Value = x.HitterTypeName }).ToList();
            var orderedHitterTypes = from sh in sportHitterTypes
                                     join h in hitterTypes
                                     on sh.Key2 equals h.Id
                                     orderby sh.DisplayOrder
                                     select new SelectModel { Id = h.Id, Value = h.Value };
            var draft = _playerDraftService.Query(x => x.IsActive && x.DeletedDate == null && x.UserId == user.UserId && x.OrganizationId == null && x.SportsId == sportsId).Include(x => x.Position).Include(x => x.SportsType).Select().FirstOrDefault();

            var model = new SportsInfoModel { PlayerPositionIds = sportPositions.Select(x => x.Key2).ToList() };
            model.PlayerPositionNames = orderedPositions.Where(x => model.PlayerPositionIds.Contains(x.Id)).Select(x => x.Value).ToList();

            model.HitterTypeIds = sportHitterTypes.Select(x => x.Key2).ToList();
            model.HitterTypeNames = orderedHitterTypes.Where(x => model.HitterTypeIds.Contains(x.Id)).Select(x => x.Value).ToList();
            model.CommittedCollegeUniversity = "College/University";
            model.CommittedCollegeUniversityStatus = "Not Committed";
            if (draft != null)
            {
                model.Biography = draft.Biography;
                model.SportId = draft.SportsId ?? 0;
                model.SportName = draft.SportsType.SportsName;
                model.DraftLeague = draft.DraftLeague;
                model.DraftPosition = draft.DraftPositionId ?? 0;
                if (draft.Position != null)
                    model.DraftPositionName = draft.Position.PositionName;
                model.DraftTeam = draft.DraftTeam;
                model.DraftYear = draft.DraftYear ?? 0;
            }

            var dominantPlaces = _sportsDominantPlaceService.Query(x => x.IsActive && x.DeletedDate == null && x.SportsId == sportsId);
            var playerSides = _playerDominantSideService.Query(x => x.IsActive && x.DeletedDate == null && x.UserId == user.UserId);

            var sportsDomPlaces = dominantPlaces.Select(x => new DominantSideModel() { DominantPlaceId = x.DominantPlaceId, DominantPlaceName = x.DominantPlaceName }).ToList();
            var playerDomSides = playerSides.Select().ToList();
            var sportsDomSides = new List<DominantSideModel>();
            foreach (var item in sportsDomPlaces)
            {
                var dominantPlace = playerDomSides.FirstOrDefault(x => x.DominantPlaceId == item.DominantPlaceId);
                if (dominantPlace != null)
                {
                    item.DominantType = dominantPlace.DominantType;
                }

                sportsDomSides.Add(item);
            }
            model.PlayerDominantSides = sportsDomSides;

            return model;
        }
        #endregion

    }
}
