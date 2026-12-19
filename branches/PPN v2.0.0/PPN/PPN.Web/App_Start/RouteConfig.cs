using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.Mvc;
using System.Web.Routing;

namespace PPN.Web
{
    public class RouteConfig
    {
        public static void RegisterRoutes(RouteCollection routes)
        {
            routes.IgnoreRoute("{resource}.axd/{*pathInfo}");

            routes.MapMvcAttributeRoutes();//Attribute Routing

            routes.MapRoute(
            name: "AdminCoach",
            url: "admin-c",
            defaults: new { controller = "AdminCoach", action = "Index" },
            constraints: new { }
          );

            routes.MapRoute(
            name: "Coach",
            url: "user-c",
            defaults: new { controller = "Coach", action = "Index" },
            constraints: new { }
          );

            routes.MapRoute(
            name: "Player",
            url: "user-p",
            defaults: new { controller = "Player", action = "Index" },
            constraints: new { }
         );

            routes.MapRoute(
        name: "Parent",
        url: "user-pr",
        defaults: new { controller = "Player", action = "Parent" },
        constraints: new { }
     );

            //routes.MapRoute("User", "{usertype}", new { controller = "Player", action = "Index" }, new RouteValueDictionary { { "usertype", "user-p|user-pr" } });

            routes.MapRoute(
            name: "PrivateLogin",
            url: "privatelogin",
            defaults: new { controller = "Web", action = "PrivateLogin" },
            constraints: new { }
         );

            routes.MapRoute(
           name: "PlayerProfile",
           url: "playerprofile",
           defaults: new { controller = "Web", action = "PlayerProfile", id = UrlParameter.Optional },
           constraints: new { }
        );

            routes.MapRoute(
          name: "CoachProfile",
          url: "coachprofile",
          defaults: new { controller = "Web", action = "CoachProfile", id = UrlParameter.Optional },
          constraints: new { }
       );
            routes.MapRoute(
           name: "DemoLogIn",
           url: "demologin",
           defaults: new { controller = "Web", action = "DemoLogIn" },
           constraints: new { }
        );
            routes.MapRoute(
                name: "Unsubscribe",
                url: "unsubscribe",
                defaults: new { controller = "Web", action = "Unsubscribe" }
          );

            routes.MapRoute(
            name: "PPNWidgets",
            url: "PPNWidgets",
            defaults: new { controller = "Web", action = "PPNWidgets" },
            constraints: new { }
         );


            routes.MapRoute(
            name: "Web",
            url: "web",
            defaults: new { controller = "Web", action = "Index" },
            constraints: new { }
        );
            routes.MapRoute(
         name: "Account",
         url: "account",
         defaults: new { controller = "Web", action = "Account" },
         constraints: new { }
      );

            routes.MapRoute(
            name: "WebHome",
            url: "{id}",
            defaults: new { controller = "Web", action = "Index", id = UrlParameter.Optional }
           );


            //Convention-based Routing
            routes.MapRoute(
                name: "Default",
                url: "{controller}/{action}/{id}",
                defaults: new
                {
                    controller = "Web",
                    action = "Home",
                    id = UrlParameter.Optional
                }
            );


            //    routes.MapRoute(
            //    name: "Book",
            //    url: "books/{id}",
            //    defaults: new { controller = "users", action = "Details" },
            //    constraints: new { id = @"\d+" }
            //);

            //            routes.MapRoute(
            //                name: "Default",
            //                url: "{controller}/{action}/{id}",
            //                defaults: new { controller = "users", action = "Index", id = UrlParameter.Optional }
            //            );


            //routes.IgnoreRoute("{resource}.axd/{*pathInfo}");

            ////routes.MapRoute(name: "UserProfile",url: "{id}",
            ////    defaults: new { controller = "User", action = "Home" },
            ////    constraints: new { id = "\\d+" });

            //routes.MapRoute(
            //    name: "Default",
            //    url: "{controller}/{action}/{id}",
            //    defaults: new { controller = "Web", action = "Home", id = UrlParameter.Optional }
            //);


        }
    }
}
