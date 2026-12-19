using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Web;

namespace PPN.API.Models.Notifications
{
    public class AndroidPushNotificationModel
    {
        [Required] //(ErrorMessage = "Publish Type is required")
        [DisplayName("API Key")]
        public string APIKey { get; set; }

        [Required]
        [DisplayName("Device Registration ID")]
        public string DeviceRegistrationID { get; set; }

        [Required]
        [DisplayName("Notification Text")]
        public string NotificationText { get; set; }

        [DisplayName("Notification Badge")]
        public string NotificationBadge { get; set; }

        [DisplayName("Sound File")]
        public string SoundFile { get; set; }
        //Custom Data Payload
        public object Data { get; set; }
    }
}