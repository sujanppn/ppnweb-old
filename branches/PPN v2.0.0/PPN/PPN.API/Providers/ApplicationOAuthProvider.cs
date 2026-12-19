using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Security.Claims;
using System.Threading.Tasks;
using System.Web.Configuration;
using System.Web.Script.Serialization;
using CodeFirstStoredProcs;
using Elmah;
using Microsoft.Owin.Security;
using Microsoft.Owin.Security.OAuth;
using PPN.API.Helper;
using PPN.API.ViewModelService;
using PPN.Entities;
using PPN.Entities.Models.User;
using Repository.Pattern.Infrastructure;

namespace PPN.API.Providers
{
    public class ApplicationOAuthProvider : OAuthAuthorizationServerProvider
    {
        private readonly string _publicClientId;
        private readonly Func<CustomUserManager> _userManagerFactory;
        // private PPNContextSp _ppnDbContextSp;

        public ApplicationOAuthProvider(string publicClientId, Func<CustomUserManager> userManagerFactory)
        {
            if (publicClientId == null)
            {
                throw new ArgumentNullException("publicClientId");
            }

            if (userManagerFactory == null)
            {
                throw new ArgumentNullException("userManagerFactory");
            }

            _publicClientId = publicClientId;
            _userManagerFactory = userManagerFactory;
            //  _ppnDbContextSp = new PPNContextSp();
        }

        /// <summary>
        /// Function to check the credentials and grant identity and roles/claims to the user.
        /// </summary>
        public override async Task GrantResourceOwnerCredentials(OAuthGrantResourceOwnerCredentialsContext context)
        {
            using (var userManager = _userManagerFactory())
            {
                var user = await userManager.FindAsync(context.UserName, context.Password);
                if (user == null)
                {
                    using (var ppnContext = new PPNContext())
                    {
                        var defaultUnverifiedPlayerPassword = WebConfigurationManager.AppSettings["DefaultUnverifiedPlayerPassword"];
                        if (string.IsNullOrEmpty(defaultUnverifiedPlayerPassword))
                            defaultUnverifiedPlayerPassword = "123456";

                        var unverifiedPlayer = ppnContext.UnverifiedPlayer.FirstOrDefault(x =>
                            x.UserName == context.UserName && x.IsVerified == false && context.Password == defaultUnverifiedPlayerPassword);
                        if (unverifiedPlayer != null)
                        {
                            var json = new JavaScriptSerializer().Serialize(unverifiedPlayer);
                            context.SetError("UnverifiedPlayer", json);
                            //context.AdditionalResponseParameters.Add("UserId", userInfo.UserId);
                            // context.SetError("UserName", context.UserName);
                            // context.SetError("FirstName", unverifiedPlayer.FirstName);
                            return;
                            //var oAuthIdentity = await userManager.CreateIdentityAsync(user, context.Options.AuthenticationType);
                            //oAuthIdentity.AddClaim(new Claim(ClaimTypes.Role, user.EditionCategory.EditionCategoryName));
                            //oAuthIdentity.AddClaim(new Claim(ClaimTypes.NameIdentifier, user.UserId.ToString()));
                            ////var cookiesIdentity = await userManager.CreateIdentityAsync(user,
                            ////    CookieAuthenticationDefaults.AuthenticationType);
                            //var properties = CreateProperties(user.UserName);
                            //var ticket = new AuthenticationTicket(oAuthIdentity, properties);
                            //context.Validated(ticket);
                            //return;

                        }
                    }
                    context.SetError("invalid_grant", "The username or password is incorrect.");
                    return;
                }
                else
                {
                    using (var ppnContext = new PPNContext())
                    {
                        var defaultUnverifiedPlayerPassword = WebConfigurationManager.AppSettings["DefaultUnverifiedPlayerPassword"];
                        if (string.IsNullOrEmpty(defaultUnverifiedPlayerPassword))
                            defaultUnverifiedPlayerPassword = "123456";

                        var psw = context.Password;

                        var unverifiedPlayer = ppnContext.UnverifiedPlayer.FirstOrDefault(x =>
                            x.UserName == context.UserName && x.IsVerified == false && context.Password == defaultUnverifiedPlayerPassword);
                        if (unverifiedPlayer != null)
                        {
                            var json = new JavaScriptSerializer().Serialize(unverifiedPlayer);
                            context.SetError("UnverifiedPlayer", json);
                            return;
                        }
                    }
                }
                var maxDate = DateTime.UtcNow.AddMonths(-1);
                if (!user.EmailVerified && user.CreatedDate <= maxDate)
                {
                    context.SetError("not_verified", "The email is not verified yet. Please check your email.");
                    return;
                }
                if (user.PreventLogin)
                {
                    string note = user.PreventLoginNote ?? "Sorry, your account is suspended. Please contact PPN Sports for more information.";
                    context.SetError("prevented", note);
                    return;
                }
                context.OwinContext.Set("as:UserId", user.UserId);
                //Update Last Login date
                try
                {
                    var p = new SqlParameter[1];
                    p[0] = new SqlParameter("@UserId", user.UserId);
                    var sb = new StoredProc("[sp.LastLoginUpdate]");
                    using (var ppnContext = new PPNContext())
                    {
                        ppnContext.ExecSp(sb, p);
                    }
                }
                catch (Exception)
                {
                    // ignored
                }
                var oAuthIdentity = await userManager.CreateIdentityAsync(user, context.Options.AuthenticationType);
                oAuthIdentity.AddClaim(new Claim(ClaimTypes.Role, user.EditionCategory.EditionCategoryName));
                oAuthIdentity.AddClaim(new Claim(ClaimTypes.NameIdentifier, user.UserId.ToString()));
                //var cookiesIdentity = await userManager.CreateIdentityAsync(user,
                //    CookieAuthenticationDefaults.AuthenticationType);
                var properties = CreateProperties(user.UserName);
                var ticket = new AuthenticationTicket(oAuthIdentity, properties);
                context.Validated(ticket);

                // context.Request.Context.Authentication.SignIn(cookiesIdentity);
            }
        }

