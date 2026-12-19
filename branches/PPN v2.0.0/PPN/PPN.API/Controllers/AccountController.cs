using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Security.Claims;
using System.Threading;
using System.Threading.Tasks;
using System.Web.Configuration;
using System.Web.Http;
using CodeFirstStoredProcs;
using Elmah;
using Microsoft.AspNet.Identity;
using Microsoft.Owin.Security;
using Microsoft.Owin.Security.OAuth;
using Newtonsoft.Json;
using Newtonsoft.Json.Linq;
using PPN.API.Helper;
using PPN.API.Models;
using PPN.API.Results;
using PPN.API.ViewModel;
using PPN.API.ViewModelService;
using PPN.Entities;
using PPN.Entities.Models.Notification;
using PPN.Entities.Models.User;
using PPN.Service.Lookups;
using PPN.Service.Notification;
using PPN.Service.Organization;
using PPN.Service.User;
using Repository.Pattern.Infrastructure;
using Repository.Pattern.UnitOfWork;

namespace PPN.API.Controllers
{
    [RoutePrefix("api/Account")]
    public class AccountController : ApiController
    {
        private readonly IUserInfoService _userInfoService;
        private readonly IUnitOfWorkAsync _unitOfWorkAsync;
        private readonly IMemberTypeService _memberTypeService;
        private readonly IMessageTemplateService _messageTemplateService;
        private readonly IQueuedEmailService _queuedEmailService;
        private readonly IEmailService _emailService;
        private readonly IAuthRefreshTokenService _authRefreshTokenService;
        private readonly IMobileDeviceService _mobileDeviceService;
        private readonly Func<CustomUserManager> _userManagerFactory;
        private PPNContextSp _ppnDbContextSp;
        private readonly IOrganizationService _organizationService;
        private readonly IExternalLoginViewModelService _externalLoginViewModelService;
        private readonly IUnverifiedPlayerService _unverifiedPlayerService;

        public AccountController(
            IUnitOfWorkAsync unitOfWorkAsync,
            IUserInfoService userInfoService, IMemberTypeService memberTypeService, IQueuedEmailService queuedEmailService, IMessageTemplateService messageTemplateService,
            IEmailService emailService, IAuthRefreshTokenService authRefreshTokenService, IMobileDeviceService mobileDeviceService, Func<CustomUserManager> userManagerFactory,
            IExternalLoginViewModelService externalLoginViewModelService, IOrganizationService organizationService, IUnverifiedPlayerService unverifiedPlayerService
            )
        {
            _unitOfWorkAsync = unitOfWorkAsync;
            _userInfoService = userInfoService;
            _memberTypeService = memberTypeService;
            _organizationService = organizationService;
            _queuedEmailService = queuedEmailService;
            _messageTemplateService = messageTemplateService;
            _emailService = emailService;
            UserManager = Startup.UserManagerFactory();
            _authRefreshTokenService = authRefreshTokenService;
            _mobileDeviceService = mobileDeviceService;
            AccessTokenFormat = Startup.OAuthOptions.AccessTokenFormat;
            _userManagerFactory = userManagerFactory;
            _ppnDbContextSp = new PPNContextSp();
            _externalLoginViewModelService = externalLoginViewModelService;
            _unverifiedPlayerService = unverifiedPlayerService;

        }

        public CustomUserManager UserManager { get; private set; }
        public ISecureDataFormat<AuthenticationTicket> AccessTokenFormat { get; private set; }

        [HttpPost]
        [AllowAnonymous]
        [Route("ForgotPassword")]
        public async Task<IHttpActionResult> ForgotPassword(ForgotPasswordModel data)
        {
            if (!UtilityHelpers.RecaptchaValidate(data.RecaptchaResponse))
            {
                return GetErrorResult(IdentityResult.Failed(new string[] { "Failed!!! Invalid Captcha" }));
            }
            if (ModelState.IsValid)
            {
                var user = await UserManager.FindByEmailAsync(data.Email);
                if (user == null)
                {
                    return GetErrorResult(IdentityResult.Failed(new string[] { "Failed!!! Email not found." }));

                    // Don't reveal that the user does not exist or is not confirmed
                }
                if (!(await UserManager.IsEmailConfirmedAsync(user.Id)))
                {
                    _emailService.SendRegisterEmail(user.UserCode, user.FirstName, user.UserEmail);
                    return GetErrorResult(IdentityResult.Failed(new string[] { "A new verification email has been sent. Please active your account using link on email and try resetting password again!" }));
                }
                this.SendForgotPasswordLink(user);
                return Ok();
            }

            // If we got this far, something failed, redisplay form
            return BadRequest(data.Email);
        }

