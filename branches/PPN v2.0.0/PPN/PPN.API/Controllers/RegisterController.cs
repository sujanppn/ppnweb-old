using System;
using System.Collections.Generic;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Threading;
using System.Threading.Tasks;
using System.Web.Configuration;
using System.Web.Http;
using Elmah;
using Microsoft.AspNet.Identity;
using Microsoft.Owin.Security;
using Newtonsoft.Json;
using PPN.API.Helper;
using PPN.API.Models;
using PPN.API.ViewModel;
using PPN.API.ViewModelService;
using PPN.Entities.Models.Lookups;
using PPN.Entities.Models.Sports;
using PPN.Entities.Models.User;
using PPN.Entities.StoredProcedures.Models;
using PPN.Entities.StoredProcedures.Models.Org;
using PPN.Entities.StoredProcedures.Models.Scheduler;
using PPN.Service.Lookups;
using PPN.Service.Organization;
using PPN.Service.Scheduler;
using PPN.Service.Sports;
using PPN.Service.User;
using Repository.Pattern.UnitOfWork;
using PPN.API.ViewModelService.Parent;
using PPN.Service.Measurement;
using PPN.Entities;


namespace PPN.API.Controllers
{
    [RoutePrefix("api/Register")]
    public class RegisterController : ApiController
    {
        private readonly IUserInfoService _userInfoService;
        private readonly IUnitOfWorkAsync _unitOfWorkAsync;
        private readonly IEditionCategoryService _editionCategoryService;
        private readonly IUserQuestionService _userQuestionService;
        private readonly IEmailService _emailService;
        private readonly ITaskService _taskService;
        private readonly ISportsDominantPlaceService _sportsDominantPlaceService;
        private readonly IPlayerDominantSideService _playerDominantSideService;
        private readonly IUserProfileService _userProfileService;
        private readonly IOrgInvitationService _orgInvitationService;
        private readonly IOrganizationInfoService _organizationInfoService;
        private readonly IPlayerDraftService _playerDraftService;
        private readonly IOrgPlayerViewModelService _orgPlayerViewModelService;
        private readonly IOrganizationCoachService _organizationCoachService;
        private readonly IOrganizationViewModelService _organizationViewModelService;
        private readonly INotificationViewModelService _notificationViewModelService;
        private readonly IOrgGroupViewModelService _orgGroupViewModelService;
        private readonly IParentViewModelService _parentViewModelService;
        private readonly IExternalLoginViewModelService _externalLoginViewModelService;
        private readonly IBioCategoryService _bioCategoryService;
        private readonly IPlayerSettingViewModelService _playerSettingViewModelService;
        private readonly IUnverifiedPlayerService _unverifiedPlayerService;

        public RegisterController(IUnitOfWorkAsync unitOfWorkAsync,
            IUserInfoService userInfoService, IEditionCategoryService editionCategoryService, IUserQuestionService userQuestionService, IEmailService emailService, ITaskService taskService,
            ISportsDominantPlaceService sportsDominantPlaceService, IPlayerDominantSideService playerDominantSideService,
            IUserProfileService userProfileService, IOrgInvitationService orgInvitationService, IOrganizationInfoService organizationInfoService,
            IPlayerDraftService playerDraftService, IOrgPlayerViewModelService orgPlayerViewModelService, IOrganizationCoachService organizationCoachService,
            IOrganizationViewModelService organizationViewModelService, INotificationViewModelService notificationViewModelService, IOrgGroupViewModelService orgGroupViewModelService, IParentViewModelService parentViewModelService,
            IExternalLoginViewModelService externalLoginViewModelService, IBioCategoryService bioCategoryService, IPlayerSettingViewModelService playerSettingViewModelService,
            IUnverifiedPlayerService unverifiedPlayerService
            )
        {
            _unitOfWorkAsync = unitOfWorkAsync;
            _userInfoService = userInfoService;
            _editionCategoryService = editionCategoryService;
            _userQuestionService = userQuestionService;
            _emailService = emailService;
            _taskService = taskService;
            UserManager = Startup.UserManagerFactory();
            AccessTokenFormat = Startup.OAuthOptions.AccessTokenFormat;
            _sportsDominantPlaceService = sportsDominantPlaceService;
            _playerDominantSideService = playerDominantSideService;
            _userProfileService = userProfileService;
            _orgInvitationService = orgInvitationService;
            _organizationInfoService = organizationInfoService;
            _playerDraftService = playerDraftService;
            _orgPlayerViewModelService = orgPlayerViewModelService;
            _organizationCoachService = organizationCoachService;
            _organizationViewModelService = organizationViewModelService;
            _notificationViewModelService = notificationViewModelService;
            _orgGroupViewModelService = orgGroupViewModelService;
            _parentViewModelService = parentViewModelService;
            _externalLoginViewModelService = externalLoginViewModelService;
            _bioCategoryService = bioCategoryService;
            _playerSettingViewModelService = playerSettingViewModelService;
            _unverifiedPlayerService = unverifiedPlayerService;
        }