        public override Task TokenEndpoint(OAuthTokenEndpointContext context)
        {
            foreach (KeyValuePair<string, string> property in context.Properties.Dictionary)
            {
                if (property.Key == ".issued" || property.Key == ".expires")
                {
                    context.AdditionalResponseParameters.Add(property.Key, DateTime.Parse(property.Value).ToUniversalTime().ToString("s"));
                }
                else
                {
                    context.AdditionalResponseParameters.Add(property.Key, property.Value);
                }
            }

            var userId = context.Identity.Name;
            using (var ppnContext = new PPNContext())
            {
                var userInfo = ppnContext.UserInfo.FirstOrDefault(x => x.UserEmail == userId || x.UserName == userId && x.DeletedDate == null);
                try
                {
                    var joinEventGuid = context.OwinContext.Get<string>("as:joinEventGuid");

                    if (!string.IsNullOrEmpty(joinEventGuid))
                    {
                        var p = new SqlParameter[3];
                        p[0] = new SqlParameter("@UserEmail", userInfo.UserEmail);
                        p[1] = new SqlParameter("@EventGUID", joinEventGuid);
                        p[2] = new SqlParameter("@EventId", null);
                        var sb = new StoredProc("[sp.PublicEventEmailInvitation.Update]");
                        ppnContext.ExecSp(sb, p);
                    }
                }
                catch (Exception ex)
                {
                }

                context.AdditionalResponseParameters.Add("UserId", userInfo.UserId);
                context.AdditionalResponseParameters.Add("FirstName", userInfo.FirstName);
                context.AdditionalResponseParameters.Add("LastName", userInfo.LastName);
                var editionCategory = ppnContext.EditionCategory.FirstOrDefault(x => x.EditionCategoryId == userInfo.EditionCategoryId && x.DeletedDate == null);
                context.AdditionalResponseParameters.Add("UserType", editionCategory.EditionCategoryName);

                var userProfile = ppnContext.UserProfile.FirstOrDefault(x => x.UserId == userInfo.UserId && x.DeletedDate == null);
                var isProfileFilled = userProfile != null;
                context.AdditionalResponseParameters.Add("IsProfileFilled", isProfileFilled);
                context.AdditionalResponseParameters.Add("IsEmailVerified", userInfo.EmailVerified);
                if (!userInfo.EmailVerified)
                {
                    context.AdditionalResponseParameters.Add("AccountCreatedDate", userInfo.CreatedDate);
                    context.AdditionalResponseParameters.Add("UserEmail", userInfo.UserEmail);
                }
                // context.AdditionalResponseParameters.Add("VerificationRemainingDays", userInfo.CreatedDate);
                var isFirstLogin = userInfo.FirstLoggedin ?? false;
                context.AdditionalResponseParameters.Add("IsFirstLogin", isFirstLogin);
                context.AdditionalResponseParameters.Add("ProfileImage", (userProfile != null && !string.IsNullOrEmpty(userProfile.UserProfileImage)) ? WebConfigurationManager.AppSettings["ApiURL"] + userProfile.UserProfileImage : null);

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

                    ppnContext.ExecSp(orgCoachLookupJson, p);
                    context.AdditionalResponseParameters.Add("Roles", p[1].Value.ToString());
                    context.AdditionalResponseParameters.Add("IsSuperUser", p[2].Value);
                }
                else if (editionCategory.ShortName == "PL")
                {
                    try
                    {
                        var orgCoachLookupJson = new StoredProc("[sp.PlayerSportsList.GetJSON]");
                        var p = new SqlParameter[2];
                        p[0] = new SqlParameter("@UserId", userInfo.UserId);
                        p[1] = new SqlParameter("@LookupJSON", SqlDbType.VarChar, 80000) { Direction = ParameterDirection.Output };
                        ppnContext.ExecSp(orgCoachLookupJson, p);
                        context.AdditionalResponseParameters.Add("PlayerSports", p[1].Value.ToString());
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
                        ppnContext.ExecSp(orgCoachLookupJson, p);
                        context.AdditionalResponseParameters.Add("Childs", p[1].Value.ToString());
                    }
                    catch (Exception ex)
                    {
                    }

                }

                try
                {
                    var externalProviders = ppnContext.ExternalLogin.Where(x => x.UserId == userInfo.UserId).Select(x => x.ProviderName).ToArray();
                    context.AdditionalResponseParameters.Add("ExternalProviders", String.Join(",", externalProviders));
                }
                catch (Exception ex)
                {

                }

                //var userLicense = ppnContext.UserLicense.Where(x => x.UserID == userInfo.UserId && x.IsActive && x.DeletedDate == null).OrderByDescending(x => x.CreatedDate).FirstOrDefault();
                //if (userLicense != null)
                //{
                //    var expiryDate = userLicense.ExpireDate ?? DateTime.UtcNow;
                //    var currentDate = DateTime.UtcNow;
                //    var remainingDays = Math.Truncate((expiryDate - currentDate).TotalDays);
                //    if (remainingDays < 0)
                //    {
                //        remainingDays = 0;
                //    }
                //    context.AdditionalResponseParameters.Add("DaysLeft", remainingDays);
                //}
                //else
                //{
                //    context.AdditionalResponseParameters.Add("DaysLeft", 0);
                //}
                return Task.FromResult<object>(null);
            }
        }

