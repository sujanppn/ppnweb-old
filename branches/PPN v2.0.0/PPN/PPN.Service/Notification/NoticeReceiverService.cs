using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using CodeFirstStoredProcs;
using PPN.Entities;
using PPN.Entities.Models.Notification;
using PPN.Entities.StoredProcedures.Models;
using PPN.Entities.StoredProcedures.Models.Lookup;

namespace PPN.Service.Notification
{
    public interface INoticeReceiverService //: IService<NoticeReceiver>
    {


        //NotificationPagination Get(int userId, int pageNumber, int pageSize);
        NotificationPagination Get(NotificationGetModel model);
        int GetUnreadNotificationCount(string userName);
        int GetUnreadNotificationCountSp(string userName);
        Dictionary<string, int> GetNotificationCountForNames(string[] userNames);
        Dictionary<string, int> GetNotificationCountForIds(int[] userIds);
        bool MarkNotificationAsRead(int[] notificationIds, int userId);
        void DeleteNotification(int[] notificationIds, int userId);
        void DeleteAllNotification(int userId, int requestingUserId);
        Dictionary<string, int> AddNotification(int messageFrom, int? messageTo, string notifReceivers, string messageCategory, string shortMessage, string messageDetail, DateTime? emailOn, string msgFromType, string msgToType, string url, string messageDetailMobile, string module, string action, ref string msgType, ref string msgText);
        NotificationDetailModel GetNotificationById(int notificationId);
    }
    public class NoticeReceiverService : INoticeReceiverService

