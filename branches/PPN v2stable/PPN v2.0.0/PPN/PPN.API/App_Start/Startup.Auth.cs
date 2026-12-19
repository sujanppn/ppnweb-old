using System;
using System.Configuration;
using Microsoft.AspNet.Identity;
using Microsoft.Owin;
using Microsoft.Owin.Cors;
using Microsoft.Owin.Security.Cookies;
using Microsoft.Owin.Security.OAuth;
using Owin;
using PPN.API.Providers;
using PPN.API.ViewModelService;
using PPN.Entities.Models.User;
using PPN.Entities;
using Microsoft.AspNet.SignalR;
using System.Threading.Tasks;
using Microsoft.Owin.Security.Facebook;
using Microsoft.Owin.Security.Google;
using PPN.API.Helper;

namespace PPN.API
{
    public class QueryStringOAuthBearerProvider : OAuthBearerAuthenticationProvider
    {
        public override Task RequestToken(OAuthRequestTokenContext context)
        {
            var value = context.Request.Query.Get("access_token");

            if (!string.IsNullOrEmpty(value))
            {
                context.Token = value;
            }

            return Task.FromResult<object>(null);
        }
    }

    public partial class Startup
    {
        public static OAuthAuthorizationServerOptions OAuthOptions { get; private set; }
        public static Func<CustomUserManager> UserManagerFactory { get; set; }
        //public static CustomUserManager UserManager; // To do: Use UserManager instead of UserManagerFactory
        public static string PublicClientId { get; private set; }

        public static OAuthBearerAuthenticationOptions OAuthBearerOptions { get; private set; }
        public static GoogleOAuth2AuthenticationOptions googleAuthOptions { get; private set; }
        public static FacebookAuthenticationOptions facebookAuthOptions { get; private set; }

        static Startup()
        {
            PublicClientId = "selfClient";
            UserManagerFactory = () => new CustomUserManager(new UserInfoStore<UserInfo>(new PPNContext()));

            //UserManager = new CustomUserManager(new UserInfoStore<UserInfo>(new PPNContext())); 
            double accessTokenExpireTime = Convert.ToDouble(ConfigurationManager.AppSettings["AccessTokenExpireTime"]);
            OAuthOptions = new OAuthAuthorizationServerOptions
            {
                TokenEndpointPath = new PathString("/Token"),
                Provider = new ApplicationOAuthProvider(PublicClientId, UserManagerFactory), // () => UserManager
                AuthorizeEndpointPath = new PathString("/Account/ExternalLogin"),
                AccessTokenExpireTimeSpan = TimeSpan.FromMinutes(accessTokenExpireTime),
                AllowInsecureHttp = true,
                RefreshTokenProvider = new RefreshTokenProvider()
            };
        }

        public void ConfigureAuth(IAppBuilder app)
        {

            // Enable the application to use a cookie to store information for the signed in user
            // and to use a cookie to temporarily store information about a user logging in with a third party login provider
            app.UseCors(CorsOptions.AllowAll);
            app.UseCookieAuthentication(new CookieAuthenticationOptions
            {
                AuthenticationType = DefaultAuthenticationTypes.ExternalBearer,
                LoginPath = new PathString("/api/Account/Login")
            });
            app.UseCookieAuthentication(new CookieAuthenticationOptions
            {
                AuthenticationType = DefaultAuthenticationTypes.ApplicationCookie,
                LoginPath = new PathString("/Home/Login")
            });

            //use a cookie to temporarily store information about a user logging in with a third party login provider
            app.UseExternalSignInCookie(DefaultAuthenticationTypes.ExternalCookie);
            OAuthBearerOptions = new OAuthBearerAuthenticationOptions();

          //  app.CacheOutputConfiguration().RegisterCacheOutputProvider(() => new MemoryCacheDefault());

            //Configure Google External Login
            //googleAuthOptions = new GoogleOAuth2AuthenticationOptions()
            //{
            //    ClientId = ConfigurationManager.AppSettings["GoogleClientId"],
            //    ClientSecret = ConfigurationManager.AppSettings["GoogleClientSecret"],
            //    Provider = new GoogleAuthProvider()
            //};
            //googleAuthOptions.Scope.Add("email");
            //app.UseGoogleAuthentication(googleAuthOptions);

            //Configure Facebook External Login
            facebookAuthOptions = new FacebookAuthenticationOptions()
            {
                AppId = ConfigurationManager.AppSettings["FacebookAppId"],
                AppSecret = ConfigurationManager.AppSettings["FacebookAppSecret"],
                Provider = new FacebookAuthProvider()
            };
            // Set requested scope
            facebookAuthOptions.Scope.Add("email");
            facebookAuthOptions.Scope.Add("public_profile");

            //// Set requested fields
            facebookAuthOptions.Fields.Add("email");

            foreach (var item in FacebookEnums.Claims)
            {
                facebookAuthOptions.Fields.Add(item.Value);
            }
            
            app.UseFacebookAuthentication(facebookAuthOptions);
            
            // Enable the application to use bearer tokens to authenticate users
            app.UseOAuthBearerTokens(OAuthOptions);
            app.MapSignalR();

            //SignalR hub Auth
            app.Map("/signalr", map =>
            {
                map.UseCors(CorsOptions.AllowAll);

                map.UseOAuthBearerAuthentication(new OAuthBearerAuthenticationOptions()
                {
                    Provider = new QueryStringOAuthBearerProvider()
                });

                var hubConfiguration = new HubConfiguration
                {
                    Resolver = GlobalHost.DependencyResolver,
                };
                map.RunSignalR(hubConfiguration);
            });

            //var provider = new DpapiDataProtectionProvider("PPN");
            //var userManager = new CustomUserManager();
            //UserManagerFactory().UserTokenProvider = new CustomUserTokenProvider();
            //UserManagerFactory().UserTokenProvider = new DataProtectorTokenProvider<UserInfo, string>(provider.Create("UserToken")) as IUserTokenProvider<UserInfo, string>;
            // Uncomment the following lines to enable logging in with third party login providers
            //app.UseMicrosoftAccountAuthentication(
            //    clientId: "",
            //    clientSecret: "");

            //app.UseTwitterAuthentication(
            //    consumerKey: "",
            //    consumerSecret: "");

        }
    }
}