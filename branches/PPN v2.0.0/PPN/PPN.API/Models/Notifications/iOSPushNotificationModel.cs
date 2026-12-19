using System.ComponentModel;
using System.ComponentModel.DataAnnotations;

namespace PPN.API.Models.Notifications
{
    public enum PublishType
    {
        Development = 0,
        Production = 1
    }

    // ReSharper disable once InconsistentNaming
    public class iOSPushNotificationModel
    {
        [Required] //(ErrorMessage = "Publish Type is required")
        [DisplayName("Publish Type")]
        public PublishType PublishType { get; set; }

        [Required]
        [DisplayName("Device Token")]
        public string DeviceToken { get; set; }

        [Required]
        [DisplayName("Notification Text")]
        public string NotificationText { get; set; }

        [Required]
        [DisplayName("Certificate File")]
        public string CertificateFile { get; set; }

        [DisplayName("Use Default Certificate")]
        public string UseDefaultCertificate { get; set; }

        [Required]
        [DisplayName("Certificate Password")]
        public string CertificatePassword { get; set; }

        [DisplayName("Notification Badge")]
        public string NotificationBadge { get; set; }

        [DisplayName("Disable Certificate Check")]
        public bool IsDisableCertificateCheck { get; set; }

        [DisplayName("Category")]
        public string Category { get; set; }

        [DisplayName("Sound")]
        public string Sound { get; set; }
    }
}