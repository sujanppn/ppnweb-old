using System;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
using System.Web.Http;
using Elmah;
using Microsoft.AspNet.Identity;
using Newtonsoft.Json;
using PPN.API.Helper;
using PPN.API.Models;
using PPN.API.ViewModelService;
using PPN.Entities.Models;
using PPN.Entities.Models.User;
using PPN.Service;
using PPN.Service.User;
using Repository.Pattern.UnitOfWork;
using PPN.API.ViewModelService.Setting;
using System.Net.Http;
using System.Net;
using PPN.API.ViewModel;
using System.Collections.Generic;
using PPN.API.ViewModel.Setting;

namespace PPN.API.Controllers
{
    [Authorize]
    [RoutePrefix("api/Settings")]
    public class SettingsController : ApiController
    {
        private readonly IUnitOfWorkAsync _unitOfWorkAsync;
        private readonly IUserQuestionService _userQuestionService;
        private readonly IUserQuestionAnsService _userQuestionAnsService;
        private readonly IUserProfileService _userProfileService;
        private readonly IVerifyTokenService _verifyTokenService;

        private readonly CustomUserManager _userManager;

        private CommonResponseModel _response;
        private readonly ISettingViewModelService _settingViewModelService;
        public SettingsController(IUnitOfWorkAsync unitOfWorkAsync, IUserQuestionService userQuestionService, IUserQuestionAnsService userQuestionAnsService,
            IUserProfileService userProfileService, IVerifyTokenService verifyTokenService, ISettingViewModelService settingViewModelService)
        {
            _unitOfWorkAsync = unitOfWorkAsync;
            _userQuestionService = userQuestionService;
            _userQuestionAnsService = userQuestionAnsService;
            _userProfileService = userProfileService;
            _verifyTokenService = verifyTokenService;
            _settingViewModelService = settingViewModelService;
            _userManager = Startup.UserManagerFactory();
        }

        [HttpPost]
        [Route("GetUserQuestions")]
        public async Task<IHttpActionResult> GetUserQuestions(object secret)
        {
            if (secret == null)
            {
                ModelState.AddModelError("", "Invalid password");
                return BadRequest(ModelState);
            }
            var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            string pass = secret.ToString();
            var result = _userManager.PasswordHasher.VerifyHashedPassword(user.UserPassword, pass);
            if (result == PasswordVerificationResult.Success)
            {
                //Issue a verifyToken and send it in the response
                var token = new VerifyToken
                {
                    CreatedDate = DateTime.UtcNow,
                    IssuedDate = DateTime.UtcNow,
                    ExpiredDate = DateTime.UtcNow.AddMinutes(20),
                    IsActive = true,
                    TokenCode = Guid.NewGuid(),
                    TokenType = (int) CommonEnums.VerifyTokenType.SecurityQuesUpdate,
                    UserId = user.UserId
                };

                _verifyTokenService.Insert(token);
                await _unitOfWorkAsync.SaveChangesAsync();

                var model = new SecurityQuestionsModel();
                model.Questions = _userQuestionService.Query(x => x.IsActive && x.DeletedDate == null && x.QuestionType == "Password Forgot" && x.EditionCategoryId == user.EditionCategoryId).Select(x => new SelectModel() { Id = x.QuestionId, Value = x.QuestionText }).ToList();
                var userQuesAns = _userQuestionAnsService.Query(x => x.IsActive && x.DeletedDate == null & x.UserId == user.UserId).Select(x => new SelectModel() { Id = x.QuestionId, Value = x.AnswerText }).ToList();
                if (userQuesAns.Count == 2)
                {
                    var quesAns1 = userQuesAns.First();
                    model.Question1 = quesAns1.Id;
                    model.Answer1 = quesAns1.Value;
                    var quesAns2 = userQuesAns.Skip(1).Take(1).First();
                    model.Question2 = quesAns2.Id;
                    model.Answer2 = quesAns2.Value;
                }
                model.Token = token.TokenCode;
                return Ok(model);
            }

            ModelState.AddModelError("model.Password", "Invalid password");
            return BadRequest(ModelState);
        }

