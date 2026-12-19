using Microsoft.Owin;
using Owin;
using PPN.API;

[assembly: OwinStartup(typeof(Startup))]

namespace PPN.API
{
    public partial class Startup
    {
        public void Configuration(IAppBuilder app)
        {
            ConfigureAuth(app);
        }
    }
}
