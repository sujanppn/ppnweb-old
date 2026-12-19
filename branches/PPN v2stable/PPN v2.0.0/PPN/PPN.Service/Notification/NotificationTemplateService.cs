using CodeFirstStoredProcs;
using PPN.Entities;
using PPN.Entities.StoredProcedures.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using PPN.Entities.StoredProcedures.Notification;

namespace PPN.Service.Notification
{
    public interface INotificationTemplateService
    {
        NotificationTemplateEntModel GetNotificationTemplateByCode(string code, int? notificationTemplateId = null);

        List<int> GetNoticeReceivers(int organizationId, int senderUserId, string receiversShortName);
        List<int> GetNoticeReceiversV2(int organizationId, int senderUserId, string receivers);
        List<IdEmailArrayModel> GetNoticeReceiversByCoachId(int coachId, int senderUserId, string receiversShortName);
        List<int> GetNoticeReceiversByPlayerId(int playerId, int senderUserId, string receiversShortName);
        List<int> GetNoticeReceiversBySeasonTeamId(int seasonTeamId, int senderUserId, string receiversShortName);
        List<IdEmailArrayModel> GetNoticeReceiversByCoachIdV2(int coachId, int senderUserId, string receiversShortName);
        List<int> GetNoticeReceiversByPlayerIdV2(int playerId, int senderUserId, string receiversShortName);
        List<int> GetNoticeReceiversBySeasonTeamIdV2(int seasonTeamId, int senderUserId, string receiversShortName);
    }

    public class NotificationTemplateService : INotificationTemplateService
    {
        private readonly PPNContextSp _ppnStoredProcs;

        public NotificationTemplateService()
        {
            _ppnStoredProcs = new PPNContextSp();
        }

        public NotificationTemplateEntModel GetNotificationTemplateByCode(string code, int? notificationTemplateId = null)
        {
            StoredProc spGetNotificationTemplate = new StoredProc("[sp.NotificationTemplate.Get]", typeof(NotificationTemplateEntModel));
            var p = new System.Data.SqlClient.SqlParameter[2];
            p[0] = new System.Data.SqlClient.SqlParameter("@NotificationTemplateId", notificationTemplateId);
            p[1] = new System.Data.SqlClient.SqlParameter("@Code", code);
            var rl = _ppnStoredProcs.ExecSp(spGetNotificationTemplate, p);
            var template = rl.ToList<NotificationTemplateEntModel>().FirstOrDefault();
            if (template != null)
            {
                template.Recipients = template.Recipients ?? string.Empty;
            }
            return template;
        }

        public List<int> GetNoticeReceivers(int organizationId, int senderUserId, string receivers)
        {
            StoredProc spGetNotificeReceivers = new StoredProc("[sp.OrgNoticeReceivers.Get]", typeof(IdEmailArrayModel));
            var p = new System.Data.SqlClient.SqlParameter[3];
            p[0] = new System.Data.SqlClient.SqlParameter("@OrganizationId", organizationId);
            p[1] = new System.Data.SqlClient.SqlParameter("@SenderUserId", senderUserId);
            p[2] = new System.Data.SqlClient.SqlParameter("@Receivers", receivers);
            var rl = _ppnStoredProcs.ExecSp(spGetNotificeReceivers, p);
            List<IdEmailArrayModel> results = rl.ToList<IdEmailArrayModel>().ToList();
            return results.Select(x => x.Id).ToList();
        }

        public List<int> GetNoticeReceiversV2(int organizationId, int senderUserId, string receivers)
        {
            StoredProc spGetNotificeReceivers = new StoredProc("[sp.OrgNoticeReceivers.Get_v2]", typeof(NotificationCoachGetListModel));
            var p = new System.Data.SqlClient.SqlParameter[3];
            p[0] = new System.Data.SqlClient.SqlParameter("@OrganizationId", organizationId);
            p[1] = new System.Data.SqlClient.SqlParameter("@SenderUserId", senderUserId);
            p[2] = new System.Data.SqlClient.SqlParameter("@Receivers", receivers);
            var rl = _ppnStoredProcs.ExecSp(spGetNotificeReceivers, p);
            
            return rl.ToList<NotificationCoachGetListModel>().Where(x => x.BlockPushNotification == false).Select(x => x.UserId).ToList();
        }

        public List<IdEmailArrayModel> GetNoticeReceiversByCoachId(int coachId, int senderUserId, string receiversShortName)
        {
            StoredProc spGetNotificeReceivers = new StoredProc("[sp.OrgNoticeReceivers.Get]", typeof(IdEmailArrayModel));
            var p = new System.Data.SqlClient.SqlParameter[3];
            p[0] = new System.Data.SqlClient.SqlParameter("@CoachId", coachId);
            p[1] = new System.Data.SqlClient.SqlParameter("@SenderUserId", senderUserId);
            p[2] = new System.Data.SqlClient.SqlParameter("@Receivers", receiversShortName);
            var rl = _ppnStoredProcs.ExecSp(spGetNotificeReceivers, p);
            List<IdEmailArrayModel> results = rl.ToList<IdEmailArrayModel>().ToList();
            return results;
        }

