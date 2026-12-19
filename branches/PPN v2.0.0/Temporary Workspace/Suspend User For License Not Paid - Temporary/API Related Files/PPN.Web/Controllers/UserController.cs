using PPN.Web.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.Mvc;

namespace PPN.Web.Controllers
{

    public class UserController : Controller
    {

        [Route("User/Home/{username?}")]
        public ActionResult Home(string username)
        {
             ViewBag.username = username;
            return View("Home");
        }

        public ActionResult PlayerHome()
        {
            return View();
        }

        [HttpGet]
        public string SetOrgRole(string id)
        {
            id = id == "NotSet" ? "" : id.ToLower();
            Session.Add("CurrentRoleName", id);
            return id;
        }

        [Route("User/PublicProfile/{username?}")]
        public ActionResult PublicProfile(string username)
        {
            ViewBag.UserName = username;
            return View("PublicProfile");
        }

        /// <summary>
        /// User current session for menu permissions
        /// </summary>
        /// <param name="model"></param>
        [HttpPost]
        public void SetUserSession(CurrentSessionModel model)
        {
            model.RoleName = string.IsNullOrEmpty(model.RoleName) ? "" : model.RoleName.ToLower();
            model.LicenseType = string.IsNullOrEmpty(model.LicenseType) ? "" : model.LicenseType.ToLower();
            
            if (!string.IsNullOrEmpty(model.Packages))
            {
                Session.Add("Session_Packages", model.Packages.ToString());
            }
            else
            {
                Session.Add("Session_Packages", "");
            }
            Session.Add("CurrentRoleName", model.RoleName);
            Session.Add("Session_LicenseType", model.LicenseType);
            Session.Add("Session_IsSuspended", model.IsSuspended);

        }

    }
}