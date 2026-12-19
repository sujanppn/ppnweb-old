using Elmah;
using PPN.Web.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.Mvc;

namespace PPN.Web.Controllers
{
    [RoutePrefix("ErrorPage")]
    public class ErrorPageController : Controller
    {
        [Route("Default")]
        public ActionResult Default()
        {
            return View();
        }

        [HttpPost]
        [Route("LogErrorToServer")]
        public void LogErrorToServer(ElmahLogModel model)
        {
            try
            {
                ErrorSignal.FromCurrentContext().Raise(new Exception(model.ErrorMessage));
            }
            catch (Exception)
            {
            }
        }
	}
}