        public List<IdEmailArrayModel> GetNoticeReceiversByCoachIdV2(int coachId, int senderUserId, string receiversShortName)
        {
            StoredProc spGetNotificeReceivers = new StoredProc("[sp.OrgNoticeReceivers.Get_v2]", typeof(NotificationCoachGetListModel));
            var p = new System.Data.SqlClient.SqlParameter[3];
            p[0] = new System.Data.SqlClient.SqlParameter("@CoachId", coachId);
            p[1] = new System.Data.SqlClient.SqlParameter("@SenderUserId", senderUserId);
            p[2] = new System.Data.SqlClient.SqlParameter("@Receivers", receiversShortName);
            var rl = _ppnStoredProcs.ExecSp(spGetNotificeReceivers, p);
            List<NotificationCoachGetListModel> results = rl.ToList<NotificationCoachGetListModel>().ToList();
            return results.Where(x => x.BlockPushNotification == false).Select(x => new IdEmailArrayModel() {
                Id = x.UserId,
                Email = x.UserEmail
            }).ToList();
        }

        public List<int> GetNoticeReceiversByPlayerId(int playerId, int senderUserId, string receiversShortName)
        {
            StoredProc spGetNotificeReceivers = new StoredProc("[sp.OrgNoticeReceivers.Get]", typeof(IdEmailArrayModel));
            var p = new System.Data.SqlClient.SqlParameter[3];
            p[0] = new System.Data.SqlClient.SqlParameter("@PlayerId", playerId);
            p[1] = new System.Data.SqlClient.SqlParameter("@SenderUserId", senderUserId);
            p[2] = new System.Data.SqlClient.SqlParameter("@Receivers", receiversShortName);
            var rl = _ppnStoredProcs.ExecSp(spGetNotificeReceivers, p);
            List<IdEmailArrayModel> results = rl.ToList<IdEmailArrayModel>().ToList();
            return results.Select(x => x.Id).ToList();
        }

        public List<int> GetNoticeReceiversByPlayerIdV2(int playerId, int senderUserId, string receiversShortName)
        {
            StoredProc spGetNotificeReceivers = new StoredProc("[sp.OrgNoticeReceivers.Get_v2]", typeof(NotificationCoachGetListModel));
            var p = new System.Data.SqlClient.SqlParameter[3];
            p[0] = new System.Data.SqlClient.SqlParameter("@PlayerId", playerId);
            p[1] = new System.Data.SqlClient.SqlParameter("@SenderUserId", senderUserId);
            p[2] = new System.Data.SqlClient.SqlParameter("@Receivers", receiversShortName);
            var rl = _ppnStoredProcs.ExecSp(spGetNotificeReceivers, p);
            List<NotificationCoachGetListModel> results = rl.ToList<NotificationCoachGetListModel>().ToList();
            return results.Where(x => x.BlockPushNotification == false).Select(x => x.UserId).ToList();
        }

        public List<int> GetNoticeReceiversBySeasonTeamId(int seasonTeamId, int senderUserId, string receiversShortName)
        {
            StoredProc spGetNotificeReceivers = new StoredProc("[sp.OrgNoticeReceivers.Get]", typeof(IdEmailArrayModel));
            var p = new System.Data.SqlClient.SqlParameter[3];
            p[0] = new System.Data.SqlClient.SqlParameter("@TeamId", seasonTeamId);
            p[1] = new System.Data.SqlClient.SqlParameter("@SenderUserId", senderUserId);
            p[2] = new System.Data.SqlClient.SqlParameter("@Receivers", receiversShortName);
            var rl = _ppnStoredProcs.ExecSp(spGetNotificeReceivers, p);
            List<IdEmailArrayModel> results = rl.ToList<IdEmailArrayModel>().ToList();
            return results.Select(x => x.Id).ToList();
        }

        public List<int> GetNoticeReceiversBySeasonTeamIdV2(int seasonTeamId, int senderUserId, string receiversShortName)
        {
            StoredProc spGetNotificeReceivers = new StoredProc("[sp.OrgNoticeReceivers.Get_v2]", typeof(NotificationCoachGetListModel));
            var p = new System.Data.SqlClient.SqlParameter[3];
            p[0] = new System.Data.SqlClient.SqlParameter("@TeamId", seasonTeamId);
            p[1] = new System.Data.SqlClient.SqlParameter("@SenderUserId", senderUserId);
            p[2] = new System.Data.SqlClient.SqlParameter("@Receivers", receiversShortName);
            var rl = _ppnStoredProcs.ExecSp(spGetNotificeReceivers, p);
            List<NotificationCoachGetListModel> results = rl.ToList<NotificationCoachGetListModel>().ToList();
            return results.Where(x => x.BlockPushNotification == false).Select(x => x.UserId).ToList();
        }
    }
}