    // public class NoticeReceiverService : Service<NoticeReceiver>, INoticeReceiverService
    {
        private readonly PPNContextSp _ppnStoredProcs;

        public NoticeReceiverService()
        {
            _ppnStoredProcs = new PPNContextSp();
        }
        //public NoticeReceiverService(IRepositoryAsync<NoticeReceiver> repository)
        //    : base(repository)
        //{
        //    _ppnStoredProcs = new PPNContextSp();
        //}

        //public NotificationPagination Get(int userId, int pageNumber, int pageSize)
        //{
        //    var p = new SqlParameter[3];
        //    p[0] = new SqlParameter("@UserId", userId);
        //    p[1] = new SqlParameter("@PageNumber", pageNumber);
        //    p[2] = new SqlParameter("@PageSize", pageSize);
        //    var sp = new StoredProc("[sp.Notification.Get]", typeof(NotificationModel), typeof(Pagination));
        //    var rl = _ppnStoredProcs.ExecSp(sp, p);
        //    var paginationList = rl.ToList<Pagination>();
        //    Pagination paginationItm = null;
        //    if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
        //    var orgP = new NotificationPagination
        //    {
        //        Notification = rl.ToList<NotificationModel>(),
        //        Pagination = paginationItm
        //    };
        //    return orgP;
        //    //var sp = new StoredProc<ActivityBuilderSearchInputModel>(typeof(ActivityLookup), typeof(Pagination)).HasName("[sp.ActivityBuilder.GetLookupList]");

        //}

        public NotificationPagination Get(NotificationGetModel model)
        {
            var sp = new StoredProc<NotificationGetModel>(typeof(NotificationModel), typeof(Pagination)).HasName("[sp.Notification.Get]");
            var rl = _ppnStoredProcs.ExecSp(sp, 600, model);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var orgP = new NotificationPagination
            {
                Notification = rl.ToList<NotificationModel>(),
                Pagination = paginationItm
            };
            return orgP;
        }

        public int GetUnreadNotificationCount(string userName)
        {
            try
            {
                var p = new SqlParameter[1];
                p[0] = new SqlParameter("@UserNames", userName);
                var sb = new StoredProc("[sp.Notification.Unread.Count]", typeof(NotificationCountModel));
                var rl = _ppnStoredProcs.ExecSp(sb, p);
                var returnObj = rl.ToList<NotificationCountModel>().FirstOrDefault();
                if (returnObj != null)
                    return returnObj.UnreadCount;
            }
            catch (Exception)
            {
            }

            return 0;
            //return Query(x => x.DeletedDate == null && x.ReadOn == null && x.UserInfo.UserName == userName && (x.Notification.ValidTo < DateTime.UtcNow || x.Notification.ValidTo == null)).Select().Count();
        }

        public int GetUnreadNotificationCountSp(string userName)
        {
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@UserName", userName);
            p[1] = new SqlParameter("@CountValue", SqlDbType.Int)
            {
                Direction = ParameterDirection.Output
            };

            var sb = new StoredProc("[sp.NotificationCount.Get]");
            _ppnStoredProcs.ExecSp(sb, p);
            return int.Parse(p[1].Value.ToString());
        }

        public Dictionary<string, int> GetNotificationCountForNames(string[] userNames)
        {
            var result = new Dictionary<string, int>();
            try
            {
                var p = new SqlParameter[1];
                p[0] = new SqlParameter("@UserNames", string.Join(",", userNames));
                var sb = new StoredProc("[sp.Notification.Unread.Count]", typeof(NotificationCountModel));
                var rl = _ppnStoredProcs.ExecSp(sb, p);
                var returnObj = rl.ToList<NotificationCountModel>().ToList();
                foreach (var item in returnObj)
                {
                    result.Add(item.UserName, item.UnreadCount);
                }
            }
            catch (Exception)
            {

            }

            return result;


            /*
            var query = Query(x => x.DeletedDate == null && userNames.Contains(x.UserInfo.UserName)).Select(x => new DateSelectModel { Name = x.UserInfo.UserName, Value = x.ReadOn }).ToList();

            var distinctUsers = query.Select(x => x.Name).Distinct();
            var result = new Dictionary<string, int>();
            foreach (var user in distinctUsers)
            {
                var count = query.Count(x => x.Name == user && x.Value == null);
                result.Add(user, count);
            }
            return result;*/

        }

        public Dictionary<string, int> GetNotificationCountForIds(int[] userIds)
        {
            var result = new Dictionary<string, int>();
            try
            {
                var p = new SqlParameter[1];
                p[0] = new SqlParameter("@UserIds", string.Join(",", userIds));
                var sb = new StoredProc("[sp.Notification.Unread.Count]", typeof(NotificationCountModel));
                var rl = _ppnStoredProcs.ExecSp(sb, p);
                var returnObj = rl.ToList<NotificationCountModel>().ToList();
                foreach (var item in returnObj)
                {
                    result.Add(item.UserName, item.UnreadCount);
                }
            }
            catch (Exception)
            {

            }

            return result;
            //var query = Query(x => x.DeletedDate == null && userIds.Contains(x.UserId ?? 0)).Select(x => new DateSelectModel { Name = x.UserInfo.UserName, Value = x.ReadOn }).ToList();

            //var distinctUsers = query.Select(x => x.Name).Distinct();
            //var result = new Dictionary<string, int>();
            //foreach (var user in distinctUsers)
            //{
            //    var count = query.Count(x => x.Name == user && x.Value == null);
            //    result.Add(user, count);
            //}
            //return result;
        }

        public bool MarkNotificationAsRead(int[] notificationIds, int userId)
        {

            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@UserId", userId);
            p[1] = new SqlParameter("@NotificationIds", string.Join(",", notificationIds));
            var sb = new StoredProc("[sp.UserNotification.MarkAsRead]");
            _ppnStoredProcs.ExecSp(sb, p);
            return true;
            //var result = false;
            //var query = Query(x => x.UserId == userId && notificationIds.Contains(x.NotificationId ?? 0) && x.ReadOn == null).Select().ToList();

            //foreach (var item in query)
            //{
            //    item.ReadOn = DateTime.UtcNow;
            //    Update(item);
            //    result = true;
            //}
            //return result;
        }

        public void DeleteNotification(int[] notificationIds, int userId)
        {

            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@UserId", userId);
            p[1] = new SqlParameter("@NotificationIds", string.Join(",", notificationIds));
            var sb = new StoredProc("[sp.UserNotification.Delete]");
            _ppnStoredProcs.ExecSp(sb, p);

            /*
            var query = Query(x => x.UserId == userId && notificationIds.Contains(x.NotificationId ?? 0)).Select().ToList();

            foreach (var item in query)
            {
                Delete(item);
            }*/
        }

        public void DeleteAllNotification(int userId, int requestingUserId)
        {
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@UserId", userId);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);

            var sb = new StoredProc("[sp.NoticeReceiver.Delete]");
            _ppnStoredProcs.ExecSp(sb, p);
        }

        public Dictionary<string, int> AddNotification(int messageFrom, int? messageTo, string notifReceivers, string messageCategory, string shortMessage, string messageDetail, DateTime? emailOn, string msgFromType, string msgToType, string url, string messageDetailMobile, string module, string action, ref string msgType, ref string msgText)
        {
            var p = new SqlParameter[17];
            p[0] = new SqlParameter("@MessageFrom", messageFrom);
            p[1] = new SqlParameter("@MessageTo", messageTo);
            p[2] = new SqlParameter("@UserIdArray", notifReceivers);
            p[3] = new SqlParameter("@MessageCategory", messageCategory);
            p[4] = new SqlParameter("@ShortMessage", shortMessage);
            p[5] = new SqlParameter("@MessageDetail", messageDetail);
            p[6] = new SqlParameter("@EmailOn", emailOn);
            p[7] = new SqlParameter("@FromType", msgFromType);
            p[8] = new SqlParameter("@ToType", msgToType);
            p[9] = new SqlParameter("@Url", url);
            p[10] = new SqlParameter("@MessageDetailMobile", messageDetailMobile);
            p[11] = new SqlParameter("@Module", module);
            p[12] = new SqlParameter("@Action", action);
            p[13] = new SqlParameter("@ReceiveUserCounts", true);
            p[14] = new SqlParameter("@MsgType", SqlDbType.VarChar, 20)
            {
                Direction = ParameterDirection.Output
            };
            p[15] = new SqlParameter("@MsgText", SqlDbType.VarChar, 5000)
            {
                Direction = ParameterDirection.Output
            };
            p[16] = new SqlParameter("@RequestingUserId", messageFrom);
            var sb = new StoredProc("[sp.NoticeReceiver.Add]", typeof(NameCountSelectModel));
            var rl = _ppnStoredProcs.ExecSp(sb, p);
            msgType = p[14].Value.ToString();
            msgText = p[15].Value.ToString();
            var returnObj = rl.ToList<NameCountSelectModel>();
            if (returnObj.Count == 1 && returnObj.Any(x => x.Name == "0"))
            {
                return new Dictionary<string, int>();
            }
            return returnObj.ToDictionary(x => x.Name, x => x.Count);
        }

        public NotificationDetailModel GetNotificationById(int notificationId)
        {
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@NotificationId", notificationId);
            var sp = new StoredProc("[sp.Notification.GetDetail]", typeof(NotificationDetailModel));
            var rl = _ppnStoredProcs.ExecSp(sp, 600, p);
            return rl.ToList<NotificationDetailModel>().FirstOrDefault();
        }
    }
}
