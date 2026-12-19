using System.Web.Http;
using System.Web.Http.OData.Builder;
using PPN.Entities.Models.User;

namespace PPN.API
{
    public static class ODataConfig
    {
        public static void Register(HttpConfiguration config)
        {
            ODataModelBuilder builder = new ODataConventionModelBuilder();

            builder.EntitySet<UserInfo>(typeof(UserInfo).Name);
            var model = builder.GetEdmModel();
            config.Routes.MapODataRoute("odata", "odata", model);

            config.EnableQuerySupport();
        }
    }
}