        /// <summary>
        /// Function to validate the client id and refresh token.Called first when requesting access token with credentials or refresh token.
        /// </summary>
        public override Task ValidateClientAuthentication(OAuthValidateClientAuthenticationContext context)
        {
            string clientId;
            string clientSecret;

            context.TryGetFormCredentials(out clientId, out clientSecret);
            context.OwinContext.Set("as:client_id", clientId); // set clientId in the owin context so other functions can use it.
            // Get and set device type in OwinContext
            var deviceType = context.Parameters["device_type"];
            context.OwinContext.Set("as:deviceType", deviceType);

            // Get and set event guid if sent and set in OwinContext
            var eventGuid = context.Parameters["joineventguid"];
            context.OwinContext.Set("as:joinEventGuid", eventGuid);

            var ipAddress = context.Request.RemoteIpAddress;
            var grantType = context.Parameters["grant_type"];

            //If grant_type is password, just validate clientId. Credentials will be checked in function GrantResourceOwnerCredentials.
            switch (grantType.ToLower())
            {
                case "password":
                    if (!string.IsNullOrEmpty(clientId))
                    {
                        context.Validated(clientId);
                        return base.ValidateClientAuthentication(context);
                    }
                    // Resource owner password credentials does not provide a client ID.
                    context.Validated();
                    return Task.FromResult<object>(null);
                case "refresh_token":
                    var refreshtoken = context.Parameters["refresh_token"];
                    var hashedToken = EncryptionHelper.GetHash(context.Parameters["refresh_token"]);
                    context.OwinContext.Set("as:hashedToken", hashedToken);
                    AuthRefreshToken authRefreshToken = null;

                    bool refreshTokenElmahLog = ConfigurationManager.AppSettings["RefreshTokenElmahLog"] == "true";
                    try
                    {
                        if (refreshTokenElmahLog)
                        {
                            LogWriter.WriteLogToFile("refresh_token_log.txt", "refresh_token:" + refreshtoken + " hashedToken: " + hashedToken + " " + DateTime.UtcNow);

                        }
                    }
                    catch (Exception)
                    {


                    }

                    try
                    {
                        using (var ppnContext = new PPNContext())
                        {
                            authRefreshToken = ppnContext.AuthRefreshToken.AsQueryable().Where(x => x.DeviceId == clientId && x.DeviceType == deviceType && x.TokenGuid == hashedToken && x.ExpiredDate == null).OrderByDescending(x => x.IssuedDate).FirstOrDefault();
                            //if (authRefreshToken == null && (deviceType == "android"||deviceType=="ios"))
                            //{
                            //    authRefreshToken = ppnContext.AuthRefreshToken.AsQueryable().Where(x => x.DeviceId == clientId && x.DeviceType == deviceType && x.TokenGuid == hashedToken && x.RemoteIp == ipAddress && x.ExpiredDate == null).OrderByDescending(x => x.IssuedDate).FirstOrDefault();
                            //}

                        }
                    }
                    catch (Exception ex)
                    {
                        try
                        {
                            ErrorSignal.FromCurrentContext().Raise(ex);
                        }
                        catch (Exception)
                        {

                            //throw;
                        }
                        // ignored
                    }

                    if (authRefreshToken != null)
                    {
                        context.OwinContext.Set("as:UserId", authRefreshToken.UserId ?? 0);
                        context.Validated(clientId);
                        //Update Last Login date
                        try
                        {
                            var p = new SqlParameter[1];
                            p[0] = new SqlParameter("@UserId", authRefreshToken.UserId ?? 0);
                            var sb = new StoredProc("[sp.LastLoginUpdate]");

                            using (var ppnContext = new PPNContext())
                            {
                                ppnContext.ExecSp(sb, p);
                            }
                            //_ppnDbContextSp.ExecSp(sb, p);
                        }
                        catch (Exception)
                        {
                            // ignored
                        }
                        //context.OwinContext.Set()
                        return base.ValidateClientAuthentication(context);
                    }
                    context.SetError("invalid_token", "token is not valid");
                    context.Rejected();

                    try
                    {
                        //var enableQueuedEmailJob = ConfigurationManager.AppSettings["RefreshTokenElmahLog"];
                        if (refreshTokenElmahLog)
                        {
                            ErrorSignal.FromCurrentContext().Raise(new Exception("refreshtoken:" + refreshtoken + " DeviceId:" + clientId + " DeviceType:" + deviceType + " TokenGuid:" + hashedToken + " CurrentUTCDate:" + DateTime.UtcNow));
                        }


                    }
                    catch (Exception)
                    {

                    }
                    return Task.FromResult<object>(null);

            }

            context.Validated();
            return Task.FromResult<object>(null);
        }

        public override Task ValidateClientRedirectUri(OAuthValidateClientRedirectUriContext context)
        {
            if (context.ClientId == _publicClientId)
            {
                var expectedRootUri = new Uri(context.Request.Uri, "/");

                if (expectedRootUri.AbsoluteUri == context.RedirectUri)
                {
                    context.Validated();
                }
            }

            return Task.FromResult<object>(null);
        }

        public static AuthenticationProperties CreateProperties(string userName)
        {
            IDictionary<string, string> data = new Dictionary<string, string>
            {
                { "userName", userName }
            };
            return new AuthenticationProperties(data);
        }
    }
}