        [HttpPost]
        [AllowAnonymous]
        [Route("ForgotPasswordApp")]
        public async Task<HttpResponseMessage> ForgotPasswordApp(ForgotPasswordModel model)
        {
            var response = new CommonResponseModel() { IsError = true };
            if (new EmailAddressAttribute().IsValid(model.Email))
            {
                var user = await UserManager.FindByEmailAsync(model.Email);
                if (user == null)
                {
                    response.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "ERROR Username or email not found! Please try again." } };
                    return Request.CreateResponse(HttpStatusCode.BadRequest, response);
                }
                if (!(await UserManager.IsEmailConfirmedAsync(user.Id)))
                {
                    _emailService.SendRegisterEmail(user.UserCode, user.FirstName, user.UserEmail);
                    response.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "A new verification email has been sent. Please active your account using link on email and try resetting password again!" } };
                    return Request.CreateResponse(HttpStatusCode.BadRequest, response);

                }
                this.SendForgotPasswordLink(user);
                response.IsError = false;
                response.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "A password reset message was sent to your email address. " } };
                return Request.CreateResponse(HttpStatusCode.OK, response);

            }
            response.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Invalid Username or email not found! Please try again." } };
            return Request.CreateResponse(HttpStatusCode.BadRequest, response);
        }

        public void SendForgotPasswordLink(UserInfo user)
        {
            var forgotPasswordTemplate = _messageTemplateService.GetMessageTemplateByName("ForgotPassword");
            //  var forgotPasswordTemplate = _messageTemplateService.Query(x => x.Name == "ForgotPassword" && x.IsActive).Include(x => x.EmailAccount).Select().FirstOrDefault();
            if (forgotPasswordTemplate == null)
                return;
            var emailAccount = forgotPasswordTemplate.EmailAccount;
            var subject = forgotPasswordTemplate.Subject;
            var body = forgotPasswordTemplate.Body;
            body = body.Replace("%Password%", EncryptionHelper.Decrypt(user.UserPassword));
            body = body.Replace("%User%", user.FirstName + " " + user.LastName);
            body = body.Replace("%WEBURL%", UtilityHelpers.GetAppSettings("WebURL"));
            var queuedEmail = new QueuedEmail
            {
                AttachmentFileName = null,
                AttachmentFilePath = null,
                Bcc = forgotPasswordTemplate.BccEmailAddresses,
                Body = body,
                CC = null,
                CreatedOnUtc = DateTime.UtcNow,
                EmailAccountId = emailAccount.Id,
                From = emailAccount.Email,
                FromName = emailAccount.DisplayName,
                Priority = 10,
                ReplyTo = null,
                ReplyToName = null,
                SentTries = 0,
                Subject = forgotPasswordTemplate.Subject,
                To = user.UserEmail,
                ToName = ""
            };
            _queuedEmailService.InsertQueuedEmail(queuedEmail, user.UserId, null, null, true);
            _unitOfWorkAsync.SaveChanges();
        }

        [HttpPost]
        [AllowAnonymous]
        [Route("ResendEmailConfirmation")]
        public async Task<IHttpActionResult> ResendEmailConfirmation(ForgotPasswordModel data)
        {
            if (!UtilityHelpers.RecaptchaValidate(data.RecaptchaResponse))
            {
                return GetErrorResult(IdentityResult.Failed(new string[] { "Failed!!! Invalid Captcha" }));
            }
            if (ModelState.IsValid)
            {
                var user = await UserManager.FindByEmailAsync(data.Email);
                if (user == null)
                {
                    return GetErrorResult(IdentityResult.Failed(new string[] { "Failed!!! Email not found." }));
                    // Don't reveal that the user does not exist or is not confirmed
                }
                if ((await UserManager.IsEmailConfirmedAsync(user.Id)))
                {
                    return GetErrorResult(IdentityResult.Failed(new string[] { "Your account is already activated." }));
                }
                _emailService.SendRegisterEmail(user.UserCode, user.FirstName, user.UserEmail);
                return Ok();
            }

            // If we got this far, something failed, redisplay form
            return BadRequest(data.Email);
        }

        [HttpGet]
        [Authorize]
        [Route("ResendEmailConfirmation")]
        public async Task<IHttpActionResult> ResendEmailConfirmation()
        {
            var userName = Thread.CurrentPrincipal.Identity.Name;
            var user = await UserManager.FindByNameAsync(userName);
            if (user == null)
            {
                // Don't reveal that the user does not exist or is not confirmed
                return GetErrorResult(IdentityResult.Failed(new string[] { "Failed!!! Email not found." }));
            }
            if ((await UserManager.IsEmailConfirmedAsync(user.Id)))
            {
                return GetErrorResult(IdentityResult.Failed(new string[] { "Your account is already activated." }));
            }
            _emailService.SendRegisterEmail(user.UserCode, user.FirstName, user.UserEmail);
            return Ok();
        }

        [HttpPost]
        [Authorize]
        [Route("ChangePassword")]
        public async Task<IHttpActionResult> ChangePassword(ConfirmChangePasswordModel model)
        {
            if (ModelState.IsValid)
            {
                var userName = Thread.CurrentPrincipal.Identity.Name;
                UserInfo user = await UserManager.FindByNameAsync(userName);

                if (user == null)
                {
                    // Don't reveal that the user does not exist or is not confirmed
                    return GetErrorResult(IdentityResult.Failed(new string[] { "Failed!!! Invalid password combination." }));
                }
                IdentityResult code = await UserManager.ChangePasswordAsync(user.UserId, model.OldPassword, model.NewPassword);
                if (code == IdentityResult.Success)
                    return Ok();
                else
                    return GetErrorResult(IdentityResult.Failed(new string[] { "Current password does not match." }));
            }

            // If we got this far, something failed, redisplay form
            return BadRequest(ModelState);
        }

        [HttpPost]
        [Authorize]
        [Route("ChangePasswordApp")]
        public async Task<HttpResponseMessage> ChangePasswordApp(ConfirmChangePasswordModel model)
        {
            var response = new CommonResponseModel() { IsError = true };

            var userName = Thread.CurrentPrincipal.Identity.Name;
            UserInfo user = await UserManager.FindByNameAsync(userName);

            if (user == null)
            {
                response.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "ERROR Username or email not found! Please try again." } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, response);
            }

            if (model.NewPassword != model.ConfirmPassword)
            {
                response.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "ERROR The new password and confirm password do not match." } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, response);
            }

            if (model.NewPassword == "123456" || model.ConfirmPassword == "123456")
            {
                response.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Default password cannot be used as new password" } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, response);
            }

            IdentityResult code = await UserManager.ChangePasswordAsync(user.UserId, model.OldPassword, model.NewPassword);
            if (code != IdentityResult.Success)
            {
                response.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Current password does not match." } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, response);
            }

            response.IsError = false;
            response.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Password changed successfully." } };
            return Request.CreateResponse(HttpStatusCode.OK, response);

        }

        [HttpPost]
        [Authorize]
        [Route("ChangeEmail")]
        public async Task<HttpResponseMessage> ChangeEmail(ChangeEmailModel model)
        {
            var response = new CommonResponseModel() { IsError = true };
            if (ModelState.IsValid)
            {
                var userName = Thread.CurrentPrincipal.Identity.Name;
                var user = await UserManager.FindByNameAsync(userName);

                if (user == null)
                {
                    response.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Failed!!! Invalid user" } };
                    return Request.CreateResponse(HttpStatusCode.BadRequest, response);
                }

                var result = await UserManager.SetEmailAsync(user, model.Email, model.Password);
                if (result.Succeeded)
                {
                    try
                    {
                        await _authRefreshTokenService.ExpireRefreshToken(user.UserName);
                        _unitOfWorkAsync.SaveChanges();
                    }
                    catch (Exception ex)
                    {
                        ErrorSignal.FromCurrentContext().Raise(ex);
                        ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(model)));
                    }
                    _emailService.SendRegisterEmail(user.UserCode, user.FirstName, user.UserEmail);
                    response.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Please check your Inbox and verify your new email." } };
                    response.IsError = false;
                    return Request.CreateResponse(HttpStatusCode.OK, response);
                }
                else
                {
                    response.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = result.Errors.FirstOrDefault() } };
                    return Request.CreateResponse(HttpStatusCode.BadRequest, response);
                }
            }
            response.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Invalid request." } };
            return Request.CreateResponse(HttpStatusCode.BadRequest, response);
        }

        [HttpPost]
        [Authorize]
        [Route("ChangePlayerEmailByOrgAdmin")]
        public async Task<HttpResponseMessage> ChangePlayerEmailByOrgAdmin(ChangePlayerEmailByOrgAdminModel model)
        {
            var response = new CommonResponseModel() { IsError = true };
            if (ModelState.IsValid)
            {
                var user = await UserManager.FindByIdAsync(model.PlayerUserId.ToString());

                if (user == null)
                {
                    response.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Failed!!! Invalid user" } };
                    return Request.CreateResponse(HttpStatusCode.BadRequest, response);
                }

                var result = await UserManager.SetEmailAsync(user, model.Email, "", true);
                if (result.Succeeded)
                {
                    try
                    {
                        await _authRefreshTokenService.ExpireRefreshToken(user.UserName);
                        _unitOfWorkAsync.SaveChanges();
                    }
                    catch (Exception ex)
                    {
                        ErrorSignal.FromCurrentContext().Raise(ex);
                        ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(model)));
                    }
                    _emailService.SendRegisterEmail(user.UserCode, user.FirstName, user.UserEmail);
                    response.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "A verification email has been sent to new email." } };
                    response.IsError = false;
                    return Request.CreateResponse(HttpStatusCode.OK, response);
                }
                else
                {
                    response.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = result.Errors.FirstOrDefault() } };
                    return Request.CreateResponse(HttpStatusCode.BadRequest, response);
                }
            }
            response.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Invalid Email! Please check and try again!" } };
            return Request.CreateResponse(HttpStatusCode.BadRequest, response);
        }

        [HttpGet]
        [Route("GetCurrentUserEmail")]
        public async Task<HttpResponseMessage> GetCurrentUserEmail()
        {
            var response = new CommonResponseModel() { IsError = true };
            var userName = Thread.CurrentPrincipal.Identity.Name;
            var user = await UserManager.FindByNameAsync(userName);

            if (user != null)
            {
                response.Data = user.UserEmail;
                return Request.CreateResponse(HttpStatusCode.OK, response);
            }
            response.Data = "";
            return Request.CreateResponse(HttpStatusCode.Unauthorized, response);


        }

        [HttpPost]
        [Authorize]
        [Route("ChangeUserName")]
        public async Task<HttpResponseMessage> ChangeUserName(ChangeUserNameModel model)
        {
            var response = new CommonResponseModel() { IsError = true };
            if (ModelState.IsValid)
            {
                var userName = Thread.CurrentPrincipal.Identity.Name;
                var user = await UserManager.FindByNameAsync(userName);

                if (user == null)
                {
                    response.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Failed!!! Invalid user" } };
                    return Request.CreateResponse(HttpStatusCode.BadRequest, response);
                }

                var unverifiedPlayer = _unverifiedPlayerService.Query(x => x.UserName == model.NewUserName).Select().Any();
                if (unverifiedPlayer)
                {
                    response.Message.Add(new KeyValue { Key = "UserName", Value = "User Name already exists" });
                    return Request.CreateResponse(HttpStatusCode.BadRequest, response);
                }


                var result = UserManager.SetUserName(user, model.NewUserName, model.Password);
                if (result.Succeeded)
                {



                    await _authRefreshTokenService.ExpireRefreshToken(user.UserName);
                    await _unitOfWorkAsync.SaveChangesAsync();
                    response.IsError = false;
                    return Request.CreateResponse(HttpStatusCode.OK, response);
                }
                if (result.Errors.Count() > 0)
                {
                    var errlist = new List<KeyValue>();
                    foreach (var item in result.Errors)
                    {
                        errlist.Add(new KeyValue() { Key = "", Value = item });
                    }
                    response.Message = errlist;
                    return Request.CreateResponse(HttpStatusCode.BadRequest, response);
                }
                response.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Invalid Password! Please try again." } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, response);
            }

            var list = new List<KeyValue>();

            var allErrors = ModelState.Values.SelectMany(v => v.Errors);
            foreach (var item in allErrors)
            {
                list.Add(new KeyValue() { Key = "", Value = item.ErrorMessage });
            }
            response.Message = list;
            // response.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Invalid request." } };
            return Request.CreateResponse(HttpStatusCode.BadRequest, response);
        }

        [HttpPost]
        [Authorize]
        [Route("Logout")]
        public async Task<HttpResponseMessage> LogOut(LogOutModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var userName = Thread.CurrentPrincipal.Identity.Name;
            var user = await UserManager.FindByNameAsync(userName);
            const bool success = true;

            //  ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(model)));


            if (ConfigurationManager.AppSettings["LogOutDeactivateDevice"] == "true")
            {
                if (model.LogOutFromAllDevices == true)
                {
                    await _authRefreshTokenService.ExpireRefreshToken(userName);
                    _mobileDeviceService.DeactivateAllMobileDevice(user.UserId);
                }
                else
                {
                    if (!string.IsNullOrEmpty(model.ClientId) && model.ClientId.Length > 1)
                    {
                        _mobileDeviceService.DeactivateMobileDevice(model.ClientId);
                        await _authRefreshTokenService.ExpireRefreshToken(model.ClientId, userName);
                    }
                }
                _unitOfWorkAsync.SaveChanges();
            }
            if (success)
            {
                var data = new CommonResponseModel { IsError = false };
                return Request.CreateResponse(HttpStatusCode.OK, data);
            }
            else
            {
                var data = new CommonResponseModel { IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
        }


        // POST: /Account/Login
        //[OverrideAuthentication]
        [HostAuthentication(DefaultAuthenticationTypes.ExternalCookie)]
        [HttpPost]
        [AllowAnonymous]
        [Route("Login")]
        public async Task<IHttpActionResult> Login(LoginModel model)
        {
            if (ModelState.IsValid)
            {
                var user = await UserManager.FindAsync(model.Email, model.Password);
                if (user != null)
                {
                    await SignInAsync(user, true);

                    return Ok(user);
                }
                else
                {
                    ModelState.AddModelError("", "Invalid username or password.");
                }
            }

            // If we got this far, something failed, redisplay form
            return BadRequest(ModelState);
        }

        private IAuthenticationManager AuthenticationManager
        {
            get { return Request.GetOwinContext().Authentication; }
        }

        private async Task SignInAsync(UserInfo user, bool isPersistent)
        {
            AuthenticationManager.SignOut(DefaultAuthenticationTypes.ApplicationCookie);
            //Open Question- Hear it create claimIdentity. But we nothing add as such Claims but just User object.
            //public virtual Task<ClaimsIdentity> CreateIdentityAsync(TUser user, string authenticationType);
            var identity = await UserManager.CreateIdentityAsync(user, DefaultAuthenticationTypes.ApplicationCookie);
            //var identity = await UserManager1.CreateAsync(user);//, DefaultAuthenticationTypes.ApplicationCookie);

            AuthenticationManager.SignIn(new AuthenticationProperties() { IsPersistent = isPersistent }, identity);
        }

        [HttpGet]
        [Route("GetUserType/{id}")]
        public IHttpActionResult GetUserType(string id)
        {
            var userId = _userInfoService.Query(x => x.UserEmail == id && x.DeletedDate == null).Select(x => x.UserId).FirstOrDefault();
            var memberTypeId = _userInfoService.Query(x => x.UserId == userId).Select(x => x.EditionCategoryId).FirstOrDefault();
            var memberTypeValue = _memberTypeService.Query(x => x.MemberTypeId == memberTypeId).Select(x => x.MemberTypeName).FirstOrDefault();
            return Ok(memberTypeValue);
        }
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

        #region ExternalLogin

        private async Task<ParsedExternalAccessToken> VerifyExternalAccessToken(string provider, string accessToken)
        {
            ParsedExternalAccessToken parsedToken = null;

            var verifyTokenEndPoint = "";

            if (provider == "Facebook")
            {
                //You can get it from here: https://developers.facebook.com/tools/accesstoken/
                //More about debug_tokn here: http://stackoverflow.com/questions/16641083/how-does-one-get-the-app-access-token-for-debug-token-inspection-on-facebook

                var appToken = "2026603641001435|m_TuT0WV6B_1ANAEXzzg_KIqNrE";
                verifyTokenEndPoint = string.Format("https://graph.facebook.com/debug_token?input_token={0}&access_token={1}", accessToken, appToken);
            }
            else if (provider == "Google")
            {
                verifyTokenEndPoint = string.Format("https://www.googleapis.com/oauth2/v1/tokeninfo?access_token={0}", accessToken);
            }
            else
            {
                return null;
            }

            var client = new HttpClient();
            var uri = new Uri(verifyTokenEndPoint);
            var response = await client.GetAsync(uri);

            if (response.IsSuccessStatusCode)
            {
                var content = await response.Content.ReadAsStringAsync();

                dynamic jObj = (JObject)JsonConvert.DeserializeObject(content);

                parsedToken = new ParsedExternalAccessToken();

                if (provider == "Facebook")
                {
                    parsedToken.user_id = jObj["data"]["user_id"];
                    parsedToken.app_id = jObj["data"]["app_id"];

                    if (!string.Equals(Startup.facebookAuthOptions.AppId, parsedToken.app_id, StringComparison.OrdinalIgnoreCase))
                    {
                        return null;
                    }
                }
                else if (provider == "Google")
                {
                    parsedToken.user_id = jObj["user_id"];
                    parsedToken.app_id = jObj["audience"];

                    if (!string.Equals(Startup.googleAuthOptions.ClientId, parsedToken.app_id, StringComparison.OrdinalIgnoreCase))
                    {
                        return null;
                    }

                }

            }

            return parsedToken;
        }

        private JObject GenerateLocalAccessTokenResponse(UserInfo user)
        {

            var tokenExpiration = TimeSpan.FromDays(1);

            ClaimsIdentity identity = new ClaimsIdentity(OAuthDefaults.AuthenticationType);
            identity.AddClaim(new Claim(ClaimTypes.Name, user.UserName));
            identity.AddClaim(new Claim(ClaimTypes.Role, user.EditionCategory.EditionCategoryName));
            identity.AddClaim(new Claim(ClaimTypes.NameIdentifier, user.UserId.ToString()));

            var props = new AuthenticationProperties()
            {
                IssuedUtc = DateTime.UtcNow,
                ExpiresUtc = DateTime.UtcNow.Add(tokenExpiration)
            };
            props.Dictionary.Add("userName", user.UserName);

            var ticket = new AuthenticationTicket(identity, props);
            var accessToken = AccessTokenFormat.Protect(ticket);

            JObject tokenResponse = new JObject(
                                        new JProperty("userName", user.UserName),
                                        new JProperty("access_token", accessToken),
                                        new JProperty("token_type", "bearer"),
                                        new JProperty("expires_in", tokenExpiration.TotalSeconds.ToString()),
                                        new JProperty(".issued", ticket.Properties.IssuedUtc.ToString()),
                                        new JProperty(".expires", ticket.Properties.ExpiresUtc.ToString())
                                    );


            //user data

            using (var ppnContext = new PPNContext())
            {
                var userInfo = ppnContext.UserInfo.FirstOrDefault(x => x.UserEmail == user.UserName || x.UserName == user.UserName && x.DeletedDate == null);


                tokenResponse.Add(new JProperty("UserId", userInfo.UserId));
                tokenResponse.Add(new JProperty("FirstName", userInfo.FirstName));
                tokenResponse.Add(new JProperty("LastName", userInfo.LastName));
                var editionCategory = ppnContext.EditionCategory.FirstOrDefault(x => x.EditionCategoryId == userInfo.EditionCategoryId && x.DeletedDate == null);
                tokenResponse.Add(new JProperty("UserType", editionCategory.EditionCategoryName));

                var userProfile = ppnContext.UserProfile.FirstOrDefault(x => x.UserId == userInfo.UserId && x.DeletedDate == null);
                var isProfileFilled = userProfile != null;
                tokenResponse.Add(new JProperty("IsProfileFilled", isProfileFilled));
                tokenResponse.Add(new JProperty("IsEmailVerified", userInfo.EmailVerified));
                if (!userInfo.EmailVerified)
                {
                    tokenResponse.Add(new JProperty("AccountCreatedDate", userInfo.CreatedDate));
                    tokenResponse.Add(new JProperty("UserEmail", userInfo.UserEmail));
                }
                // context.AdditionalResponseParameters.Add("VerificationRemainingDays", userInfo.CreatedDate);
                var isFirstLogin = userInfo.FirstLoggedin ?? false;
                tokenResponse.Add(new JProperty("IsFirstLogin", isFirstLogin));
                tokenResponse.Add(new JProperty("ProfileImage", (userProfile != null && !string.IsNullOrEmpty(userProfile.UserProfileImage)) ? WebConfigurationManager.AppSettings["ApiURL"] + userProfile.UserProfileImage : null));

                using (var userManager = _userManagerFactory())
                {
                    if (userManager.IsFirstLogin(userInfo))
                    {
                        userManager.HasFirstLoggedIn(userInfo);
                        ppnContext.UserInfo.Attach(userInfo);
                        userInfo.ObjectState = ObjectState.Modified;
                        ppnContext.SaveChanges();
                    }
                }
                if (editionCategory.ShortName == "CO")
                {
                    var orgCoachLookupJson = new StoredProc("[sp.CoachRoleList.GetJSON]");
                    var p = new SqlParameter[3];
                    p[0] = new SqlParameter("@UserId", userInfo.UserId);
                    p[1] = new SqlParameter("@LookupJSON", SqlDbType.VarChar, 80000) { Direction = ParameterDirection.Output };
                    p[2] = new SqlParameter("@IsSuperUser", SqlDbType.Bit) { Direction = ParameterDirection.Output };

                    _ppnDbContextSp.ExecSp(orgCoachLookupJson, p);
                    tokenResponse.Add(new JProperty("Roles", p[1].Value.ToString()));
                    tokenResponse.Add(new JProperty("IsSuperUser", p[2].Value));
                }
                else if (editionCategory.ShortName == "PL")
                {
                    try
                    {
                        var orgCoachLookupJson = new StoredProc("[sp.PlayerSportsList.GetJSON]");
                        var p = new SqlParameter[2];
                        p[0] = new SqlParameter("@UserId", userInfo.UserId);
                        p[1] = new SqlParameter("@LookupJSON", SqlDbType.VarChar, 80000) { Direction = ParameterDirection.Output };
                        _ppnDbContextSp.ExecSp(orgCoachLookupJson, p);
                        tokenResponse.Add(new JProperty("PlayerSports", p[1].Value.ToString()));
                    }
                    catch (Exception ex)
                    {
                    }
                }
                else if (editionCategory.ShortName == "PR")
                {

                    try
                    {
                        var orgCoachLookupJson = new StoredProc("[sp.Parent.PlayersGetJson]");
                        var p = new SqlParameter[2];
                        p[0] = new SqlParameter("@ParentUserId", userInfo.UserId);
                        p[1] = new SqlParameter("@LookupJSON", SqlDbType.VarChar, 80000) { Direction = ParameterDirection.Output };
                        _ppnDbContextSp.ExecSp(orgCoachLookupJson, p);
                        tokenResponse.Add(new JProperty("Childs", p[1].Value.ToString()));
                    }
                    catch (Exception ex)
                    {
                    }

                }

                try
                {
                    var externalProviders = ppnContext.ExternalLogin.Where(x => x.UserId == userInfo.UserId).Select(x => x.ProviderName).ToArray();
                    tokenResponse.Add(new JProperty("ExternalProviders", String.Join(",", externalProviders)));
                }
                catch (Exception ex)
                {

                }
            }

            return tokenResponse;
        }

        [OverrideAuthentication]
        [HostAuthentication(DefaultAuthenticationTypes.ExternalCookie)]
        [AllowAnonymous]
        [Route("ExternalLogin", Name = "ExternalLogin")]
        public async Task<IHttpActionResult> GetExternalLogin(string provider, string error = null)
        {
            string redirectUri = string.Empty;

            if (error != null)
            {
                return BadRequest(Uri.EscapeDataString(error));
            }

            if (!User.Identity.IsAuthenticated)
            {
                return new ChallengeResult(provider, this);
            }

            var redirectUriValidationResult = _externalLoginViewModelService.ValidateClientAndRedirectUri(this.Request, ref redirectUri);

            if (!string.IsNullOrWhiteSpace(redirectUriValidationResult))
            {
                return BadRequest(redirectUriValidationResult);
            }

            var externalLogin = _externalLoginViewModelService.FromIdentity(User.Identity as ClaimsIdentity);

            if (externalLogin == null)
            {
                return InternalServerError();
            }

            if (externalLogin.LoginProvider != provider)
            {
                AuthenticationManager.SignOut(DefaultAuthenticationTypes.ExternalCookie);
                return new ChallengeResult(provider, this);
            }
            UserInfo user = null;
            try
            {
                var connectCase = CommonHelper.GetQueryString(Request, "connect_case");
                var isValidCase = (connectCase != "connect" || connectCase != "register");
                if (isValidCase)
                {
                    user = await UserManager.FindExternalAsync(new UserLoginInfo(externalLogin.LoginProvider, externalLogin.ProviderKey));
                }
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
            }

            bool hasRegistered = user != null;

            redirectUri = string.Format("{0}#external_access_token={1}&provider={2}&haslocalaccount={3}&external_email={4}&external_identifier={5}",
                                            redirectUri,
                                            externalLogin.ExternalAccessToken,
                                            externalLogin.LoginProvider,
                                            hasRegistered.ToString(),
                                            externalLogin.Email,
                                            externalLogin.ProviderKey);

            return Redirect(redirectUri);

        }

        [AllowAnonymous]
        [HttpPost]
        [Route("ObtainLocalAccessToken")]
        public async Task<IHttpActionResult> ObtainLocalAccessToken(LocalAccessTokenInputModel input)
        {
            string provider = input.Provider;
            string externalAccessToken = input.ExternalAccessToken;
            string email = input.Email;

            if (string.IsNullOrWhiteSpace(provider) || string.IsNullOrWhiteSpace(externalAccessToken))
            {
                return BadRequest("Provider or external access token is not sent");
            }

            var verifiedAccessToken = await VerifyExternalAccessToken(provider, externalAccessToken);
            if (verifiedAccessToken == null)
            {
                return BadRequest("Invalid Provider or External Access Token");
            }

            var user = await UserManager.FindAsync(new UserLoginInfo(provider, verifiedAccessToken.user_id));

            bool hasRegistered = user != null;

            if (!hasRegistered)
            {
                return BadRequest("External user is not registered");
            }

            //generate access token response
            var accessTokenResponse = GenerateLocalAccessTokenResponse(user);
            return Ok(accessTokenResponse);

        }

        [Authorize]
        [HttpPost]
        [Route("ConnectExternalLogin")]
        public async Task<HttpResponseMessage> ConnectExternalLogin(ExternalLoginUpdate_InputViewModel model)
        {
            if (!ModelState.IsValid || model == null)
                return Request.CreateResponse(HttpStatusCode.BadRequest, ModelState);

            var response = _externalLoginViewModelService.UpdateExternalLogin(model);

            if (response.IsError == true)
            {
                return Request.CreateResponse(HttpStatusCode.BadRequest, response);
            }

            return Request.CreateResponse(HttpStatusCode.OK, response);

        }

        #endregion

        [Authorize]
        [HttpPost]
        [Route("RemoveSubscriptionsUsingEmail")]
        public async Task<HttpResponseMessage> RemoveSubscriptionsUsingEmail(string userEmail)
        {
            if (string.IsNullOrEmpty(userEmail))
                return null;

            CommonResponseModel response = new CommonResponseModel();

            userEmail = userEmail.Replace(" ", string.Empty);
            string msgType = string.Empty, msgText = string.Empty;
            _organizationService.RemoveSubscriptionsUsingEmail(userEmail, ref msgType, ref msgText);
            response.Data = msgText;
            if (msgType != "OK")
            {
                return Request.CreateResponse(HttpStatusCode.BadRequest, response);
            }
            response.Data = msgText;
            return Request.CreateResponse(HttpStatusCode.OK, response);
        }
    }

}
