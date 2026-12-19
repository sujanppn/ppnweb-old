using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.Mvc;

namespace PPN.Web.Controllers
{
    public class EventController : Controller
    {
        //
        // GET: /Scheduler/
        public ActionResult Scheduler(string type="Coach")
        {
            ViewBag.type = type;
            return View();
        }

        public ActionResult EventInformation(string type) 
        {
            try
            {
                type = type.ToLower();
                if (type.ToLower() != "player" && type.ToLower() != "coach")
                {
                    return RedirectToAction("Default", "ErrorPage");
                }
                else
                {
                    ViewBag.UserType = type.ToLower();
                    return View();
                } 
            }
            catch (Exception ex)
            {
                var err = ex.Message.ToString();
                return RedirectToAction("Default", "ErrorPage");
            }
                       
        }
	}
}