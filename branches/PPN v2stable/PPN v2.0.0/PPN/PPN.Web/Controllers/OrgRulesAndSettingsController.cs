using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.Mvc;

namespace PPN.Web.Controllers
{
    public class OrgRulesAndSettingsController : Controller
    {
        //
        // GET: /RulesAndSettings/
        public ActionResult OrgRulesAndSettings()
        {
            return View();
        }
        public PartialViewResult PartialTicker()
        {
            return PartialView();
        }
        public PartialViewResult PartialKpmStatistics()
        {
            return PartialView();
        }
        public PartialViewResult PartialEligibility()
        {
            return PartialView();
        }
        public ActionResult RostersAndGames()
        {
            return View();
        }
        public ActionResult PartialSponsor()
        {
            return View();
        }
        public ActionResult PartialNotification()
        {
            return View();
        }
        public ActionResult Dev1()
        {
            return View();
        }
    }
}
