using System;
using System.Collections.Generic;
using System.Configuration;
using System.IO;
using System.Linq;
using System.Web;
using System.Web.Script.Serialization;
using Elmah;
using Microsoft.AspNet.SignalR;
using Newtonsoft.Json;
using Newtonsoft.Json.Linq;
using PPN.API.Helper;
using PPN.API.Hubs;
using PPN.API.Models.Notifications;
using PPN.Entities.StoredProcedures.Models.Chat;
using PPN.Service.User;
using PushSharp;
using PushSharp.Android;
using PushSharp.Apple;
using PushSharp.Core;

namespace PPN.API.ViewModelService
{
    public interface IPushNotificationViewModelService
    {
        iOSPushNotificationModel CreateIOSNotificationModel(string deviceToken, string notificationText);
        iOSPushNotificationModel CreateIOSNotificationModel(string deviceToken, string notificationText, string action, string soundFileName);
        AndroidPushNotificationModel CreateAndroidNotificationModel(string deviceToken, string notificationText);
        AndroidPushNotificationModel AttachCustomDataToModel(AndroidPushNotificationModel model, Dictionary<string, string> keyValues);
        AndroidPushNotificationModel AttachCustomDataToModel(AndroidPushNotificationModel model, JObject keyValues);
        void SendToiOS(iOSPushNotificationModel model, string ClientID, string JSONPayload, JObject values, bool isSimpleMessage, bool withSound);
        void SendToAndroid(AndroidPushNotificationModel model, string ClientID, string JSONPayload, bool isExpertMode);
    }

    public class PushNotificationViewModelService : IPushNotificationViewModelService
    {
        static int prevStatus;
        const string RESULT_ERROR = "Error while sending notification. \n{0}";
        const string RESULT_WARNING = "Please correct validation errors";
        private static string SocketClientID = "";
     //   public static string SaveCertificateFolder = "~/UploadedCertificates";
        private static string DefaultCertificateFolder = "~/DefaultCertificate";
        private static string DefaultCertificateFile = "production_com.vastika.PPN.p12";
        private readonly IMobileDeviceService _mobileDeviceService;
        string iOSCertificatePassword = "1234";
        PublishType iOspublishType = PublishType.Production;
        public PushNotificationViewModelService(IMobileDeviceService mobileDeviceService)
        {
            _mobileDeviceService = mobileDeviceService;
            if (!string.IsNullOrEmpty(ConfigurationManager.AppSettings["iOSCertificatePassword"]))
                iOSCertificatePassword = ConfigurationManager.AppSettings["iOSCertificatePassword"];

            if (!string.IsNullOrEmpty(ConfigurationManager.AppSettings["iOSDefaultCertificateFile"]))
                DefaultCertificateFile = ConfigurationManager.AppSettings["iOSDefaultCertificateFile"];
            
            if (!string.IsNullOrEmpty(ConfigurationManager.AppSettings["iOSPublishType"]) && ConfigurationManager.AppSettings["iOSPublishType"]== "Development")
            {
                iOspublishType = PublishType.Development;
            }
        }
        public class SocketResponse
        {
            public string ClientID { get; set; }
            public string Message { get; set; }
            public string Title { get; set; }
            public int Status { get; set; }
            public string Time { get; set; }
        }
        public static class Status
        {
            public static string Error = "Error";
            public static string Warning = "Warning";
            public static string Success = "Success";
        }
        public class responseResult
        {
            public string status { get; set; }
            public string message { get; set; }
        }
        static void DeviceSubscriptionChanged(object sender, string oldSubscriptionId, string newSubscriptionId, INotification notification)
        {
            //Currently this event will only ever happen for Android GCM
            string message = "Device Registration Changed:  Old-> " + oldSubscriptionId + "  New-> " + newSubscriptionId + " -> " + notification;
            updateProcessStatusToClient(103, "Device Subscription Changed", message);
        }
        static void NotificationSent(object sender, INotification notification)
        {
            string message = "Sent: " + sender + " -> " + notification;
            updateProcessStatusToClient(101, "Notification Sent", message);
        }
        static void NotificationFailed(object sender, INotification notification, Exception notificationFailureException)
        {
            string message = "Failure: " + sender + " -> " + notificationFailureException.Message + " -> " + notification;
            updateProcessStatusToClient(104, "Notification Failed", message);
        }
        static void ChannelException(object sender, IPushChannel channel, Exception exception)
        {
            string message = "Channel Exception: " + sender + " -> " + exception;
            updateProcessStatusToClient(105, "Channel Exception", message);
        }
        static void ServiceException(object sender, Exception exception)
        {
            string message = "Service Exception: " + sender + " -> " + exception;
            updateProcessStatusToClient(106, "Service Exception", message);
        }
        void DeviceSubscriptionExpired(object sender, string expiredDeviceSubscriptionId, DateTime timestamp, INotification notification)
        {
            string message = "Device Subscription Expired: " + sender + " -> " + expiredDeviceSubscriptionId;
            _mobileDeviceService.DeactivateMobileDevice(expiredDeviceSubscriptionId);
           // _unitOfWorkAsync.SaveChangesAsync();
            updateProcessStatusToClient(107, "Device Subscription Expired", message);
        }
        static void ChannelDestroyed(object sender)
        {
            string message = "Channel Destroyed for: " + sender;
            updateProcessStatusToClient(108, "Channel Destroyed", message);
        }
        static void ChannelCreated(object sender, IPushChannel pushChannel)
        {
            string message = "Channel Created for: " + sender;
            updateProcessStatusToClient(102, "Channel Created", message);
        }
        static public void updateProcessStatusToClient(int status, string title, string message)
        {
            if (prevStatus != status)
            {
                prevStatus = status;
                string clientid = SocketClientID;
                var hubContext = GlobalHost.ConnectionManager.GetHubContext<ProcessStatusNotifyHub>();
                SocketResponse response = new SocketResponse { ClientID = clientid, Status = status, Title = title, Message = message, Time = DateTime.Now.ToString("hh:mm:ss tt") };
                var json = new JavaScriptSerializer().Serialize(response);

                Console.WriteLine("----" + json);
                hubContext.Clients.All.notify(json);
            }
        }

