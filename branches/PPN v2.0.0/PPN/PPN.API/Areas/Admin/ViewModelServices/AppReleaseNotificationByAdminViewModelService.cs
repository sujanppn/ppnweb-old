using Newtonsoft.Json.Linq;
using PPN.API.Areas.Admin.Models;
using PPN.API.ViewModelService;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Web;

namespace PPN.API.Areas.Admin.ViewModelServices
{

    public interface IAppReleaseNotificationByAdminViewModelService
    {
        void AppReleaseNotification(string message, int[] userIdsLst, bool isAndroid, bool isIos, bool isInApp);

        void AppReleaseNotification(AppUpdateNotifyModel model, int[] userIdsLst);
    }

    public class AppReleaseNotificationByAdminViewModelService : IAppReleaseNotificationByAdminViewModelService
    {
        private readonly IPushNotificationSender _pushNotificationSender;
        private readonly INotificationViewService _notificationViewService;

        public AppReleaseNotificationByAdminViewModelService(IPushNotificationSender pushNotificationSender, INotificationViewService notificationViewService)
        {
            _pushNotificationSender = pushNotificationSender;
            _notificationViewService = notificationViewService;
        }

        public void AppReleaseNotification(string message, int[] userIdsLst, bool isAndroid, bool isIos, bool isInApp)
        {
            var _Title = "New app release.";
            var _Text = "New ppn app released please update your app";

            var _TextMobile = "<p>New version of PPN App is available.</p><p>Please update your app</p>";

            var sbTitle = new StringBuilder();
            sbTitle.Append(_Title);

            var sbMain = new StringBuilder();
            sbMain.Append(_Text);

            //_notificationViewService.PushNotification(0, null, userIdsLst, sbTitle.ToString(), sbTitle.ToString(), sbMain.ToString(), DateTime.UtcNow, "O", "P", "");
            var sbMobileText = new StringBuilder();
            sbMobileText.Append(_TextMobile);
            var customData = new JObject(){
                        {"Module", "AppRelease"},
                        {"Action", string.Empty}
                    };

            if (isAndroid == true)
            {
                _pushNotificationSender.SendNotificationToDeviceAndroid(userIdsLst, sbMobileText.ToString(), customData);
            }
            if (isIos == true)
            {
                _pushNotificationSender.SendNotificationToDeviceIos(userIdsLst, sbMobileText.ToString(), customData);
            }

        }

        public void AppReleaseNotification(AppUpdateNotifyModel model, int[] userIdsLst)
        {
            var _Title = "New app release.";
            var _Text = "<p>New version of PPN App is available.</p><p>Please update your app</p>";

            var _TextMobile = "<p>New version of PPN App is available.</p><p>Please update your app</p>";

            var sbTitle = new StringBuilder();
            sbTitle.Append(_Title);

            var sbMain = new StringBuilder();
            sbMain.Append(_Text);

            //_notificationViewService.PushNotification(0, null, userIdsLst, sbTitle.ToString(), sbTitle.ToString(), sbMain.ToString(), DateTime.UtcNow, "O", "P", "");
            var sbMobileText = new StringBuilder();
            sbMobileText.Append(_TextMobile);
            var customData = new JObject(){
                        {"Module", "AppRelease"},
                        {"Action", string.Empty}
                    };

            if (model.AndroidDevices == true)
            {
                sbMobileText.Append("<p>New Android Version:" + model.AndroidAppVersion + "</p>");
                _pushNotificationSender.SendNotificationToDeviceAndroid(userIdsLst, sbMobileText.ToString(), customData);
            }
            if (model.IosDevices == true)
            {
                sbMobileText.Append("<p>New IOS Version:" + model.IosDevices + "</p>");
                _pushNotificationSender.SendNotificationToDeviceIos(userIdsLst, sbMobileText.ToString(), customData);
            }
        }
    }
}