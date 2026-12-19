using System;
using System.Collections.Generic;
using System.Dynamic;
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
using PPN.Entities.Models;
using PPN.Entities.Models.User;
using PPN.Entities.StoredProcedures.Models;
using PPN.Service;
using PPN.Service.Lookups;
using PPN.Service.Organization;
using PPN.Service.User;
using Repository.Pattern.UnitOfWork;
using PPN.API.ViewModelService;
using PPN.API.ViewModel;
using PPN.Entities.StoredProcedures.Models.Sports;
using PPN.Entities.StoredProcedures.Models.Team;
using System.Drawing;
using System.Drawing.Imaging;
using WebApi.OutputCache.V2;

namespace PPN.API.Controllers
{
    [Authorize(Roles = "Coach")]
    [RoutePrefix("api/CoachProfile")]
    public class CoachProfileController : ApiController
    {
        private readonly IUnitOfWorkAsync _unitOfWorkAsync;
        private readonly IUserProfileService _userProfileService;
        private readonly IAddressService _addressService;
        private readonly IFamilyInfoService _familyInfoService;
        private readonly IAcademicInfoService _academicInfoService;
        private readonly IPreviousTeamService _previousTeamService;
        private readonly IAvailableStateService _availableStateService;
        private readonly IUserDocService _userDocService;
        private readonly ICoachSportsInfoService _coachSportsInfoService;
        private readonly IDocSharedWithService _docSharedWithService;
        private readonly IUserUnavailableNoteService _userUnavailableNoteService;
        private readonly CustomUserManager _userManager;
        private readonly IOrgInvitationService _orgInvitationService;
        private readonly IOrganizationInfoService _organizationInfoService;
        public CoachProfileController(IUnitOfWorkAsync unitOfWorkAsync, IUserProfileService userProfileService,
            IAddressService addressService, IFamilyInfoService familyInfoService, IAcademicInfoService academicInfoService, IPreviousTeamService previousTeamService,
            IAvailableStateService availableStateService, IUserDocService userDocService, ICoachSportsInfoService coachSportsInfoService,
            IDocSharedWithService docSharedWithService,  IUserUnavailableNoteService userUnavailableNoteService, IOrgInvitationService orgInvitationService, IOrganizationInfoService organizationInfoService)
        {
            _unitOfWorkAsync = unitOfWorkAsync;
            _userProfileService = userProfileService;
            _addressService = addressService;
            _familyInfoService = familyInfoService;
            _academicInfoService = academicInfoService;
            _previousTeamService = previousTeamService;
            _availableStateService = availableStateService;
            _userDocService = userDocService;
            _coachSportsInfoService = coachSportsInfoService;
            _docSharedWithService = docSharedWithService;
            _availableStateService = availableStateService;
            _userUnavailableNoteService = userUnavailableNoteService;
            _orgInvitationService = orgInvitationService;
            _organizationInfoService = organizationInfoService;
            _userManager = Startup.UserManagerFactory();
        }

        [HttpGet]
        [Route("GetRoles/{orgId?}")]
        public async Task<IHttpActionResult> GetRoles(int? orgId = 0)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var rolesJson = string.Empty;
            _userProfileService.GetCoachRoles(user.UserId, user.UserId, orgId.Value, ref rolesJson);
            dynamic response = new ExpandoObject();
            try
            {
                response.Message = "success";
                response.data = JsonConvert.DeserializeObject(rolesJson);
            }
            catch (Exception ex)
            {
                response.Message = "fail";
                response.data = JsonConvert.DeserializeObject("{ \"ROLELIST\": []}");
                response.IsError = true;

            }
            return Ok(response);
        }

        [HttpGet]
        [Route("GetCoachPublicProfile/{id}/{seasonId}")]
        public async Task<IHttpActionResult> GetCoachPublicProfile(int id = 0, int seasonId = 0)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var curDate = DateTime.UtcNow;
            var data = _userProfileService.GetCoachPublicProfile(user.UserId, user.UserId, WebConfigurationManager.AppSettings["ApiURL"], id, seasonId);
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