        public iOSPushNotificationModel CreateIOSNotificationModel(string deviceToken, string notificationText)
        {
            var pushModel = new iOSPushNotificationModel
            {
                UseDefaultCertificate = "0",
                CertificatePassword = iOSCertificatePassword,
                DeviceToken = deviceToken,
                NotificationText = notificationText,
                PublishType = iOspublishType,
                IsDisableCertificateCheck = true
            };
            return pushModel;
        }
        public iOSPushNotificationModel CreateIOSNotificationModel(string deviceToken, string notificationText, string action, string soundFileName)
        {
            var pushModel = new iOSPushNotificationModel
            {
                UseDefaultCertificate = "0",
                CertificatePassword = iOSCertificatePassword,
                DeviceToken = deviceToken,
                NotificationText = notificationText,
                PublishType = iOspublishType,
                IsDisableCertificateCheck = true,
                Category = action,
                Sound = soundFileName
            };
            return pushModel;
        }

        public AndroidPushNotificationModel CreateAndroidNotificationModel(string deviceToken, string notificationText)
        {
            var androidKey = UtilityHelpers.GetAppSettings("AndroidAPIkey");
            var pushModel = new AndroidPushNotificationModel
            {
                APIKey = androidKey,
                DeviceRegistrationID = deviceToken,
                NotificationText = notificationText
            };
            return pushModel;
        }

        public AndroidPushNotificationModel AttachCustomDataToModel(AndroidPushNotificationModel model, Dictionary<string, string> keyValues)
        {
            if (model == null)
            {
                model = new AndroidPushNotificationModel();
            }

            model.Data = UtilityHelpers.MyDictionaryToJson(keyValues);
            return model;
        }

        public AndroidPushNotificationModel AttachCustomDataToModel(AndroidPushNotificationModel model, JObject keyValues)
        {
            if (model == null)
            {
                model = new AndroidPushNotificationModel();
            }

            model.Data = keyValues.ToString(Formatting.None);
            return model;
        }

