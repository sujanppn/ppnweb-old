using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace PPN.API.ViewModel.Setting
{
    public class SettingViewModel
    {
    }


    public class NotificationSettingItemModel
    {
        public string ModuleCode { get; set; }
        public bool BlockPushNotification { get; set; }
        public bool BlockEmail { get; set; }
    }
    public class NotificationSettingUpdateViewModel
    {
        public bool ApplyToAllOrg { get; set; }
        public List<NotificationSettingItemModel> ListNotificationSettingItemModel { get; set; }
        public int OrganizationId { get; set; }
    }

    public class UserDefaultSettingInputModel
    {
        /// <summary>
        ///'O' for Organization, 'S' for Sports, 'C' for Calendar view
        /// </summary>
        public string ActionFor { get; set; }
        public int? DefaultSportsId { get; set; }
        public int? DefaultOrganizationId { get; set; }
        public string DefaultCalendarView { get; set; }
    }

}