            var userUnavailable = _userProfileService.UserUnavailableGet(user.UserId, user.UserId, null, id);
            data.UserUnavailable = userUnavailable;
            dynamic response = new ExpandoObject();
            response.Message = "success";
            response.data = data;
            return Ok(response);
        }

        #region UserProfile

        [HttpGet]
        [Route("GetCoachPerformanceCenterStats/{orgId}/{seasonId}")]
        [CacheOutput(ClientTimeSpan = 90)]
        public async Task<HttpResponseMessage> GetCoachPerformanceCenterStats(int orgId, int seasonId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

            var outputModel = new CommonResponseModel();
            try
            {
                var data = _userProfileService.GetCoachStats(orgId, seasonId, user.UserId);
                outputModel.Data = data;
                outputModel.Message = new List<KeyValue>();
                return Request.CreateResponse(HttpStatusCode.OK, outputModel);
            }
            catch (Exception ex)
            {
                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue>();
                outputModel.Message.Add(new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() });
                return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
            }
        }

        [HttpGet]
        [Route("GetBasicInitialInfo")]
        public async Task<IHttpActionResult> GetBasicInitialInfo()
        {
            var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var userProfile = _userProfileService.Query(x => x.UserId == user.UserId && x.DeletedDate == null).Include(x => x.AvailableState).Include(x => x.WeightUnit).Select().FirstOrDefault();
            var uri = WebConfigurationManager.AppSettings["ApiURL"];

            var userModel = new CompulsoryCoachProfileModel()
            {
                Email = user.UserEmail,
                FirstName = user.FirstName,
                LastName = user.LastName,
            };
            userModel.IsPaidMember = true;
            if (userProfile == null) return Ok(userModel);
            var curDate = DateTime.UtcNow;
            var userUnavailableNote = _userUnavailableNoteService.Query(x => x.UserId == user.UserId && x.ToDate >= curDate).Include(x => x.AvailableState).Select().OrderBy(x => x.CreatedDate).LastOrDefault();
            //userModel.Biography = userProfile.Biography;
            userModel.DateOfBirth = userProfile.BirthDate;
            userModel.Ethnicity = userProfile.EthnicityId;
            userModel.Gender = userProfile.Gender;
            //userModel.MaritalStatus = userProfile.MaritalStatus;
            userModel.SSNumber = userProfile.SocialSecurityNumber;
            userModel.UserProfileImage = string.IsNullOrEmpty(userProfile.UserProfileImage) ? (string)null : uri + userProfile.UserProfileImage;
            if (userUnavailableNote != null)
            {
                userModel.UserAbsence = new CoachUserAvailabilityModel()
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
            return Ok(userModel);
        }

        [HttpPost]
        [Route("SaveUserProfile")]
        public async Task<HttpResponseMessage> SaveUserProfile(CoachPersonalProfileModel model)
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
                _unitOfWorkAsync.BeginTransaction();
                var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                if (user == null)
                {
                    var errorresult = new CommonResponseModel
                    {
                        IsError = true,
                        Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "User not found" } }
                    };
                    return Request.CreateResponse(HttpStatusCode.BadRequest, errorresult);
                }
                if (user.FirstName != model.FirstName || user.LastName != model.LastName)
                {
                    user.FirstName = model.FirstName;
                    user.LastName = model.LastName;
                    user.UpdatedDate = DateTime.UtcNow;
                    await _userManager.UpdateAsync(user);
                }
                var userProfile = _userProfileService.Query(x => x.UserId == user.UserId).Select().FirstOrDefault();
                if (userProfile == null)
                {
                    //Int16? availableId = null;
                    //if (model.Availability != null)
                    //    availableId = _availableStateService.Query(x => x.IsActive && x.DeletedDate == null && x.AvailableId == model.Availability).Select(x => x.AvailableId).FirstOrDefault();
                    //userProfile = new UserProfile()
                    //{
                    //    UserId = user.UserId,
                    //    //Biography = model.Biography,
                    //    BirthDate = model.DateOfBirth,
                    //    EthnicityId = model.Ethnicity,
                    //    Gender = model.Gender,
                    //    //MaritalStatus = model.MaritalStatus,
                    //    SocialSecurityNumber = model.SSNumber,
                    //    UserProfileImage = model.UserProfileImage,
                    //    AvailableId = availableId,
                    //    UnAvailableNote = model.UnAvailabilityNote,
                    //    SportsId = model.SportsId
                    //};

                    //_userProfileService.Insert(userProfile);
                }
                else
                {
                    //userProfile.Biography = model.Biography;
                    userProfile.BirthDate = model.DateOfBirth;
                    userProfile.EthnicityId = model.Ethnicity;
                    userProfile.Gender = model.Gender;
                    //userProfile.MaritalStatus = model.MaritalStatus;
                    userProfile.SocialSecurityNumber = model.SSNumber;
                    if (!string.IsNullOrEmpty(model.UserProfileImage))
                    {
                        userProfile.UserProfileImage = model.UserProfileImage;
                    }
                    //userProfile.AvailableId = model.Availability;
                    //userProfile.UnAvailableNote = model.UnAvailabilityNote;
                    userProfile.SportsId = model.SportsId;
                    _userProfileService.Update(userProfile);
                }
                _unitOfWorkAsync.SaveChanges();
                _unitOfWorkAsync.Commit();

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
        [Route("SaveInitialProfile")]
        public async Task<HttpResponseMessage> SaveInitialProfile(CompulsoryCoachProfileModel model)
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
                _unitOfWorkAsync.BeginTransaction();
                var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                if (user == null)
                {
                    var errorresult = new CommonResponseModel
                    {
                        IsError = true,
                        Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "User not found" } }
                    };
                    return Request.CreateResponse(HttpStatusCode.BadRequest, errorresult);
                }
                if (user.FirstName != model.FirstName || user.LastName != model.LastName)
                {
                    user.FirstName = model.FirstName;
                    user.LastName = model.LastName;
                    user.UpdatedDate = DateTime.UtcNow;
                    await _userManager.UpdateAsync(user);
                }
                var userProfile = _userProfileService.Query(x => x.UserId == user.UserId && x.DeletedDate == null).Select().FirstOrDefault();

                string imageUrl;
                if (!string.IsNullOrEmpty(model.UserProfileImage) && model.UserProfileImage.Length > 1000) // 976 is the length of blank image, 985 in Safari
                {
                    //convert base64 image to Image object and save to a location 
                    //var userImage = UtilityHelpers.ConvertToImage(model.UserProfileImage);

                    byte[] bytes = Convert.FromBase64String(model.UserProfileImage);
                    using (MemoryStream ms = new MemoryStream(bytes))
                    {
                        var userImage = Image.FromStream(ms);
                        const string fileName = "profile.jpg";
                        var phyImageLocation = HttpContext.Current.Server.MapPath("~") + "//UserProfile//" + user.UserCode;
                        if (!Directory.Exists(phyImageLocation))
                        {
                            Directory.CreateDirectory(phyImageLocation);
                        }
                        userImage.Save(phyImageLocation + "//" + fileName, ImageFormat.Jpeg);
                        imageUrl = "/UserProfile/" + user.UserCode + "/" + fileName;
                    }
                }
                else
                {
                    imageUrl = null;
                }

                if (userProfile == null)
                {
                    //Int16? availableId = null;
                    //var availabledata =_availableStateService.Query(x => x.IsActive && x.DeletedDate == null && x.AvailableId == model.Availability).Select().FirstOrDefault();
                    //if (availabledata != null)
                    //    availableId = availabledata.AvailableId;

                    userProfile = new UserProfile()
                    {
                        UserId = user.UserId,
                        //Biography = model.Biography,
                        BirthDate = model.DateOfBirth,
                        EthnicityId = model.Ethnicity,
                        Gender = model.Gender,
                        //MaritalStatus = model.MaritalStatus,
                        SocialSecurityNumber = model.SSNumber,
                        UserProfileImage = imageUrl,
                        //AvailableId = model.Availability,
                        //UnAvailableNote = model.UnAvailabilityNote,
                        SportsId = model.SportsId,
                        Height = model.HeightFeet == null ? (int?)null : model.HeightFeet * 12 + model.HeightInch ?? 0,
                        //HeightUnitId = model.HeightUnit,
                        Weight = model.WeightUnit == null ? (decimal?)null : model.Weight,
                        WeightUnitId = model.Weight == null ? (int?)null : model.WeightUnit,
                        DailyCalorie = model.DailyCalorieTarget,
                        PhoneNumber = model.PhoneNumber,
                        CellNumber = model.CellNumber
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
                    //userProfile.Biography = model.Biography;
                    userProfile.BirthDate = model.DateOfBirth;
                    userProfile.EthnicityId = model.Ethnicity;
                    userProfile.Gender = model.Gender;
                    //userProfile.MaritalStatus = model.MaritalStatus;
                    userProfile.SocialSecurityNumber = model.SSNumber;
                    if (!string.IsNullOrEmpty(model.UserProfileImage) && model.UserProfileImage.Length > 1000) // 976 is the length of blank image
                    {
                        userProfile.UserProfileImage = imageUrl;
                    }
                    if (model.RemoveProfileImage == true)
                        userProfile.UserProfileImage = string.Empty;
                    //userProfile.AvailableId = model.Availability;
                    //userProfile.UnAvailableNote = model.UnAvailabilityNote;
                    model.HeightInch = model.HeightInch ?? 0;
                    userProfile.SportsId = model.SportsId;
                    userProfile.Height = model.HeightFeet * 12 + model.HeightInch;
                    //userProfile.HeightUnitId = model.HeightUnit;
                    userProfile.Weight = model.WeightUnit == null ? null : model.Weight;
                    userProfile.WeightUnitId = model.Weight == null ? null : model.WeightUnit;
                    userProfile.DailyCalorie = model.DailyCalorieTarget;
                    userProfile.PhoneNumber = model.PhoneNumber;
                    userProfile.CellNumber = model.CellNumber;

                    _userProfileService.Update(userProfile);
                }
                _unitOfWorkAsync.SaveChanges();
                _unitOfWorkAsync.Commit();

                var invitations = _orgInvitationService.Query(x => x.InviteeEmail == user.UserEmail && x.InviteStatus == "A").Select().ToList();
                foreach (var invitation in invitations)
                {
                    var modelinput = new OrgInvitationUpdateModel();
                    modelinput.InvitationGuid = invitation.InvitationGuid;
                    _organizationInfoService.UpdateOrgInvitation(ref modelinput);
                }
                //Get Current Users all Organization and roles
                var lookupJson = string.Empty;
                _organizationInfoService.GetCoachRoleListJson(ref lookupJson, user.UserId);
                var lookupJsonObj = JsonConvert.DeserializeObject(lookupJson);

                var result = new CommonResponseModel();
                result.IsError = false;
                result.Message = new List<KeyValue>();
                result.Data = lookupJsonObj;
                return Request.CreateResponse(HttpStatusCode.OK, result);
            }
            catch (Exception ex)
            {
                _unitOfWorkAsync.Rollback();
                ErrorSignal.FromCurrentContext().Raise(ex);
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(model)));
                var exceptionResult = new CommonResponseModel();
                exceptionResult.IsError = true;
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
                var errorResult = new GeneralResponseModel {Error = true, Message = "Empty data"};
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
            inputModel.OrganizationId = model.OrganizationId;
           // inputModel.SportsId = model.SportsId;
            inputModel.AvailableDate = model.AvailableDate;
            inputModel.UserUnavailableId = model.UserUnavailableId;
            inputModel.MsgType = "";
            inputModel.MsgText = "";
            _userProfileService.ChangeUserAvailabilityAvailable(ref inputModel);
            if (inputModel.MsgType == "OK")
            {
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
        public async Task<HttpResponseMessage> ChangeUserAvailability(CoachUserAvailabilityModel model)
        {
            if (model == null)
            {
                var errorResult = new GeneralResponseModel {Error = true, Message = "Empty data"};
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
            string msgType = string.Empty, msgText = string.Empty;

            var curDate = DateTime.UtcNow;
            var endDate = model.EndDate ?? curDate;
           // endDate = endDate.AddHours(23).AddMinutes(59);

            _userProfileService.ChangeUserAvailability(user.UserId, model.AvailabilityId ?? 0, model.StartDate, endDate, model.Note, user.UserId, DateTime.UtcNow, ref msgType, ref msgText);
            if (msgType == "OK")
            {
                var result = new GeneralResponseModel();
                result.Error = false;
                result.Message = msgText;
                return Request.CreateResponse(HttpStatusCode.OK, result);
            }
            else
            {
                var result = new GeneralResponseModel();
                result.Error = true;
                result.Message = msgText;
                return Request.CreateResponse(HttpStatusCode.BadRequest, result);
            }

        }
        [HttpPost]
        [Route("ChangeUserAvailabilityV2")]
        public async Task<HttpResponseMessage> ChangeUserAvailabilityV2(UserAvailabilityModel model)
        {
            if (model == null)
            {
                var errorResult = new GeneralResponseModel { Error = true, Message = "Empty data" };
                return Request.CreateResponse(HttpStatusCode.BadRequest, errorResult);
            }
            if (model.OrgId == null || model.OrgId <= 0)
            {
                ModelState.AddModelError("", "Organization Id is required.");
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
            var updatemodel = new UserUnavailableNoteUpdateInputModel();
            updatemodel.UserId = user.UserId;
            updatemodel.CreatedBy = user.UserId;
            updatemodel.CreatedDate = DateTime.UtcNow;
            updatemodel.ActionType = "ADD";
            updatemodel.AvailableId = model.AvailabilityId;
            updatemodel.FromDate = model.StartDate;
            updatemodel.ToDate = model.EndDate;
            updatemodel.Remarks = model.Note;
            updatemodel.OrganizationId = model.OrgId;
            updatemodel.InjuryStatusId = model.InjuryStatusId;
            updatemodel.InjuryTypeId = model.InjuryTypeId;
            _userProfileService.UpdateUserAvailability(ref updatemodel);
            if (updatemodel.MsgType == "OK")
            {
                var result = new GeneralResponseModel { Error = false, Message = updatemodel.MsgText };
                return Request.CreateResponse(HttpStatusCode.OK, result);
            }
            else
            {
                var result = new GeneralResponseModel { Error = true, Message = updatemodel.MsgText };
                return Request.CreateResponse(HttpStatusCode.BadRequest, result);
            }

        }
        #endregion

        #region UserAddress

        [HttpGet]
        [Route("GetUserAddress_v2")]
        public async Task<HttpResponseMessage> GetUserAddress_v2()
        {
            try
            {
                var query = _addressService.Query(x => x.IsActive && x.DeletedDate == null && x.AddressType > 0 && x.UserInfo.UserName == Thread.CurrentPrincipal.Identity.Name && x.OrganizationId == null).Select(x => new CoachUserAddressModel()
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
                exceptionResult.Message = new List<KeyValue> { new KeyValue() { Key = "InnerException", Value = CommonHelper.ExceptionMessage()} };
                return Request.CreateResponse(HttpStatusCode.BadRequest, exceptionResult);
            }

        }
        
        [HttpGet]
        [Route("GetUserAddress")]
        public IEnumerable<CoachUserAddressModel> GetUserAddress()
        {

            var query = _addressService.Query(x => x.IsActive && x.DeletedDate == null && x.AddressType > 0 && x.UserInfo.UserName == Thread.CurrentPrincipal.Identity.Name && x.OrganizationId == null).Select(x => new CoachUserAddressModel()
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
        [Route("GetUserAddressCount")]
        public IHttpActionResult GetUserAddressCount()
        {
            var query = _addressService.Query(x => x.IsActive && x.DeletedDate == null && x.UserInfo.UserName == Thread.CurrentPrincipal.Identity.Name).Select().Count();
            return Ok(query);
        }

        [HttpPost]
        [Route("SaveUserAddress")]
        public async Task<HttpResponseMessage> SaveUserAddress(CoachUserAddressModel model)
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
                var addressIds = _addressService.Query(x => x.IsActive && x.DeletedDate == null && x.UserId == user.UserId && x.AddressType == model.AddressTypeId && x.OrganizationId == null).Select(x => x.AddressId).ToList();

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
                    address.UserId = user.UserId;
                    address.OrganizationId = model.OrganizationId;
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
        [Route("DelUserAddress/{id}")]
        public async Task<IHttpActionResult> DelUserAddress(int id)
        {
            try
            {
                var getUserTask = _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                var userAddress = _addressService.Query(x => x.DeletedDate == null && x.AddressId == id).Select().FirstOrDefault();
                if (userAddress == null)
                {
                    NotFound();
                }
                var user = await getUserTask;
                if (userAddress != null && user.UserId != userAddress.UserId)
                {
                    Unauthorized();
                }

                if (userAddress != null)
                {
                    userAddress.DeletedDate = DateTime.UtcNow;
                    _addressService.Update(userAddress);
                }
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

        #region Family

        [HttpGet]
        [Route("GetFamilyInfo")]
        public async Task<HttpResponseMessage> GetFamilyInfo()
        {
            try
            {
                var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);

                var query = _familyInfoService.Query(x => x.IsActive && x.DeletedDate == null && x.UserId == user.UserId).Select(x => new CoachFamilyInfoModel()
                {
                    Address1 = x.Address1,
                    Address2 = x.Address2,
                    CellNumber = x.CellNumber,
                    City = x.City,
                    CountryId = x.CountryId,
                    CountryName = x.Country.CountryName,
                    Email = x.Email,
                    EmergencyPriority = x.EmergencyPriority,
                    FamilyInfoId = x.FamilyInfoId,
                    FirstName = x.FirstName,
                    IsEmergencyContact = x.IsEmergerncyContact,
                    LastName = x.LastName,
                    PhoneNumber = x.PhoneNumber,
                    RelationId = x.RelationId,
                    Relation = x.Relation.RelationShip,
                    StateId = x.StateId,
                    StateName = x.StateProvince.StateName,
                    ZipCode = x.ZipCode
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
        public async Task<IHttpActionResult> SaveFamilyInfo(CoachFamilyInfoModel model)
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
                var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);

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
                        CreatedBy = user.UserId,
                        CreatedDate = DateTime.UtcNow,
                        Email = model.Email,
                        EmergencyPriority = model.EmergencyPriority,
                        FirstName = model.FirstName,
                        IsActive = true,
                        IsEmergerncyContact = model.IsEmergencyContact ?? false,
                        LastName = model.LastName,
                        MiddleName = string.Empty,
                        PhoneNumber = model.PhoneNumber,
                        RelationId = model.RelationId,
                        StateId = model.StateId,
                        UserId = user.UserId,
                        ZipCode = model.ZipCode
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
                    else if (familyInfo.UserId != user.UserId)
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
                    familyInfo.RelationId = model.RelationId;
                    familyInfo.StateId = model.StateId;
                    familyInfo.ZipCode = model.ZipCode;
                    familyInfo.UpdatedDate = DateTime.UtcNow;
                    familyInfo.UpdatedBy = user.UserId;

                    _familyInfoService.Update(familyInfo);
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
                exceptionResult.Message = new List<KeyValue> { new KeyValue() { Key = "InnerException", Value = CommonHelper.ExceptionMessage()} };
                return Content(HttpStatusCode.BadRequest, exceptionResult);
            }
        }

        [HttpDelete]
        [Route("DelFamilyInfo/{id}")]
        public async Task<IHttpActionResult> DelFamilyInfo(int id)
        {
            try
            {
                var getUserTask = _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                var familyInfo = _familyInfoService.Query(x => x.DeletedDate == null && x.FamilyInfoId == id).Select().FirstOrDefault();
                if (familyInfo == null)
                {
                    NotFound();
                }
                var user = await getUserTask;
                if (familyInfo != null && user.UserId != familyInfo.UserId)
                {
                    Unauthorized();
                }

                if (familyInfo != null)
                {
                    familyInfo.DeletedBy = user.UserId;
                    familyInfo.DeletedDate = DateTime.UtcNow;
                    _familyInfoService.Update(familyInfo);
                }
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
        public async Task<HttpResponseMessage> GetAcademicInfo()
        {
            try
            {
                var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);

                var query = _academicInfoService.Query(x => x.IsActive && x.DeletedDate == null && x.UserId == user.UserId).Select(x => new CoachAcademicInfoModel()
                {
                    AcademicInfoId = x.AcademicInfoId,
                    Acheivement = x.Acheivement,
                    ACTScore = x.ACTScore,
                    Address1 = x.Address1,
                    Address2 = x.Address2,
                    City = x.City,
                    ClassRank = x.ClassRank,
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

                var model = query.ToList();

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
        [Route("SaveAcademicInfo")]
        public async Task<IHttpActionResult> SaveAcademicInfo(CoachAcademicInfoModel model)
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
                var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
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
                        ClassRank = model.ClassRank,
                        Counselor = model.Counselor,
                        CounselorEmail = model.CounselorEmail,
                        CounselorPhoneNumber = model.CounselorPhoneNumber,
                        CountryId = model.CountryId,
                        CreatedBy = user.UserId,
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
                        UserId = user.UserId,
                        VisibilityMode = Enum.IsDefined(typeof(CommonEnums.VisibilityMode), model.VisibilityMode) ? model.VisibilityMode : (int?)null,
                        Volunteer = model.Volunteer,
                        ZipCode = model.ZipCode
                    };
                    _academicInfoService.Insert(academicInfo);
                }
                else
                {
                    var academicInfo = _academicInfoService.Query(x => x.AcademicInfoId == model.AcademicInfoId && x.IsActive && x.DeletedDate == null).Select().FirstOrDefault();
                    if (academicInfo == null || academicInfo.UserId != user.UserId)
                    {
                        ModelState.AddModelError("", "Academic Information not found for update");
                        return BadRequest(ModelState);
                    }
                    academicInfo.Acheivement = model.Acheivement;
                    academicInfo.ACTScore = model.ACTScore;
                    academicInfo.Address1 = model.Address1;
                    academicInfo.Address2 = model.Address2;
                    academicInfo.City = model.City;
                    academicInfo.ClassRank = model.ClassRank;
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
                    academicInfo.UserId = user.UserId;
                    academicInfo.VisibilityMode = model.VisibilityMode != null && Enum.IsDefined(typeof(CommonEnums.VisibilityMode), model.VisibilityMode) ? model.VisibilityMode : (int?)null;
                    academicInfo.ZipCode = model.ZipCode;
                    academicInfo.UpdatedDate = DateTime.UtcNow;
                    academicInfo.UpdatedBy = user.UserId;
                    academicInfo.Volunteer = model.Volunteer;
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
        [Route("DelAcademicInfo/{id}")]
        public async Task<IHttpActionResult> DelAcademicInfo(int id)
        {
            try
            {
                var getUserTask = _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                var academicInfo = _academicInfoService.Query(x => x.DeletedDate == null && x.AcademicInfoId == id).Select().FirstOrDefault();
                if (academicInfo == null)
                {
                    NotFound();
                }
                var user = await getUserTask;
                if (academicInfo != null && user.UserId != academicInfo.UserId)
                {
                    Unauthorized();
                }

                if (academicInfo != null)
                {
                    academicInfo.DeletedBy = user.UserId;
                    academicInfo.DeletedDate = DateTime.UtcNow;
                    _academicInfoService.Update(academicInfo);
                }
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

        #region PreviousTeam

        [HttpGet]
        [Route("GetPreviousTeam")]
        public async Task<IEnumerable<CoachPreviousTeamModel>> GetPreviousTeam()
        {
            var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var query = _previousTeamService.Query(x => x.IsActive && x.DeletedDate == null && x.UserId == user.UserId).Select(x => new CoachPreviousTeamModel()
            {
                PreviousTeamId = x.PreviousTeamId,
                OrganizationName = x.PrevOrganizationName,
                AgeLevelId = x.AgeLevelId,
                AgeLevelName = x.AgeGroup.GroupName,
                TeamSkillLevelId = x.TeamSkillLevelId,
                TeamSkillLevelName = x.TeamSkillLevel.TeamSkillName,
                PrevSportsId = x.PrevSportsId ?? 0,
                PrevSportsName = x.SportsType.SportsName,
                PrevTeamName = x.PrevTeamName,
                VisibilityMode = x.VisibilityMode
            });

            var model = query.ToList();

            return model;
        }

        [HttpPost]
        [Route("SavePreviousTeam")]
        public async Task<IHttpActionResult> SavePreviousTeam(CoachPreviousTeamModel model)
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
                var isNew = model.PreviousTeamId == 0 ? true : false;
                if (isNew)
                {
                    var previousTeam = new PreviousTeam
                    {
                        CreatedBy = user.UserId,
                        CreatedDate = DateTime.UtcNow,
                        IsActive = true,
                        PrevOrganizationName = model.OrganizationName,
                        AgeLevelId = model.AgeLevelId,
                        TeamSkillLevelId = model.TeamSkillLevelId,
                        PrevSportsId = model.PrevSportsId,
                        PrevTeamName = model.PrevTeamName,
                        UserId = user.UserId,
                        VisibilityMode = null
                    };
                     _previousTeamService.Insert(previousTeam);
                }
                else
                {
                    var previousTeam = _previousTeamService.Query(x => x.PreviousTeamId == model.PreviousTeamId && x.IsActive && x.DeletedDate == null).Select().FirstOrDefault();

                    if (previousTeam == null || previousTeam.UserId != user.UserId)
                    {
                        ModelState.AddModelError("", "Team information not found for update");
                        return BadRequest(ModelState);
                    }
                    previousTeam.IsActive = true;
                    previousTeam.PrevOrganizationName = model.OrganizationName;
                    previousTeam.AgeLevelId = model.AgeLevelId;
                    previousTeam.TeamSkillLevelId = model.TeamSkillLevelId;
                    previousTeam.PrevSportsId = model.PrevSportsId;
                    previousTeam.PrevTeamName = model.PrevTeamName;
                    previousTeam.UserId = user.UserId;
                    previousTeam.VisibilityMode = null;// Enum.IsDefined(typeof(CommonEnums.VisibilityMode), model.VisibilityMode) ? model.VisibilityMode : (int?)null;
                    previousTeam.UpdatedBy = user.UserId;
                    previousTeam.UpdatedDate = DateTime.UtcNow;

                    _previousTeamService.Update(previousTeam);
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
        [Route("DelPreviousTeam/{id}")]
        public async Task<IHttpActionResult> DelPreviousTeam(int id)
        {
            try
            {
                var getUserTask = _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                var previousTeam = _previousTeamService.Query(x => x.DeletedDate == null && x.PreviousTeamId == id).Select().FirstOrDefault();
                if (previousTeam == null)
                {
                    NotFound();
                }
                var user = await getUserTask;
                if (previousTeam != null && user.UserId != previousTeam.UserId)
                {
                    Unauthorized();
                }

                if (previousTeam != null)
                {
                    previousTeam.DeletedBy = user.UserId;
                    previousTeam.DeletedDate = DateTime.UtcNow;
                    _previousTeamService.Update(previousTeam);
                }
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
            if (!result.FormData.HasKeys()) return null;
            string first = null;
            var strings = result.FormData.GetValues(0);
            if (strings != null)
                foreach (var value in strings)
                {
                    first = value;
                    break;
                }
            var unescapedFormData = Uri.UnescapeDataString(first ?? String.Empty);
            if (!String.IsNullOrEmpty(unescapedFormData))
                return JsonConvert.DeserializeObject<T>(unescapedFormData);

            return null;
        }

        private string GetDeserializedFileName(MultipartFileData fileData)
        {
            var fileName = GetFileName(fileData);
            return JsonConvert.DeserializeObject(fileName).ToString();
        }

        public string GetFileName(MultipartFileData fileData)
        {
            return fileData == null ? string.Empty : fileData.Headers.ContentDisposition.FileName;
        }

        private class UserOrganizations
        {
            public int OrgId { get; set; }
            public int UserDocId { get; set; }
            public string OrgName { get; set; }
        }

        [HttpGet]
        [Route("GetUserDocument")]
        public async Task<HttpResponseMessage> GetUserDocument()
        {
            try
            {
                var uri = HttpContext.Current.Request.Url.Scheme + "://" + HttpContext.Current.Request.Url.Authority + HttpContext.Current.Request.ApplicationPath;
                var query = _userDocService.Query(x => x.IsActive && x.DeletedDate == null && (x.UserInfo.UserName == Thread.CurrentPrincipal.Identity.Name || x.IsSystemDoc == true)).Select(x => new CoachUserDocumentModel()
                {
                    UserDocId = x.UserDocId,
                    DocumentPath = uri + x.DocumentPath,
                    DocTypeId = x.DocumentTypeId ?? 0,
                    DocumentTypeName = x.DocumentType.DocumentName,
                    DocName = x.DocumentTypeName,
                    FileType = x.FileType,
                    IsSystemDoc = x.IsSystemDoc ?? false,
                    //VisibilityMode = x.VisibilityMode,
                    FileName = x.PhysicalDocumentName
                }).OrderByDescending(x => x.IsSystemDoc).ThenBy(x => x.UserDocId).ToList();

                var docIds = query.Select(x => x.UserDocId).ToArray();
                var sharedOrgs = _docSharedWithService.Query(x => x.IsActive && x.DeletedDate == null && docIds.Contains(x.UserDocId)).Select(x => new UserOrganizations() { OrgId = x.OrganizationId ?? 0, UserDocId = x.UserDocId, OrgName = x.OrganizationInfo.OrganizationName }).ToList();
                foreach (var item in query)
                {
                    var extension = Path.GetExtension(item.DocumentPath);
                    //if (extension != ".jpg" && extension != ".png")
                    //{
                    string imagefile;
                    switch (extension)
                    {
                        case ".doc":
                        case ".docx":
                        case ".ppt":
                        case ".pptx":
                            imagefile = "doc.png";
                            break;
                        case ".xls":
                        case ".xlsx":
                            imagefile = "excel.png";
                            break;
                        case ".XLS":
                        case ".XLSX":
                            imagefile = "excel.png";
                            break;
                        case ".pdf":
                        case ".PDF":
                            imagefile = "pdf.png";
                            break;
                        case ".jpg":
                        case ".JPG":
                        case ".jpeg":
                        case ".png":
                            imagefile = "img.png";
                            break;
                        default:
                            imagefile = "doc.png";
                            break;
                    }

                    item.ThumbImagePath = uri + "Content/images/" + imagefile;
                    //}
                    var item1 = item;
                    var docwiseOrgs = sharedOrgs.Where(x => x.UserDocId == item1.UserDocId);
                    var userOrganizationses = docwiseOrgs as UserOrganizations[] ?? docwiseOrgs.ToArray();
                    item.DocSharedOrgs = userOrganizationses.Select(x => x.OrgId).ToArray();
                    item.DocSharedOrgNames = string.Join(", ", userOrganizationses.Select(x => x.OrgName).ToArray());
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
                exceptionResult.Message = new List<KeyValue> { new KeyValue() { Key = "InnerException", Value =CommonHelper.ExceptionMessage() } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, exceptionResult);
            }

        }

       
        [HttpGet]
        [Route("DownloadUserDocument/{id}")]
        public async Task<HttpResponseMessage> DownloadUserDocument(int id)
        {

            var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var userDoc = _userDocService.Query(x => (x.UserId == user.UserId || x.IsSystemDoc == true) && x.UserDocId == id && x.IsActive && x.DeletedDate == null).Select().FirstOrDefault();
            if (userDoc == null)
                return this.Request.CreateResponse(HttpStatusCode.NotFound,
                    "The document does not exist or you do not have sufficient permission to access it.");
            var path = HttpContext.Current.Server.MapPath("~/" + userDoc.DocumentPath);
            var result = new HttpResponseMessage(HttpStatusCode.OK);
            var stream = new FileStream(path, FileMode.Open);
            result.Content = new StreamContent(stream);
            result.Content.Headers.ContentDisposition = new ContentDispositionHeaderValue("Attachment")
            {
                FileName = Path.GetFileName(userDoc.PhysicalDocumentName)
            };
           return result;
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
                _unitOfWorkAsync.BeginTransaction();

                var relativePath = "~/UserDocuments/" + Thread.CurrentPrincipal.Identity.Name;
                var getUserTask = _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                var userDocPath = HttpContext.Current.Server.MapPath(relativePath);
                var provider = GetMultipartProvider(userDocPath);
                var multiPartResult = await Request.Content.ReadAsMultipartAsync(provider);

                // On upload, files are given a generic name like "BodyPart_26d6abe1-3ae1-416a-9429-b35f15e6e5d5"
                // so this is how you can get the original file name
                var originalFileName = GetDeserializedFileName(multiPartResult.FileData.First());
                var mimeType = UtilityHelpers.GetContentType(originalFileName);
                //This is formData
                var documentModel = (CoachUploadDocumentModel)GetFormData<CoachUploadDocumentModel>(multiPartResult);

                if (documentModel.DocName == string.Empty)
                {
                    //ModelState.AddModelError("", "Document Name is required");
                    return Request.CreateResponse(HttpStatusCode.BadRequest, "Document Name is required");
                }

                var allowedExtensions = new string[] { ".jpeg", ".jpg", ".png", ".xls", ".xlsx", ".pdf", ".doc", ".docx", ".ppt", ".pptx" };
                var extension = Path.GetExtension(originalFileName).ToLower();
                if (!allowedExtensions.Contains(extension.ToLower()))
                {
                    File.Delete(multiPartResult.FileData.First().LocalFileName);
                    return Request.CreateResponse(HttpStatusCode.BadRequest, "File type is not allowed.");
                }

                // uploadedFileInfo object will give you some additional stuff like file length,
                // creation time, directory name, a few filesystem methods etc..
                var uploadedFileInfo = new FileInfo(multiPartResult.FileData.First().LocalFileName);
                uploadedFilePath = uploadedFileInfo.FullName;
                if (uploadedFileInfo.Length > 6291456) // file size should not be greater than 6 MB
                {
                    uploadedFileInfo.Delete();
                    return Request.CreateResponse(HttpStatusCode.BadRequest, "File size should not exceed 6 MB.");
                }
                var user = await getUserTask;

                string msgType = string.Empty, msgText = string.Empty;

                _userProfileService.GetDocumentValidation(user.UserId, documentModel.DocTypeId, ref  msgType, ref  msgText);

                if (msgType != "OK")
                {
                    uploadedFileInfo.Delete();
                    return Request.CreateResponse(HttpStatusCode.BadRequest, msgText);
                }


                var serverFileName = Guid.NewGuid().ToString() + extension;
                actualDocPath = userDocPath + "/" + serverFileName;
                uploadedFileInfo.CopyTo(actualDocPath, true);



                // save to DB

                var userDoc = new UserDoc()
                {
                    CreatedBy = user.UserId,
                    CreatedDate = DateTime.UtcNow,
                    DocumentPath = relativePath.Substring(2, relativePath.Length - 2) + "/" + serverFileName,
                    DocumentTypeId = documentModel.DocTypeId,
                    FileType = mimeType ?? Path.GetExtension(originalFileName),
                    IsActive = true,
                    PhysicalDocumentName = originalFileName,
                    DocumentTypeName = documentModel.DocName,
                    UserId = user.UserId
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

                // Through the request response you can return an object to the Angular controller
                // You will be able to access this in the .success callback through its data attribute
                // If you want to send something to the .error callback, use the HttpStatusCode.BadRequest instead
                //var returnData = "ReturnTest";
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
                return Request.CreateResponse(HttpStatusCode.BadRequest,CommonHelper.ExceptionMessage());
            }

        }

        [HttpPost]
        [Route("EditUserDocument")]
        public async Task<IHttpActionResult> EditUserDocument(CoachUploadDocumentModel model)
        {
            if (!ModelState.IsValid)
            {
                return BadRequest(ModelState);
            }
            try
            {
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

                //Check if other document exist with same type for same user: if exists, send already exist validation message
                var checkDocTypeExists = _userDocService.Query(x => x.DocumentTypeId == model.DocTypeId && x.UserDocId != model.UserDocId && x.UserInfo.UserName == Thread.CurrentPrincipal.Identity.Name).Select().Count();
                if (checkDocTypeExists > 0)
                {
                    ModelState.AddModelError("", "Document with same type already exists! Please delete existing one to upload new document.");
                    return BadRequest(ModelState);
                }

                var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);

                //check if user is linked to organizations
                //var userOrganizations = _organizationInfoService.GetOrganizationListModelSelectModelByUserId(user.UserId).Select(x => x.Id).ToList();
                //bool containsAllOrgs = model.DocSharedOrgs.Except(userOrganizations).Any(); //checking if DocSharedOrgs has any element except that in userOrganizations
                //if (!containsAllOrgs)
                //{
                //    ModelState.AddModelError("", "Organization list contains invalid organizations");
                //    return BadRequest(ModelState);
                //}

                userDoc.DocumentTypeId = model.DocTypeId;
                userDoc.DocumentTypeName = model.DocName;
                _userDocService.Update(userDoc);


                var existingSharedOrgs = _docSharedWithService.Query(x => x.IsActive && x.UserDocId == model.UserDocId && x.DeletedDate == null).Select().ToList();
                var addedSharedOrgs = new List<DocSharedWith>();
                _unitOfWorkAsync.BeginTransaction();
                foreach (var orgId in model.DocSharedOrgs)
                {
                    var dbSharedOrgs = existingSharedOrgs.FirstOrDefault(x => x.OrganizationId == orgId);
                    if (dbSharedOrgs == null)
                    {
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
                }
                _docSharedWithService.InsertRange(addedSharedOrgs);
                var nonexistingItems = existingSharedOrgs.Where(x => !model.DocSharedOrgs.Contains(x.OrganizationId ?? 0)).ToList();
                foreach (var item in nonexistingItems)
                {
                    _docSharedWithService.DeleteTemp(item, user.UserId);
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
                ModelState.AddModelError("", CommonHelper.ExceptionMessage());
                return BadRequest(ModelState);
            }
        }

        [HttpDelete]
        [Route("DelUserDocument/{id}")]
        public async Task<IHttpActionResult> DelUserDocument(int id)
        {
            try
            {
                var getUserTask = _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                var userDoc = _userDocService.Query(x => x.DeletedDate == null && x.UserDocId == id).Select().FirstOrDefault();
                if (userDoc == null)
                {
                    NotFound();
                }

                if (userDoc.IsSystemDoc == true)
                {
                    ModelState.AddModelError("", "System documents cannot be modified or deleted!");
                    return BadRequest(ModelState);
                }

                var user = await getUserTask;
                if (userDoc != null && user.UserId != userDoc.UserId)
                {
                    Unauthorized();
                }

                if (userDoc != null)
                {
                    userDoc.DeletedBy = user.UserId;
                    userDoc.DeletedDate = DateTime.UtcNow;
                    _userDocService.Update(userDoc);
                }
                _unitOfWorkAsync.SaveChanges();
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
        #endregion
               

        #region Sport Preferred Positions

        [HttpGet]
        [Route("GetSportsInfo")]
        public async Task<HttpResponseMessage> GetSportsInfo()
        {
            try
            {
                var coachSportsInfo = _coachSportsInfoService.Query(x => x.IsActive && x.DeletedDate == null && x.UserInfo.UserName == Thread.CurrentPrincipal.Identity.Name && x.OrganizationId == null).Select(x => new CoachSportsInfoModel()
                {
                    Biography = x.Biography,
                    SportId = x.SportsId ?? 0,
                    SportName = x.SportsType.SportsName
                }).ToList();

                
                var outputModel = new CommonResponseModel();
                outputModel.Data = coachSportsInfo;
                outputModel.Message = new List<KeyValue>();
                return Request.CreateResponse(HttpStatusCode.OK, outputModel);


            }catch(Exception ex)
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
        public async Task<IHttpActionResult> SaveSportsInfo(CoachSportsInfoModel model)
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
                var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                var coachSportsInfo = _coachSportsInfoService.Query(x => x.IsActive && x.DeletedDate == null && x.SportsId == model.SportId && x.UserId == user.UserId).Select().FirstOrDefault();
                var isNew = coachSportsInfo == null ? true : false;

                if (isNew)
                {
                    coachSportsInfo = new CoachSportsInfo
                    {
                        Biography = model.Biography,
                        CreatedBy = user.UserId,
                        CreatedDate = DateTime.UtcNow,
                        IsActive = true,
                        SportsId = model.SportId,
                        UserId = user.UserId
                    };

                    _coachSportsInfoService.Insert(coachSportsInfo);
                }
                else
                {
                    coachSportsInfo.Biography = model.Biography;
                    coachSportsInfo.SportsId = model.SportId;
                    coachSportsInfo.UpdatedDate = DateTime.UtcNow;
                    coachSportsInfo.UpdatedBy = user.UserId;

                    _coachSportsInfoService.Update(coachSportsInfo);
                }
                _unitOfWorkAsync.SaveChanges();
                return Ok();
            }
            catch (Exception ex)
            {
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
                var coachSportsInfo = _coachSportsInfoService.Query(x => x.DeletedDate == null && x.SportsId == id && x.UserId == user.UserId).Select().FirstOrDefault();
                if (coachSportsInfo == null)
                {
                    return NotFound();
                }
                _coachSportsInfoService.DeleteTemp(coachSportsInfo, user.UserId);
                _unitOfWorkAsync.SaveChanges();

                return Ok();
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                ModelState.AddModelError("", CommonHelper.ExceptionMessage());
                return BadRequest(ModelState);
            }
        }
        #endregion

        #region My Teams By -Sunil
        [HttpGet]
        [Route("GetMyTeamsGroupBySeason")]
        public async Task<HttpResponseMessage> GetMyTeamsGroupBySeason([FromUri]int? organizationId, [FromUri]bool assignedTeamOnly = false)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            if (organizationId == null || organizationId <= 0)
            {
                ModelState.AddModelError("", "OrganizationId is required");
            }
            if (!ModelState.IsValid)
            {
               return Request.CreateResponse(HttpStatusCode.BadRequest, new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true });
            }
            var input = new TeamGroupBySeasonGetInputModel
            {
                RootUrl = WebConfigurationManager.AppSettings["ApiURL"],
                OrganizationId = organizationId,
                AssignedTeamOnly = assignedTeamOnly,
                UserId = user.UserId
            };
            var data = _userProfileService.GetTeamGroupBySeason(input);
            var outputModel = new CommonResponseModel {Data = data, Message = new List<KeyValue>()};
            return Request.CreateResponse(HttpStatusCode.OK, outputModel);

        }

        [HttpGet]
        [Route("GetMyTeams/{organizationId}/{seasonId}")]
        public async Task<HttpResponseMessage> GetMyTeams(int organizationId, int seasonId = 0)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = _userProfileService.GetMyTeams(user.UserId, seasonId, organizationId: organizationId, showAll: 1, rootUrl: WebConfigurationManager.AppSettings["ApiURL"]);
            var outputModel = new CommonResponseModel();
            outputModel.Data = data;
            outputModel.Message = new List<KeyValue>();
            return Request.CreateResponse(HttpStatusCode.OK, outputModel);

        }
        [HttpGet]
        [Route("GetMyTeamDetails/{seasonTeamId}")]
        public async Task<HttpResponseMessage> GetMyTeamDetails(int seasonTeamId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = _userProfileService.GetMyTeamDetails(user.UserId, seasonTeamId, showAll: 1, rootUrl: WebConfigurationManager.AppSettings["ApiURL"]);
            var outputModel = new CommonResponseModel();
            outputModel.Data = data;
            outputModel.Message = new List<KeyValue>();
            return Request.CreateResponse(HttpStatusCode.OK, outputModel);
        }

        [HttpPost]
        [Route("SeasonTeamJerseyUpdate")]
        public async Task<HttpResponseMessage> SeasonTeamJerseyUpdate(SeasonTeamJerseyUpdateModel model)
        {
            string msgType = string.Empty, msgText = string.Empty;
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            _userProfileService.SeasonTeamJerseyUpdate(ref msgType, ref msgText, model.PlayerId, model.SeasonTeamId, model.OrganizationId, model.JerseyNumber, user.UserId);
            var outputModel = new CommonResponseModel();
            outputModel.Message = new List<KeyValue>();
            if (msgType != "OK")
            {
                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = msgText } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
            }
            return Request.CreateResponse(HttpStatusCode.OK, outputModel);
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

    }
}