        public CustomUserManager UserManager { get; private set; }
        public ISecureDataFormat<AuthenticationTicket> AccessTokenFormat { get; private set; }

        [HttpGet]
        [AllowAnonymous]
        [Route("GetEditionCategory")]
        public IEnumerable<MySelectModel> GetEditionCategory()
        {
            var editionTypes = _editionCategoryService.Query(x => x.IsActive && x.DeletedDate == null).Select(x => new MySelectModel { Id = x.EditionCategoryId, Value = x.EditionCategoryName }).ToList();
            return editionTypes;
        }


        [HttpGet]
        [AllowAnonymous]
        [Route("GetSecurityQuestions/{memberType}")]
        public IEnumerable<SelectModel> GetSecurityQuestions(int memberType)
        {
            return _userQuestionService.Query(x => x.IsActive && x.DeletedDate == null && x.QuestionType == "Password Forgot" && x.EditionCategoryId == memberType).Select(x => new SelectModel { Id = x.QuestionId, Value = x.QuestionText }).ToList();
        }

        [HttpPost]
        [AllowAnonymous]
        [Route("IsUserAvailable")]
        public async Task<HttpResponseMessage> IsUserAvailable(RegistrationUserAvailableModel model)
        {
            var outputModel = new CommonResponseModel();
            outputModel.Message = new List<KeyValue>();
            var message = new List<KeyValue>();
            if (model == null)
            {
                message.Add(new KeyValue { Key = "", Value = "Empty data" });
                outputModel.IsError = true;
                return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
            }
            if (!ModelState.IsValid)
            {
                outputModel.IsError = true;
                outputModel.Message = CommonHelper.GetModelStateError(ModelState);
                return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
            }
            var restrictedUserNames = UtilityHelpers.GetAppSettings("restrictedUserNames");
            if (!string.IsNullOrEmpty(restrictedUserNames))
            {
                var restrictedUserNamesArray = restrictedUserNames.Split(',');

                if (restrictedUserNamesArray.Contains(model.UserName.Trim()))
                {
                    message.Add(new KeyValue { Key = "UserName", Value = "UserName is restricted" });
                }
            }
            var existingUserEmail = _userInfoService.Query(x => x.UserEmail == model.Email && x.DeletedDate == null).Select().Any();
            if (existingUserEmail)
                message.Add(new KeyValue { Key = "UserEmail", Value = "Email already exists" });

            var existingUser = _userInfoService.Query(x => x.UserName == model.UserName && x.DeletedDate == null).Select().Any();
            if (existingUser)
            {
                message.Add(new KeyValue { Key = "UserName", Value = "User Name already exists" });
            }
            else
            {
                var unverifiedPlayer = _unverifiedPlayerService.Query(x => x.UserName == model.UserName).Select().Any();
                if (unverifiedPlayer)
                {
                    message.Add(new KeyValue { Key = "UserName", Value = "User Name already exists" });
                }
            }

            outputModel.Message = message;
            outputModel.Data = model;
            if (message.Any())
            {
                outputModel.IsError = true;
                return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
            }
            return Request.CreateResponse(HttpStatusCode.OK, outputModel);
        }

