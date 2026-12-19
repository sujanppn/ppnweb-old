using CodeFirstStoredProcs;
using PPN.Entities;
using PPN.Entities.StoredProcedures.Models.Setting;
using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.Linq;
using System.Text;
using System.Threading.Tasks;


namespace PPN.Service.Setting
{
    public interface ISettingServices
    {
        List<NotificationListModel> GetNotificationSettingList(NotificationSettingGetModel model);
        void UserNotificationUnsubscribeUpdate(ref NotificationSettingUpdate model);
        List<NotificationListModel> GetNotificationSettingList(string userType, int requestingUserId);
        List<UserNotificationListModel> GetUserNotificationSettingList(int orgId, int userId, int requestingUserId);
        void UserDefaultSettingUpdate(ref UserDefaultSettingUpdateModel model);


    }
    public class SettingServices : ISettingServices
    {
        private readonly PPNContextSp _ppnStoredProcs;
        public SettingServices()
        {
            _ppnStoredProcs = new PPNContextSp();
        }

        public List<NotificationListModel> GetNotificationSettingList(NotificationSettingGetModel model)
        {
            var sp = new StoredProc("[sp.UserNotificationUnsubscribe.Get]", typeof(NotificationListModel));
            var p = new SqlParameter[8];
            p[0] = new SqlParameter("@OrganizationId", model.OrganizationId);
            p[1] = new SqlParameter("@UserTd", model.UserId);
            p[2] = new SqlParameter("@ModuleCode", model.ModuleCode);
            p[3] = new SqlParameter("@BlockPushNotification", model.BlockPushNotification);
            p[4] = new SqlParameter("@BlockEmail", model.BlockEmail);
            p[5] = new SqlParameter("@PageNumber", model.PageNumber);
            p[6] = new SqlParameter("@PageSize", model.PageSize);
            p[7] = new SqlParameter("@ShowAll", model.ShowAll);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            var data = rl.ToList<NotificationListModel>().ToList();
            return data;
        }

        public List<NotificationListModel> GetNotificationSettingList(string userType, int requestingUserId)
        {
            var sp = new StoredProc("[sp.NotificationList.Get]", typeof(NotificationListModel));
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@UserType", userType);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            var data = rl.ToList<NotificationListModel>().ToList();
            return data;
        }

        public List<UserNotificationListModel> GetUserNotificationSettingList(int orgId, int userId, int requestingUserId)
        {
            var sp = new StoredProc("[sp.UserNotificationSettingList.Get]", typeof(UserNotificationListModel));
            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@OrganizationId", orgId);
            p[1] = new SqlParameter("@UserId", userId);
            p[2] = new SqlParameter("@RequestingUserId", requestingUserId);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            var data = rl.ToList<UserNotificationListModel>().ToList();
            return data;
        }

        public void UserDefaultSettingUpdate(ref UserDefaultSettingUpdateModel model)
        {
            var sp = new StoredProc<UserDefaultSettingUpdateModel>().HasName("[sp.User.DefaultSetting.Update]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public void UserNotificationUnsubscribeUpdate(ref NotificationSettingUpdate model)
        {
            var sp = new StoredProc<NotificationSettingUpdate>().HasName("[sp.UserNotificationUnsubscribe.UpdateBulk]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

    }
}
