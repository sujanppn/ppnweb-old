using System.Web.Http;
using System.Web.Http.ExceptionHandling;
using Microsoft.Owin.Security.OAuth;
using Newtonsoft.Json;
using PPN.API.ExceptionHandling;
using WebApi.OutputCache.Core.Cache;
using WebApi.OutputCache.V2;

namespace PPN.API
{
    public static class WebApiConfig
    {
        public static void Register(HttpConfiguration config)
        {
            var json = config.Formatters.JsonFormatter;
            json.SerializerSettings.PreserveReferencesHandling = PreserveReferencesHandling.None;
            config.Formatters.Remove(config.Formatters.XmlFormatter);
            json.SerializerSettings.DateFormatString = Helper.UtilityHelpers.GetAppSettings("CustomDateFormat") ?? "yyyy-MM-dd'T'HH:mm:ss.fffZ";
            
            config.SuppressDefaultHostAuthentication();
            config.Filters.Add(new HostAuthenticationFilter(OAuthDefaults.AuthenticationType));
            // Web API configuration and services
            // Web API routes
            config.MapHttpAttributeRoutes();

            config.Routes.MapHttpRoute("DefaultApi", "api/{controller}/{id}", new { id = RouteParameter.Optional });
            
            config.Services.Add(typeof(IExceptionLogger), new ElmahExceptionLogger());
            config.Services.Replace(typeof(IExceptionHandler), new GenericExceptionHandler());

           // config.CacheOutputConfiguration().RegisterCacheOutputProvider(() => new MemoryCacheDefault());

            GlobalConfiguration.Configuration.CacheOutputConfiguration().RegisterCacheOutputProvider(() => new MemoryCacheDefault());
            GlobalConfiguration.Configuration.CacheOutputConfiguration().RegisterDefaultCacheKeyGeneratorProvider(() => new DefaultCacheKeyGenerator());
        }
    }
}