        [HttpPost]
        [Route("SaveUserQuestions")]
        public async Task<IHttpActionResult> SaveUserQuestions(SecurityAnswersModel model)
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
                var isValidToken = _verifyTokenService.CheckTokenValidity(user.UserId, model.Token, (int)CommonEnums.VerifyTokenType.SecurityQuesUpdate);
                if (!isValidToken)
                {
                    ModelState.AddModelError("invalid_token", "Token is either invalid or expired. Please retrieve the questions again.");
                    return BadRequest(ModelState);
                }
                var setTokenInactive =  _verifyTokenService.SetTokenAsInactiveAsync(user.UserId, model.Token);
                var quesAns = _userQuestionAnsService.Query(x => x.IsActive && x.DeletedDate == null & x.UserId == user.UserId).Select().ToList();

                _unitOfWorkAsync.BeginTransaction();
                if (quesAns.Count == 2)
                {
                    quesAns[0].QuestionId = model.Question1;
                    quesAns[0].AnswerText = model.Answer1;
                    quesAns[0].UpdatedDate = DateTime.UtcNow;
                    quesAns[1].QuestionId = model.Question2;
                    quesAns[1].AnswerText = model.Answer2;
                    quesAns[1].UpdatedDate = DateTime.UtcNow;

                    _userQuestionAnsService.Update(quesAns[0]);
                    _userQuestionAnsService.Update(quesAns[1]);

                }
                else
                {
                    var quesAnswer = new UserQuestionAns
                    {
                        QuestionId = model.Question1,
                        AnswerText = model.Answer1,
                        UserId = user.UserId,
                        IsActive = true,
                        CreatedDate = DateTime.UtcNow
                    };
                    _userQuestionAnsService.Insert(quesAnswer);
                    quesAnswer = new UserQuestionAns
                    {
                        QuestionId = model.Question2,
                        AnswerText = model.Answer2,
                        UserId = user.UserId,
                        IsActive = true,
                        CreatedDate = DateTime.UtcNow
                    };
                    _userQuestionAnsService.Insert(quesAnswer);
                }
                await setTokenInactive;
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

        [Route("GetNotificationSettingList")]
        [HttpGet]
        public async Task<HttpResponseMessage> GetNotificationSettingList()
        {
            try
            {
                _response = _settingViewModelService.GetNotificationSettingList();
                if (!_response.IsError)
                    return Request.CreateResponse(HttpStatusCode.OK, _response);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                var errorModel = new CommonResponseModel();
                errorModel.IsError = true;
                errorModel.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = CommonHelper.ExceptionMessage() } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, errorModel);
            }
            return Request.CreateResponse(HttpStatusCode.BadRequest, _response);
        }




        [Route("GetUserNotificationSettingList/{orgId}")]
        [HttpGet]
        public async Task<HttpResponseMessage> GetUserNotificationSettingList(int orgId)
        {
            try
            {
                _response = _settingViewModelService.GetUserNotificationSettingList(orgId);
                if (!_response.IsError)
                    return Request.CreateResponse(HttpStatusCode.OK, _response);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                var errorModel = new CommonResponseModel();
                errorModel.IsError = true;
                errorModel.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = CommonHelper.ExceptionMessage() } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, errorModel);
            }
            return Request.CreateResponse(HttpStatusCode.BadRequest, _response);
        }


        [Route("NotificationSettingUpdate")]
        [HttpPost]
        public async Task<HttpResponseMessage> NotificationSettingUpdate(NotificationSettingUpdateViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            try
            {
                _response = _settingViewModelService.NotificationSettingUpdate(model);
                if (!_response.IsError)
                    return Request.CreateResponse(HttpStatusCode.OK, _response);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                var errorModel = new CommonResponseModel();
                errorModel.IsError = true;
                errorModel.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = CommonHelper.ExceptionMessage() } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, errorModel);
            }
            return Request.CreateResponse(HttpStatusCode.BadRequest, _response);
        }


        [Route("UserDefaultSettingUpdate")]
        [HttpPost]
        public async Task<HttpResponseMessage> UserDefaultSettingUpdate(UserDefaultSettingInputModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            try
            {
                _response = _settingViewModelService.UserDefaultSettingUpdate(model);
                if (!_response.IsError)
                    return Request.CreateResponse(HttpStatusCode.OK, _response);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                var errorModel = new CommonResponseModel();
                errorModel.IsError = true;
                errorModel.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = CommonHelper.ExceptionMessage() } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, errorModel);
            }
            return Request.CreateResponse(HttpStatusCode.BadRequest, _response);
        }

    }
}
