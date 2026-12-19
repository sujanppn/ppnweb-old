using Repository.Pattern.Ef6;
using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations.Schema;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Models.User
{
    public class AuthRefreshToken: Entity
    {
        public int AuthRefreshTokenId { get; set; }
        public string DeviceId { get; set; }
        public string RemoteIp { get; set; }
        public string TokenGuid { get; set; }
        public string ProtectedTicket { get; set; }
        public string DeviceType { get; set; }
        public int? UserId { get; set; }
        public DateTime IssuedDate { get; set; }
        public DateTime? ExpiredDate { get; set; }

        [ForeignKey("UserId")]
        public virtual UserInfo UserInfo { get; set; }
    }
    public partial class PushNotification : Entity
    {
        public int PushNotificationId { get; set; }

        public int MobileDeviceId { get; set; }

        public string Message { get; set; }

        public int Status { get; set; }

        public DateTime CreatedDate { get; set; }

        public DateTime UpdatedDate { get; set; }

        public string Description { get; set; }

        public virtual MobileDevice MobileDevice { get; set; }
    }

    public partial class MobileDevice : Entity
    {
        public MobileDevice()
        {
            PushNotification = new HashSet<PushNotification>();
        }

        public int MobileDeviceId { get; set; }

        public int UserId { get; set; }

        public string SmartphonePlatform { get; set; }

        public string PushNotificationsRegistrationId { get; set; }

        public bool Active { get; set; }

        public DateTime? UpdatedDate { get; set; }

        public DateTime? CreatedDate { get; set; }

        public string DeviceId { get; set; }

        public int? AppVersion { get; set; }

        public virtual UserInfo Client { get; set; }

        public virtual ICollection<PushNotification> PushNotification { get; set; }
    }


    public partial class MobileDeviceModel
    {

        public int MobileDeviceId { get; set; }

        public int UserId { get; set; }

        public string SmartphonePlatform { get; set; }

        public string PushNotificationsRegistrationId { get; set; }

        public bool Active { get; set; }

        public DateTime? UpdatedDate { get; set; }

        public DateTime? CreatedDate { get; set; }

        public string DeviceId { get; set; }

      
    }
    
    public class UpdateDeviceActiveStatusModel
    {
        public int UserId { get; set; }
        public string DeviceId { get; set; }
        public int? AppVersion { get; set; }
        public string SmartphonePlatform { get; set; }

    }




}