        [HttpPost]
        [AllowAnonymous]
        [Route("SavePlayer")]
        public async Task<HttpResponseMessage> SavePlayer(SavePlayerInfoModel model)
        {

            var outputModel = new CommonResponseModel { Message = new List<KeyValue>() };
            var message = new List<KeyValue>();

            #region ErrorCheck
            if (model == null)
            {
                message.Add(new KeyValue { Key = "EmptyData", Value = "Empty data" });
                outputModel.IsError = true;
                outputModel.Message = message;
                return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
            }

            if (!ModelState.IsValid)
            {
                outputModel.IsError = true;
                outputModel.Message = CommonHelper.GetModelStateError(ModelState);
                return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
            }



            var restrictedUserNames = UtilityHelpers.GetAppSettings("restrictedUserNames");
            if (!string.IsNullOrEmpty(restrictedUserNames))
            {
                var restrictedUserNamesArray = restrictedUserNames.Split(',');

                if (restrictedUserNamesArray.Contains(model.UserName.Trim()))
                {
                    message.Add(new KeyValue { Key = "UserName", Value = "UserName is restricted" });
                }
            }

            var unverifiedPlayer = _unverifiedPlayerService.Queryable().Where(x => x.UserName == model.UserName).FirstOrDefault();


            var existingUserEmail = _userInfoService.Query(x => x.UserEmail == model.Email && x.DeletedDate == null).Select().Any();
            if (existingUserEmail)
                message.Add(new KeyValue { Key = "UserEmail", Value = "Email already exists" });


            if (unverifiedPlayer.IsVerified)
            {
                var existingUser = _userInfoService.Query(x => x.UserName == model.UserName && x.DeletedDate == null).Select().Any();
                if (existingUser)
                    message.Add(new KeyValue { Key = "UserName", Value = "User Name already exists" });
            }

            UserInfo user = await UserManager.FindByNameAsync(model.UserName);
            IdentityResult code = await UserManager.ChangePasswordAsync(user.UserId, "123456", model.Password);

            if (code == IdentityResult.Success)
            { }

           // UserInfo userInfo = null;
            if (!unverifiedPlayer.IsVerified)
            {
                user = _userInfoService.Query(x => x.UserName == model.UserName && x.DeletedDate == null).Select().FirstOrDefault();
            }


            if (message.Any())
            {
                outputModel.IsError = true;
                outputModel.Message = message;
                return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
            }
            #endregion

            user.FirstName = model.FirstName;
            user.MiddleName = model.MiddleName;
            user.LastName = model.LastName;
            user.UserEmail = model.Email.ToLower();
            user.ReceiveInfo = true;
            user.UserStatus = 0;


            EditionCategory editionCategoryShortName = null;

            try
            {
                _unitOfWorkAsync.BeginTransaction();
                // var result = await UserManager.CreateAsync(user, model.Password);
                _userInfoService.Update(user);
                var userProfile = new UserProfile
                {
                    UserId = user.UserId,
                    BirthDate = model.DateOfBirth,
                    EthnicityId = model.Ethnicity,
                    Gender = model.Gender,
                    SocialSecurityNumber = model.SSNumber,
                    SportsId = model.SportsId,
                    Height = model.HeightFeet * 12 + model.HeightInch,
                    Weight = model.Weight,
                    WeightUnitId = model.WeightUnit,
                    DailyCalorie = model.DailyCalorieTarget,
                    PhoneNumber = model.PhoneNumber,
                    CellNumber = model.CellNumber,
                    HighSchoolGraduation = model.HighSchoolGraduation
                };

                //_userProfileService.Insert(userProfile);
                _userProfileService.Update(userProfile);

                editionCategoryShortName = _editionCategoryService.GetById(user.EditionCategoryId);
                if (editionCategoryShortName.ShortName == "PL")
                {
                    var existingPlayerDraft = _playerDraftService.Query(x => x.IsActive && x.SportsId == model.SportsId && x.UserId == user.UserId && x.OrganizationId == null && x.DeletedDate == null).Select().FirstOrDefault();
                    //if (existingPlayerDraft == null)
                    //{
                    //    var playerDraft = new PlayerDraft
                    //    {
                    //        CreatedBy = userInfo.UserId,
                    //        CreatedDate = DateTime.UtcNow,
                    //        IsActive = true,
                    //        SportsId = model.SportsId,
                    //        UserId = userInfo.UserId
                    //    };
                    //    //_playerDraftService.Insert(playerDraft);
                    //}
                    // existingPlayerDraft.SportsId = model.SportsId;

                    existingPlayerDraft.IsActive = true;
                    _playerDraftService.Update(existingPlayerDraft);

                    var sportsDomPlaces = _sportsDominantPlaceService.Query(x => x.IsActive && x.DeletedDate == null && x.SportsId == model.SportsId)
                              .Select(x => new DominantSideModel
                              {
                                  DominantPlaceId = x.DominantPlaceId,
                                  DominantPlaceName = x.DominantPlaceName
                              }).ToList();
                    var addedDomSides = new List<PlayerDominantSide>();
                    foreach (var domPlace in sportsDomPlaces)
                    {
                        var dominantSide = new PlayerDominantSide
                        {
                            CreatedBy = user.UserId,
                            CreatedDate = DateTime.UtcNow,
                            DominantPlaceId = domPlace.DominantPlaceId,
                            DominantType = "R",
                            IsActive = true,
                            UserId = user.UserId
                        };
                        addedDomSides.Add(dominantSide);
                    }
                    _playerDominantSideService.InsertRange(addedDomSides);
                }

                _emailService.SendRegisterEmail(user.UserCode, user.FirstName, user.UserEmail);
                _unitOfWorkAsync.SaveChanges();
                _unitOfWorkAsync.Commit();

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
                if (editionCategoryShortName.ShortName == "PL")
                {
                    var bioModel = new BioMeasurementViewModel();
                    bioModel.MeasurementDate = DateTime.UtcNow;
                    bioModel.RequestingUserId = user.UserId;
                    bioModel.UserId = user.UserId;
                    bioModel.BioMeasurementViewModelList = new List<BioMeasurementViewModel>();
                    bioModel.BioMeasurementViewModelList.Add(new BioMeasurementViewModel { BioCategoryId = heightBioCategoryId, BioMeasurementValue = userProfile.Height });
                    bioModel.BioMeasurementViewModelList.Add(new BioMeasurementViewModel { BioCategoryId = weightBioCategoryId, BioMeasurementValue = userProfile.Weight });

                    _playerSettingViewModelService.SaveBiometricInformation(bioModel, false);
                }
            }
            catch (Exception ex)
            {
                _unitOfWorkAsync.Rollback();
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(model)));
                ErrorSignal.FromCurrentContext().Raise(ex);
                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
            }
            //JoinOrgId and SeasonId 
            try
            {
                var response = _orgPlayerViewModelService.OrgPlayerUpdateUnverifiedPlayer(model.UserName, user.UserId);

                //if (model.JoinOrgId.HasValue)
                //{
                //    if (editionCategoryShortName.ShortName == "PL")
                //    {
                //        var orgId = Convert.ToInt32(model.JoinOrgId);
                //        var organization = _organizationInfoService.Queryable().Where((x => x.OrganizationId == model.JoinOrgId));
                //        var organizationName = organization.Select(x => x.OrganizationName).FirstOrDefault();
                //        var response = _orgPlayerViewModelService.OrgPlayerUpdate(orgId, user.UserId);
                //        var adminCoachList = _organizationViewModelService.OrgAdminCoachListGetByCode(orgId);
                //        var playerName = model.FirstName + " " + model.LastName;
                //        _notificationViewModelService.SendNewPlayerSignedUpNotification(adminCoachList, playerName, organizationName);

                //        if (response.IsError == false)
                //        {
                //            _unitOfWorkAsync.BeginTransaction();
                //            var unverifiedPlayer = _unverifiedPlayerService.Queryable().Where(x => x.UserName == model.UserName).FirstOrDefault();
                //            if (unverifiedPlayer != null)
                //            {
                //                unverifiedPlayer.IsVerified = true;
                //                _unverifiedPlayerService.Update(unverifiedPlayer);
                //            }
                //            _unitOfWorkAsync.SaveChanges();
                //            _unitOfWorkAsync.Commit();

                //            var orgPlayerUpdateInputModel = (OrgPlayerUpdateInputModel)response.Data;

                //            var orgPlayerToSeasonViewModel = new OrgPlayerToSeasonViewModel();
                //            orgPlayerToSeasonViewModel.OrgId = model.JoinOrgId;
                //            orgPlayerToSeasonViewModel.SeasonId = unverifiedPlayer.SeasonId;
                //            orgPlayerToSeasonViewModel.PlayerIds = new int[] { orgPlayerUpdateInputModel.ReturnPrimaryID };
                //            _orgPlayerViewModelService.CopyPlayersToSeason(orgPlayerToSeasonViewModel);
                //        }
                //    }
                //}


            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(model)));
                ErrorSignal.FromCurrentContext().Raise(ex);
                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
            }

            return Request.CreateResponse(HttpStatusCode.OK, outputModel);
        }



        [HttpPost]
        [AllowAnonymous]
        [Route("RegisterV2")]
        public async Task<HttpResponseMessage> RegisterV2(RegistrationModelV2 model)
        {
            var outputModel = new CommonResponseModel { Message = new List<KeyValue>() };
            var message = new List<KeyValue>();

            #region ErrorCheck
            if (model == null)
            {
                message.Add(new KeyValue { Key = "EmptyData", Value = "Empty data" });
                outputModel.IsError = true;
                outputModel.Message = message;
                return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
            }


            if (!ModelState.IsValid)
            {
                outputModel.IsError = true;
                outputModel.Message = CommonHelper.GetModelStateError(ModelState);
                return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
            }


            if (model.ForceRegister != true)
            {
                var weburl = WebConfigurationManager.AppSettings["ApiURL"];
                var isExistingSameUsers = _userProfileService.Query(x => x.BirthDate == model.DateOfBirth && x.UserInfo.FirstName == model.FirstName && x.UserInfo.LastName == model.LastName && x.UserInfo.EditionCategoryId == model.MemberType && x.UserInfo.DeletedDate == null).Select(x => new DuplicateUserModel { Email = x.UserInfo.UserEmail, FirstName = x.UserInfo.FirstName, LastName = x.UserInfo.LastName, ProfileImage = x.UserProfileImage.Length > 0 ? weburl + x.UserProfileImage : string.Empty }).ToList();
                if (isExistingSameUsers.Any())
                {
                    message.Add(new KeyValue { Key = "SameUserAlreadyExists", Value = "User already exists with same information. Please contact your coach or PPN " });
                    outputModel.IsError = true;
                    outputModel.Message = message;
                    outputModel.Data = isExistingSameUsers;
                    return Request.CreateResponse(HttpStatusCode.Conflict, outputModel);
                }

            }

            if (!UtilityHelpers.RecaptchaValidate(model.RecaptchaResponse))
            {
                message.Add(new KeyValue { Key = "RecaptchaResponse", Value = "Failed!!! Invalid Captcha" });
                outputModel.IsError = true;
                outputModel.Message = message;
                return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
            }


            var restrictedUserNames = UtilityHelpers.GetAppSettings("restrictedUserNames");
            if (!string.IsNullOrEmpty(restrictedUserNames))
            {
                var restrictedUserNamesArray = restrictedUserNames.Split(',');

                if (restrictedUserNamesArray.Contains(model.UserName.Trim()))
                {
                    message.Add(new KeyValue { Key = "UserName", Value = "UserName is restricted" });
                }
            }
            var existingUserEmail = _userInfoService.Query(x => x.UserEmail == model.Email && x.DeletedDate == null).Select().Any();
            if (existingUserEmail)
                message.Add(new KeyValue { Key = "UserEmail", Value = "Email already exists" });

            var existingUser = _userInfoService.Query(x => x.UserName == model.UserName && x.DeletedDate == null).Select().Any();
            if (existingUser)
                message.Add(new KeyValue { Key = "UserName", Value = "User Name already exists" });




            if (message.Any())
            {
                outputModel.IsError = true;
                outputModel.Message = message;
                return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
            }
            #endregion

            var user = new UserInfo
            {
                UserCode = Guid.NewGuid(),
                UserName = model.UserName.ToLower().Trim(),
                FirstName = model.FirstName,
                MiddleName = model.MiddleName,
                LastName = model.LastName,
                UserEmail = model.Email.ToLower(),
                PreventLogin = false,
                EmailVerified = false,
                RegisterDate = DateTime.UtcNow,
                CreatedDate = DateTime.UtcNow,
                UserPassword = model.Password,
                //MemberTypeId = model.MemberType,
                EditionCategoryId = model.MemberType ?? 0,
                ReceiveInfo = true,
                ReferenceFrom = model.ReferenceFrom,
                UserStatus = 0,
                DontSendEmail = false
            };

            // If email contains @starsandstripessports.com then make it verified and don't send emails to that account
            if (user.UserEmail.Contains("@starsandstripessports.com"))
            {
                user.DontSendEmail = true;
                user.EmailVerified = true;
            }
            EditionCategory editionCategoryShortName = null;

            try
            {
                _unitOfWorkAsync.BeginTransaction();

                var result = await UserManager.CreateAsync(user, model.Password);
                model.HeightFeet = model.HeightFeet ?? 0;
                model.HeightInch = model.HeightInch ?? 0;
                model.Weight = model.Weight ?? 0;
                var userProfile = new UserProfile
                {
                    UserId = user.UserId,
                    BirthDate = model.DateOfBirth,
                    EthnicityId = model.Ethnicity,
                    Gender = model.Gender,
                    SocialSecurityNumber = model.SSNumber,
                    SportsId = model.SportsId,
                    Height = model.HeightFeet * 12 + model.HeightInch,
                    Weight = model.Weight,
                    WeightUnitId = model.WeightUnit,
                    DailyCalorie = model.DailyCalorieTarget,
                    PhoneNumber = model.PhoneNumber,
                    CellNumber = model.CellNumber,
                    HighSchoolGraduation = model.HighSchoolGraduation

                };

                _userProfileService.Insert(userProfile);
                editionCategoryShortName = _editionCategoryService.GetById(user.EditionCategoryId);
                if (editionCategoryShortName.ShortName == "PL")
                {
                    var existingPlayerDraft = _playerDraftService.Query(x => x.IsActive && x.SportsId == model.SportsId && x.UserId == user.UserId && x.OrganizationId == null && x.DeletedDate == null).Select().FirstOrDefault();
                    if (existingPlayerDraft == null)
                    {
                        var playerDraft = new PlayerDraft
                        {
                            CreatedBy = user.UserId,
                            CreatedDate = DateTime.UtcNow,
                            IsActive = true,
                            SportsId = model.SportsId,
                            UserId = user.UserId
                        };
                        _playerDraftService.Insert(playerDraft);
                    }

                    var sportsDomPlaces = _sportsDominantPlaceService.Query(x => x.IsActive && x.DeletedDate == null && x.SportsId == model.SportsId)
                              .Select(x => new DominantSideModel
                              {
                                  DominantPlaceId = x.DominantPlaceId,
                                  DominantPlaceName = x.DominantPlaceName
                              }).ToList();
                    var addedDomSides = new List<PlayerDominantSide>();
                    foreach (var domPlace in sportsDomPlaces)
                    {
                        var dominantSide = new PlayerDominantSide
                        {
                            CreatedBy = user.UserId,
                            CreatedDate = DateTime.UtcNow,
                            DominantPlaceId = domPlace.DominantPlaceId,
                            DominantType = "R",
                            IsActive = true,
                            UserId = user.UserId
                        };
                        addedDomSides.Add(dominantSide);
                    }
                    _playerDominantSideService.InsertRange(addedDomSides);

                }

                // If email contains @starsandstripessports.com then we make flag DontSendEmail as true during registration time - check line number 530 above
                // therefore we don't need to send registration email to such accounts email
                if (user.DontSendEmail == false)
                {
                    _emailService.SendRegisterEmail(user.UserCode, user.FirstName, user.UserEmail);
                }

                _unitOfWorkAsync.SaveChanges();
                _unitOfWorkAsync.Commit();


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
                if (editionCategoryShortName.ShortName == "PL")
                {
                    var bioModel = new BioMeasurementViewModel();
                    bioModel.MeasurementDate = DateTime.UtcNow;
                    bioModel.RequestingUserId = user.UserId;
                    bioModel.UserId = user.UserId;

                    bioModel.BioMeasurementViewModelList = new List<BioMeasurementViewModel>();
                    bioModel.BioMeasurementViewModelList.Add(new BioMeasurementViewModel { BioCategoryId = heightBioCategoryId, BioMeasurementValue = userProfile.Height });
                    bioModel.BioMeasurementViewModelList.Add(new BioMeasurementViewModel { BioCategoryId = weightBioCategoryId, BioMeasurementValue = userProfile.Weight });

                    _playerSettingViewModelService.SaveBiometricInformation(bioModel, false);
                }


            }
            catch (Exception ex)
            {
                _unitOfWorkAsync.Rollback();
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(model)));
                ErrorSignal.FromCurrentContext().Raise(ex);
                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
            }
            //JoinOrgId
            try
            {
                if (editionCategoryShortName.ShortName == "PR")
                {
                    var data = _parentViewModelService.ParentPlayerMapJoinVm(user.UserId);
                    if (data.MsgCode != "Ok")
                    {
                        outputModel.IsError = true;
                        outputModel.Message = data.Message;
                        return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
                    }
                }
                if (model.JoinOrgId.HasValue)
                {
                    if (editionCategoryShortName.ShortName == "PL")
                    {
                        var orgId = Convert.ToInt32(model.JoinOrgId);
                        var organization = _organizationInfoService.Queryable().Where((x => x.OrganizationId == model.JoinOrgId));
                        var organizationName = organization.Select(x => x.OrganizationName).FirstOrDefault();
                        var data = _orgPlayerViewModelService.OrgPlayerUpdate(orgId, user.UserId);
                        //notification for all the admin coaches of the org about player signed up in organization
                        //var adminCoachList = _organizationViewModelService.OrgAdminCoachListGet(orgId);
                        if(data.IsError != true)
                        {
                            var adminCoachList = _organizationViewModelService.OrgAdminCoachListGetByCode(orgId);
                            var playerName = model.FirstName + " " + model.LastName;
                            _notificationViewModelService.SendNewPlayerSignedUpNotification(adminCoachList, playerName, organizationName);
                        }
                    }
                    else if (editionCategoryShortName.ShortName == "CO")
                    {
                        var coachModel = new OrgCoachUpdateInputModel
                        {
                            OrganizationId = Convert.ToInt32(model.JoinOrgId),
                            UserId = user.UserId,
                            MsgText = string.Empty,
                            MsgType = string.Empty,
                            IsActive = true,
                            JoinDate = DateTime.UtcNow,
                            ActionType = "ADD"
                        };
                        _organizationCoachService.OrgCoachUpdate(ref coachModel);
                    }


                }
                if (model.JoinGroupId.HasValue && model.JoinGroupId > 0)
                {
                    if(CommonHelper.TrackRegistrationByGroupURL() == true)
                    {
                        ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(model)));
                    }
                    _orgGroupViewModelService.PlayerToGroupUpdate(user.UserId, Convert.ToInt32(model.JoinGroupId), model.SeasonId);
                }
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(model)));
                ErrorSignal.FromCurrentContext().Raise(ex);
            }

            //External Login update
            try
            {
                if (!string.IsNullOrEmpty(model.ExternalAccessToken))
                {
                    var externalLoginModel = new ExternalLoginUpdate_InputViewModel()
                    {
                        ExternalIdentifier = model.ExternalIdentifier,
                        Email = model.ExternalEmail,
                        OAuthAccessToken = model.ExternalAccessToken,
                        UserId = user.UserId,
                        ProviderName = model.ProviderName
                    };
                    _externalLoginViewModelService.UpdateExternalLogin(externalLoginModel);
                }
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Error in associating external account to PPN. You can login and continue further." } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
            }

            /* 
             * Update on 11-20-2017 issue in case of paid event 
             * try
             {
                 if (model.JoinEventGuid.HasValue)
                 {
                     var joinEventGuidString = Convert.ToString(model.JoinEventGuid);
                     _taskService.PublicEventEmailInvitationJoin(user.UserEmail, joinEventGuidString, null);
                     var eventDetail = _taskService.GetEventDetailById(0, user.UserId, 0, string.Empty, true, joinEventGuidString);
                     if (eventDetail != null )
                     {

                         var signUpModel = new EventSignUpInputModel
                         {
                             EventMetaId = eventDetail.EventMetaId,
                             UserId = user.UserId,
                             RequestingUserId = user.UserId
                         };
                         _taskService.EventSignupUpdate(ref signUpModel);
                     }

                 }
             }
             catch (Exception ex)
             {
                 ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(model)));
                 ErrorSignal.FromCurrentContext().Raise(ex);
             }*/

            return Request.CreateResponse(HttpStatusCode.OK, outputModel);
        }



        [HttpGet]
        [Authorize]
        [Route("JoinGroupUsingGroupId/{joinGroupId}/{seasonId}")]
        public async Task<HttpResponseMessage> JoinGroupUsingGroupId(int joinGroupId, int? seasonId = 0)
        {
            var outputModel = new CommonResponseModel { Message = new List<KeyValue>() };
            var message = new List<KeyValue>();
            var user = await UserManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);

            if (joinGroupId > 0)
            {
                try
                {
                    var data = _orgGroupViewModelService.PlayerToGroupUpdate(user.UserId, Convert.ToInt32(joinGroupId), seasonId);
                    if (data.IsError == true)
                    {
                        outputModel = data;
                        return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
                    }
                }
                catch (Exception e)
                {
                    outputModel.IsError = true;
                    outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = e.Message } };
                    return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
                }
            }
            return Request.CreateResponse(HttpStatusCode.OK, outputModel);
        }


        [HttpGet]
        [AllowAnonymous]
        [Route("ActivateAccount/{id}")]
        public async Task<IHttpActionResult> ActivateAccount(string id)
        {
            if (!ModelState.IsValid)
            {
                return BadRequest(ModelState);
            }
            // var id = "B775623D-62E8-427D-BC9C-CF11C1A7B385";
            // int id=new int("B775623D-62E8-427D-BC9C-CF11C1A7B385")
            var data = _userInfoService.GetUserByGuid(Guid.Parse(id));
            if (data != null && data.EmailVerified == false)
            {
                data.EmailVerified = true;
                data.DontSendEmail = false;
                _userInfoService.Update(data);
                _unitOfWorkAsync.SaveChanges();
                //Check if any accepted invitations exist and assign user to Organization
                var invitations = _orgInvitationService.Query(x => x.InviteeEmail == data.UserEmail && x.InviteStatus == "A").Select().ToList();
                foreach (var invitation in invitations)
                {
                    var modelinput = new OrgInvitationUpdateModel();
                    modelinput.InvitationGuid = invitation.InvitationGuid;
                    _organizationInfoService.UpdateOrgInvitation(ref modelinput);
                }
            }
            return Ok();
        }

        [Authorize]
        [HttpGet]
        [Route("GetDefaultEventId")]
        public async Task<IHttpActionResult> GetDefaultEventId()
        {
            var user = await UserManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            Int64 eventId;
            _taskService.GetPublicEventId(user.UserEmail, out eventId);
            return Ok(eventId);
        }
        #region Common
        private IHttpActionResult GetErrorResult(IdentityResult result)
        {
            if (result == null)
            {
                return InternalServerError();
            }

            ModelState.Clear();

            if (!result.Succeeded)
            {
                if (result.Errors != null)
                {
                    foreach (string error in result.Errors)
                    {

                        ModelState.AddModelError("", error);
                    }
                }

                if (ModelState.IsValid)
                {
                    // No ModelState errors are available to send, so just return an empty BadRequest.
                    return BadRequest();
                }

                return BadRequest(ModelState);
            }

            return null;
        }
        #endregion
    }
}
