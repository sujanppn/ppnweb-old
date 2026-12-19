using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.Mvc;

namespace PPN.Web.Controllers
{
    public class OrganizationController : Controller
    {
        public ActionResult Info()
        {
            return View((object)RouteData.Values["Id"]);
        }

        public ActionResult InfoNew()
        {
            return View((object)RouteData.Values["Id"]);
        }

        public ActionResult Datatable()
        {
            return View();
        }

        public ActionResult TeamRoster()
        {
            return View((object)RouteData.Values["Id"]);
        }

        public ActionResult Invite()
        {

            return View();
        }
        
        public ActionResult InvitePlayer()
        {
            return View();
        }

        public PartialViewResult EditOrgCoach()
        {
            return PartialView();
        }

        public ActionResult RulesAndSettings()
        {
            return View();
        }

        public ActionResult Dev1()
        {
            return View();
        }

        public ActionResult PlayerTracker() {
            return View();
        }

        public ActionResult GameRosterApproval() {
            return View();
        }

        public ActionResult TeamRosterApproval() {
            return View();
        }

        public ActionResult Teams() {
            return View((object)RouteData.Values["Id"]);
        }

        public ActionResult TeamRosterPrint()
        {
            return View((object)RouteData.Values["Id"]);
        }

        public ActionResult GameSchedules() {
            return View();
        }

        public ActionResult GameRoster() {
            return View();
        }
        public PartialViewResult PartialPublicProfile()
        {
            return PartialView();
        }
    }
}