        public void SendToiOS(iOSPushNotificationModel model, string ClientID, string JSONPayload, JObject values, bool isSimpleMessage, bool withSound)
        {
            model.IsDisableCertificateCheck = true;
            var result = new responseResult();
            try
            {
                SocketClientID = ClientID;
                updateProcessStatusToClient(100, "Initializing", "Initializing Push Channel Settings...");
                var uploadFileName = "";
                var certificateFile = "";
                if (isSimpleMessage)
                {
                    JSONPayload = new AppleNotificationPayload(JSONPayload).ToJson();
                }
               if (string.IsNullOrEmpty(model.DeviceToken))
                {
                    //get client's IOS device InstanceID
                }
                if (model.UseDefaultCertificate == "0")
                {
                    certificateFile =  Path.Combine(System.Web.Hosting.HostingEnvironment.MapPath(DefaultCertificateFolder), DefaultCertificateFile);
                     //System.IO.Path.Combine(Server.MapPath(NotificationController.DefaultCertificateFolder), DefaultCertificateFile);
                }
                else
                {
                    uploadFileName = Path.GetFileName(model.CertificateFile);
                    certificateFile = "";// System.IO.Path.Combine(Server.MapPath(NotificationController.SaveCertificateFolder), uploadFileName);
                }

                var push = new PushBroker();
                push.OnNotificationSent += NotificationSent;
                push.OnChannelException += ChannelException;
                push.OnServiceException += ServiceException;
                push.OnNotificationFailed += NotificationFailed;
                push.OnDeviceSubscriptionExpired += DeviceSubscriptionExpired;
                push.OnDeviceSubscriptionChanged += DeviceSubscriptionChanged;
                push.OnChannelCreated += ChannelCreated;
                push.OnChannelDestroyed += ChannelDestroyed;

                bool isProduction = (model.PublishType != PublishType.Development);
                var appleCert = File.ReadAllBytes(certificateFile);
                int badge = (String.IsNullOrEmpty(model.NotificationBadge)) ? 0 : int.Parse(model.NotificationBadge);
                push.RegisterAppleService(new ApplePushChannelSettings(isProduction, appleCert, model.CertificatePassword, model.IsDisableCertificateCheck));
                var appleNotification = new AppleNotification();
                if (isSimpleMessage)
                    // if (isExpertMode())
                    push.QueueNotification(appleNotification.ForDeviceToken(model.DeviceToken).WithJSON(JSONPayload));
                else
                {
                    if (values != null)
                    {
                        //dynamic customPayloadValues = UtilityHelpers.ToDynamicObject(values.ToDictionary(x => x.Key, x=> (object)x.Value));
                        //object[] payloadObject = new object[] { customPayloadValues };
                        appleNotification = appleNotification.WithCustomItem("Data", values);
                        //foreach (var item in values)
                        //{
                        //    appleNotification = appleNotification.WithCustomItem(item.Key, item.Value);
                        //}
                    }
                    if (withSound)
                    {
                        appleNotification = appleNotification.WithSound(model.Sound);
                    }
                    push.QueueNotification(appleNotification.ForDeviceToken(model.DeviceToken)
                                                                .WithAlert(model.NotificationText)
                                                                .WithBadge(badge)
                                                                .WithCategory(model.Category));
                }
                    
            }
            catch (Exception ex)
            {
                result.status = Status.Error;
                result.message = string.Format(RESULT_ERROR, ex.Message);
                updateProcessStatusToClient(104, "Notification Failed", ex.Message);
            }
            // return Json(result, JsonRequestBehavior.AllowGet);
        }
        public void SendToAndroid(AndroidPushNotificationModel model, string ClientID, string JSONPayload, bool isExpertMode)
        {
            responseResult result = new responseResult();
            try
            {
               
               SocketClientID = ClientID;
                updateProcessStatusToClient(100, "Initializing", "Initializing GCM Push Channel Settings...");
                var push = new PushBroker();
                push.OnNotificationSent += NotificationSent;
                push.OnChannelException += ChannelException;
                push.OnServiceException += ServiceException;
                push.OnNotificationFailed += NotificationFailed;
                push.OnDeviceSubscriptionExpired += DeviceSubscriptionExpired;
                push.OnDeviceSubscriptionChanged += DeviceSubscriptionChanged;
                push.OnChannelCreated += ChannelCreated;
                push.OnChannelDestroyed += ChannelDestroyed;
                push.RegisterGcmService(new GcmPushChannelSettings(model.APIKey));
                if (model.Data == null)
                    model.Data = "";
                if (string.IsNullOrEmpty(model.NotificationBadge))
                    model.NotificationBadge = "";
                if (string.IsNullOrEmpty(model.SoundFile))
                    model.SoundFile = "";
                //bool isExpertMode = false;
                if (model.Data != null && model.Data.ToString().Length > 0)
                {
                    var jsonData = (isExpertMode)
                        ? JSONPayload
                        : "{\"message\":\"" + model.NotificationText + "\",\"badge\":\"" + model.NotificationBadge +
                          "\",\"sound\":\"" + model.SoundFile + "\"" + ",\"data\":" + model.Data + "}";
                    //string JSONData = (isExpertMode) ? JSONPayload : "{\"message\":\"" + model.NotificationText + "\"}";
                   
                    push.QueueNotification(
                        new GcmNotification().ForDeviceRegistrationId(model.DeviceRegistrationID).WithJson(jsonData));
                }
                else
                {
                    var jsonData = (isExpertMode)? JSONPayload: "{\"message\":\"" + model.NotificationText + "\",\"badge\":\"" + model.NotificationBadge +
                         "\",\"sound\":\"" + model.SoundFile + "\"" + "}";
                    push.QueueNotification(
                        new GcmNotification().ForDeviceRegistrationId(model.DeviceRegistrationID).WithJson(jsonData));
                }


            }
            catch (Exception ex)
            {
                updateProcessStatusToClient(110, "Error in sending notification", ex.Message);

                if (ex.InnerException == null)
                  ex=new Exception(" Error in sending notification");
                ErrorSignal.FromCurrentContext().Raise(ex);
                
            }
            //return Json(result, JsonRequestBehavior.AllowGet);
        }
    }

