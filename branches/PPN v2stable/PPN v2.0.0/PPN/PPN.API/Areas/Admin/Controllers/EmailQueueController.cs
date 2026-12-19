using PPN.Service.Notification;
using Repository.Pattern.UnitOfWork;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.Mvc;

namespace PPN.API.Areas.Admin.Controllers
{
    public class EmailQueueController : Controller
    {
        private readonly IUnitOfWorkAsync _unitOfWorkAsync;
        private readonly IQueuedEmailService _queuedEmailService;

        public EmailQueueController(IUnitOfWorkAsync unitOfWorkAsync, IQueuedEmailService queuedEmailService)
        {
            _unitOfWorkAsync = unitOfWorkAsync;
            _queuedEmailService = queuedEmailService;
        }
        //
        // GET: /Admin/EmailQueue/
        public ActionResult Index()
        {
            
            return View();
        }
	}
}