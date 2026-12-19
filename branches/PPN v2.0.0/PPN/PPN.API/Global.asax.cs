using System;
using System.Web;
using System.Web.Http;
using System.Web.Mvc;
using System.Web.Optimization;
using System.Web.Routing;
using AutoMapper;
using Newtonsoft.Json;
using PPN.API.Helper;
using PPN.API.Models.Organization;
using PPN.Entities.Models.Organization;

namespace PPN.API
{
    public class WebApiApplication : HttpApplication
    {
        protected void Application_Start()
        {

            //  Database.SetInitializer<SiteDataContext>(null);
            AreaRegistration.RegisterAllAreas();
            GlobalConfiguration.Configure(WebApiConfig.Register);
            GlobalConfiguration.Configure(ODataConfig.Register);
            FilterConfig.RegisterGlobalFilters(GlobalFilters.Filters);

         //   GlobalConfiguration.CacheOutputConfiguration().RegisterCacheOutputProvider(() => new MemoryCacheDefault());
            MapperMap();
            RouteConfig.RegisterRoutes(RouteTable.Routes);
            BundleConfig.RegisterBundles(BundleTable.Bundles);
            GlobalConfiguration.Configuration.Formatters.JsonFormatter.SerializerSettings.DateTimeZoneHandling = DateTimeZoneHandling.Utc;           

          
        }
        void Application_BeginRequest(object sender, EventArgs e)
        {
            if (ReferenceEquals(null, HttpContext.Current.Request.Headers["Authorization"]))
            {
                try
                {
                    var token = HttpContext.Current.Request.Params["access_token"];
                    if (!String.IsNullOrEmpty(token))
                    {
                        HttpContext.Current.Request.Headers.Add("Authorization", "Bearer " + token);
                    }

                }
                catch (Exception ex)
                {
                    
                   
                }
               
            }
        }

        public static void MapperMap()
        {
            Mapper.CreateMap<OrgSeason, OrgSeasonModel>().IgnoreAllNonExisting();
            Mapper.CreateMap<OrgSeasonModel, OrgSeason>()
                .ForMember(d => d.CreatedBy, s => s.Ignore())
                .ForMember(d => d.CreatedDate, s => s.Ignore())
                .ForMember(d => d.DeletedDate, s => s.Ignore())
                .ForMember(d => d.DeletedBy, s => s.Ignore())
                //.ForMember(d => d.CreatedBy, s => s.Ignore())

                .IgnoreAllNonExisting();
            Mapper.CreateMap<OrganizationInfo, OrganizationInfoModel>().IgnoreAllNonExisting();
            Mapper.CreateMap<OrganizationInfoModel, OrganizationInfo>().IgnoreAllNonExisting();
            Mapper.CreateMap<OrgTeam, OrgTeamModel>()
               .ForSourceMember(d => d.CreatedBy, d => d.Ignore())
               .ForSourceMember(d => d.CreatedDate, d => d.Ignore())
               .ForSourceMember(d => d.DeletedDate, d => d.Ignore())
               .ForSourceMember(d => d.DeletedBy, d => d.Ignore())
               .IgnoreAllNonExisting();
            Mapper.CreateMap<OrgTeamModel, OrgTeam>()
                 .ForMember(d => d.CreatedBy, d => d.Ignore())
                .ForMember(d => d.CreatedDate, d => d.Ignore())
                .ForMember(d => d.DeletedDate, d => d.Ignore())
                .ForMember(d => d.DeletedBy, d => d.Ignore())
                .IgnoreAllNonExisting();
            Mapper.AssertConfigurationIsValid();
        }


    }
}