    public interface IPushNotificationSender
    {
        void SendNotificationToDevice(int[] userIds, string message, JObject customPayLoad);

        void SendNotificationToDevice(List<ChatMemberWithDeviceModel> devices, string message, JObject customPayLoad);

        void SendNotificationToDeviceIos(int[] userIds, string message, JObject customPayLoad);

        void SendNotificationToDeviceAndroid(int[] userIds, string message, JObject customPayLoad);
    }

    public class PushNotificationSender : IPushNotificationSender
    {
      private readonly IPushNotificationViewModelService _pushNotificationViewModelService;
        private readonly IMobileDeviceService _mobileDeviceService;

        public PushNotificationSender( IPushNotificationViewModelService pushNotificationViewModelService, IMobileDeviceService mobileDeviceService)
        {
          _pushNotificationViewModelService = pushNotificationViewModelService;
            _mobileDeviceService = mobileDeviceService;
        }

        public void SendNotificationToDevice(int[] userIds, string message, JObject customPayLoad)
        {
            var allUserDevices = _mobileDeviceService.GetUserMobileDevices(userIds);
            foreach (var userId in userIds)
            {
                //var devices = _mobileDeviceService.GetUserMobileDevices(userId);
                var devices = allUserDevices.Where(x => x.UserId == userId).ToList();
                foreach (var device in devices)
                {
                    if (device.SmartphonePlatform == "ios")
                    {
                        var innermessage = message.Replace("\"", "").Replace("Click here to join event", "");
                        //var objArray = customPayLoad.Select(x => new KeyValuePair<string, string>(x.Key, x.Value)).ToArray();
                        var pushModel = _pushNotificationViewModelService.CreateIOSNotificationModel(device.PushNotificationsRegistrationId, innermessage, "RedirectTestAction", "default");
                        _pushNotificationViewModelService.SendToiOS(pushModel, userId.ToString(), innermessage, customPayLoad, false, true);
                    }

                    if (device.SmartphonePlatform == "android")
                    {
                        var innermessage = message.Replace("\"", "").Replace("Click here to join event", "");

                        var androidPushModel = _pushNotificationViewModelService.CreateAndroidNotificationModel(device.PushNotificationsRegistrationId, innermessage);
                        if (customPayLoad != null)
                        {
                            androidPushModel = _pushNotificationViewModelService.AttachCustomDataToModel(androidPushModel, customPayLoad);
                        }
                        _pushNotificationViewModelService.SendToAndroid(androidPushModel, userId.ToString(), innermessage, false);
                    }
                }
            }
        }

