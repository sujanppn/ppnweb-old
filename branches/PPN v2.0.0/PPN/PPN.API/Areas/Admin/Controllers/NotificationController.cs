using PPN.API.Areas.Admin.Models;
using PPN.API.Areas.Admin.ViewModelServices;
using PPN.Service.User;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.Mvc;


namespace PPN.API.Areas.Admin.Controllers
{
    public class NotificationController : Controller
    {
        private readonly IUserInfoService _userInfoService;
        private readonly IAppReleaseNotificationByAdminViewModelService _appReleaseNotificationByAdminViewModelService;

        public NotificationController(IUserInfoService userInfoService, IAppReleaseNotificationByAdminViewModelService appReleaseNotificationByAdminViewModelService)
        {
            _userInfoService = userInfoService;
            _appReleaseNotificationByAdminViewModelService = appReleaseNotificationByAdminViewModelService;
        }


        // GET: Admin/Notification
        public ActionResult Index()
        {
            return View();
        }


        public ActionResult AppUpdateNotification()
        {
            return View();
        }

        [HttpPost]
        public ActionResult AppUpdateNotification(AppUpdateNotifyModel model)
        {

            if (ModelState.IsValid)
            {
                int i = 1;
                var data = _userInfoService.GetAllUsers("", 1, 500, 0, "");
                while (i <= data.TotalPages)
                {
                    if (i == 1)
                    {
                        var userIdList = data.Select(x => x.UserId).ToArray();
                        _appReleaseNotificationByAdminViewModelService.AppReleaseNotification(model, userIdList);
                    }
                    else
                    {
                        var userData = _userInfoService.GetAllUsers("", i, 500, 0, "");
                        var userLst = userData.Select(x => x.UserId).ToArray();
                        _appReleaseNotificationByAdminViewModelService.AppReleaseNotification(model, userLst);
                    }
                    i++;
                }
            }
            
            return View();
        }



    }

}