using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.Mvc;

namespace PPN.Web.Controllers
{
    public class PlayerController : Controller
    {
        //
        // GET: /Player/
        public ActionResult Index()
        {
            var userType = "Player";
            Session.Add("CurrentUserType", userType);
            return View();
        }

        public ActionResult Parent()
        {
            var userType = "Parent";
            Session.Add("CurrentUserType", userType);
            return View("Index");
        }

        public ActionResult BasicInfo()
        {
            return View();
        }
    }
}