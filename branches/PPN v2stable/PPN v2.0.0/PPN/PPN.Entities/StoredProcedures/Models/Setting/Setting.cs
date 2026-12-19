using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using CodeFirstStoredProcs;
using System.Data;

namespace PPN.Entities.StoredProcedures.Models.Setting
{
    public class Setting
    {

    }

    public class NotificationSettingGetModel
    {
        public int OrganizationId { get; set; }
        public int UserId { get; set; }
        public int ModuleCode { get; set; }
        public bool BlockPushNotification { get; set; }
        public bool BlockEmail { get; set; }
        public int PageNumber { get; set; }
        public int PageSize { get; set; }
        public int ShowAll { get; set; }
    }

    public class NotificationListModel
    {
        public string Code { get; set; }
        public string TriggerCondition { get; set; }
        public string Title { get; set; }
        public bool ForNotification { get; set; }
        public bool ForMessage { get; set; }
    }

    public class UserNotificationListModel
    {

        public int UserNotificationUnsubscribedId { get; set; }
        public int OrganizationId { get; set; }
        public int UserId { get; set; }
        public string ModuleCode { get; set; }
        public string TriggerCondition { get; set; }
        public string Title { get; set; }
        public bool UseForNotification { get; set; }
        public bool UseForMessage { get; set; }
        public bool BlockPushNotification { get; set; }
        public bool BlockEmail { get; set; }
        public string DisplayText { get; set; }
    }

    //public class NotificationSettingItemModel
    //{
    //    public string ModuleCode { get; set; }
    //    public bool BlockPushNotification { get; set; }
    //    public bool BlockEmail { get; set; }
    //}
    //public class NotificationSettingUpdateViewModel
    //{
    //    public bool ApplyToAllOrg { get; set; }
    //    public List<NotificationSettingItemModel> ListNotificationSettingItemModel { get; set; }
    //    public int OrganizationId { get; set; }
    
    //}


    public class NotificationSettingUpdate
    {
       
          [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrganizationId { get; set; }
        

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int UserId { get; set; }


        [StoredProcAttributes.Name("ApplyToAllOrg")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool ApplyToAllOrg { get; set; }

        [StoredProcAttributes.Name("ModuleXML")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]

        public string ModuleXML { get; set; }


        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }



        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(200)]
        public string MsgText { get; set; }

    }

    public class UserDefaultSettingUpdateModel
    {
        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int UserId { get; set; }

        [StoredProcAttributes.Name("ActionFor")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ActionFor { get; set; }
        
        [StoredProcAttributes.Name("DefaultSportsId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? DefaultSportsId { get; set; }

        [StoredProcAttributes.Name("DefaultOrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? DefaultOrganizationId { get; set; }

        [StoredProcAttributes.Name("DefaultCalendarView")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string DefaultCalendarView { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(200)]
        public string MsgText { get; set; }

    }

}