        public void SendNotificationToDeviceIos(int[] userIds, string message, JObject customPayLoad)
        {
            var allUserDevices = _mobileDeviceService.GetUserMobileDevices(userIds);
            foreach (var userId in userIds)
            {
                //var devices = _mobileDeviceService.GetUserMobileDevices(userId);
                var devices = allUserDevices.Where(x => x.UserId == userId).ToList();
                foreach (var device in devices)
                {
                    if (device.SmartphonePlatform == "ios")
                    {
                        var innermessage = message.Replace("\"", "").Replace("Click here to join event", "");
                        //var objArray = customPayLoad.Select(x => new KeyValuePair<string, string>(x.Key, x.Value)).ToArray();
                        var pushModel = _pushNotificationViewModelService.CreateIOSNotificationModel(device.PushNotificationsRegistrationId, innermessage, "RedirectTestAction", "default");
                        _pushNotificationViewModelService.SendToiOS(pushModel, userId.ToString(), innermessage, customPayLoad, false, true);
                    }
                                       
                }
            }
        }

        public void SendNotificationToDeviceAndroid(int[] userIds, string message, JObject customPayLoad)
        {
            var allUserDevices = _mobileDeviceService.GetUserMobileDevices(userIds);
            foreach (var userId in userIds)
            {
                //var devices = _mobileDeviceService.GetUserMobileDevices(userId);
                var devices = allUserDevices.Where(x => x.UserId == userId).ToList();
                foreach (var device in devices)
                {
                    if (device.SmartphonePlatform == "android")
                    {
                        var innermessage = message.Replace("\"", "").Replace("Click here to join event", "");
                        var androidPushModel = _pushNotificationViewModelService.CreateAndroidNotificationModel(device.PushNotificationsRegistrationId, innermessage);
                        if (customPayLoad != null)
                        {
                            androidPushModel = _pushNotificationViewModelService.AttachCustomDataToModel(androidPushModel, customPayLoad);
                        }
                        _pushNotificationViewModelService.SendToAndroid(androidPushModel, userId.ToString(), innermessage, false);
                    }
                }
            }
        }

        public void SendNotificationToDevice(List<ChatMemberWithDeviceModel> users, string message, JObject customPayLoad)
        {
            foreach (var user in users)
            {
                var devices = JsonConvert.DeserializeObject<List<ChatMemberMobileDevice>>(user.Devices.ToString());

                if (devices == null)
                {
                    continue;
                }

                foreach (var device in devices)
                {
                    if (device.SmartphonePlatform == "ios")
                    {
                        var innermessage = message.Replace("\"", "").Replace("Click here to join event", "");
                        //var objArray = customPayLoad.Select(x => new KeyValuePair<string, string>(x.Key, x.Value)).ToArray();
                        var pushModel = _pushNotificationViewModelService.CreateIOSNotificationModel(device.PushNotificationsRegistrationId, innermessage, "RedirectTestAction", "default");
                        _pushNotificationViewModelService.SendToiOS(pushModel, user.UserId.ToString(), innermessage, customPayLoad, false, true);
                    }

                    if (device.SmartphonePlatform == "android")
                    {
                        var innermessage = message.Replace("\"", "").Replace("Click here to join event", "");

                        var androidPushModel = _pushNotificationViewModelService.CreateAndroidNotificationModel(device.PushNotificationsRegistrationId, innermessage);
                        if (customPayLoad != null)
                        {
                            androidPushModel = _pushNotificationViewModelService.AttachCustomDataToModel(androidPushModel, customPayLoad);
                        }
                        _pushNotificationViewModelService.SendToAndroid(androidPushModel, user.UserId.ToString(), innermessage, false);
                    }
                }
            }

            
        }
    }
}