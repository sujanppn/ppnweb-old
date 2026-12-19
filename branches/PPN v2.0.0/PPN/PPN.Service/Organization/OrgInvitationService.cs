using CodeFirstStoredProcs;
using PPN.Entities;
using PPN.Entities.Models.Organization;
using PPN.Entities.StoredProcedures.Notification;
using Repository.Pattern.Repositories;
using Service.Pattern;
using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Service.Organization
{
    public interface IOrgInvitationService : IService<OrgInvitation>
    {
        IEnumerable<OrgInvitationEntModel> GetOrgPendingInvitations(int userId, string rootUrl);
        IEnumerable<InvitationCount> GetBulkPendingInvitationCount(string userEmails);
        InvitationCount GetPendingInvitationCount(int userId);
        InvitationCount GetPendingInvitationCount(string userName);
        InvitationCount MarkInvitationAsAccepted(string invitationGuids, string userName);
        InvitationCount MarkInvitationAsRejected(Guid invitationGuid, string userName);
        void DelOrgInvitation(int invitationId, string userName, out string msgType, out string msgText);
    }

    public class OrgInvitationService : Service<OrgInvitation>, IOrgInvitationService
    {
        private readonly PPNContextSp _ppnStoredProcs;

        public OrgInvitationService(IRepositoryAsync<OrgInvitation> repository)
            : base(repository)
        {
            _ppnStoredProcs = new PPNContextSp();
        }

        public IEnumerable<OrgInvitationEntModel> GetOrgPendingInvitations(int userId, string rootUrl)
        {
            StoredProc sp_GetOrgJoinInvites = new StoredProc("[sp.OrgInvitation.GetMine]", typeof(OrgInvitationEntModel));

            System.Data.SqlClient.SqlParameter[] p = new System.Data.SqlClient.SqlParameter[2];
            p[0] = new System.Data.SqlClient.SqlParameter("@UserId", userId);
            p[1] = new System.Data.SqlClient.SqlParameter("@RootUrl", rootUrl);

            var rl = _ppnStoredProcs.ExecSp(sp_GetOrgJoinInvites, p);

            return rl.ToList<OrgInvitationEntModel>();
        }

        public InvitationCount GetPendingInvitationCount(int userId)
        {
            StoredProc sp_OrgPendingInvitesCount = new StoredProc("[sp.OrgInvitation.GetCount]", typeof(InvitationCount));

            System.Data.SqlClient.SqlParameter[] p = new System.Data.SqlClient.SqlParameter[1];
            p[0] = new System.Data.SqlClient.SqlParameter("@UserId", userId);

            var rl = _ppnStoredProcs.ExecSp(sp_OrgPendingInvitesCount, p);

            return rl.ToList<InvitationCount>().FirstOrDefault();
        }

        public InvitationCount GetPendingInvitationCount(string userName)
        {
            StoredProc sp_OrgPendingInvitesCount = new StoredProc("[sp.OrgInvitation.GetCount]", typeof(InvitationCount));

            System.Data.SqlClient.SqlParameter[] p = new System.Data.SqlClient.SqlParameter[1];
            p[0] = new System.Data.SqlClient.SqlParameter("@UserName", userName);

            var rl = _ppnStoredProcs.ExecSp(sp_OrgPendingInvitesCount, p);

            return rl.ToList<InvitationCount>().FirstOrDefault();
        }

        public IEnumerable<InvitationCount> GetBulkPendingInvitationCount(string userEmails)
        {
            StoredProc sp_BulkInvitesCount = new StoredProc("[sp.OrgInvitation.GetCountsForUsers]", typeof(InvitationCount));

            System.Data.SqlClient.SqlParameter[] p = new System.Data.SqlClient.SqlParameter[1];
            p[0] = new System.Data.SqlClient.SqlParameter("@UserEmails", userEmails);
            
            var rl = _ppnStoredProcs.ExecSp(sp_BulkInvitesCount, p);

            return rl.ToList<InvitationCount>();
        }

        public InvitationCount MarkInvitationAsAccepted(string invitationGuids, string userName)
        {
            StoredProc sp_MarkInvitationAccepted = new StoredProc("[sp.OrgInvitation.MarkAccepted]", typeof(InvitationCount));

            System.Data.SqlClient.SqlParameter[] p = new System.Data.SqlClient.SqlParameter[2];
            p[0] = new System.Data.SqlClient.SqlParameter("@InvitationGuid", invitationGuids);
            p[1] = new System.Data.SqlClient.SqlParameter("@UserName", userName);

            var rl = _ppnStoredProcs.ExecSp(sp_MarkInvitationAccepted, p);
            return rl.ToList<InvitationCount>().FirstOrDefault();
        }

        public InvitationCount MarkInvitationAsRejected(Guid invitationGuid, string userName)
        {
            StoredProc sp_MarkInvitationRejected = new StoredProc("[sp.OrgInvitation.MarkRejected]", typeof(InvitationCount));

            System.Data.SqlClient.SqlParameter[] p = new System.Data.SqlClient.SqlParameter[2];
            p[0] = new System.Data.SqlClient.SqlParameter("@InvitationGuid", invitationGuid);
            p[1] = new System.Data.SqlClient.SqlParameter("@UserName", userName);

            var rl = _ppnStoredProcs.ExecSp(sp_MarkInvitationRejected, p);
            return rl.ToList<InvitationCount>().FirstOrDefault();
        }

        public void DelOrgInvitation(int invitationId, string userName, out string msgType, out string msgText)
        {
            StoredProc sp_DelInvitation = new StoredProc("[sp.OrgInvitation.Delete]");

            System.Data.SqlClient.SqlParameter[] p = new System.Data.SqlClient.SqlParameter[4];
            p[0] = new System.Data.SqlClient.SqlParameter("@InvitationId", invitationId);
            p[1] = new System.Data.SqlClient.SqlParameter("@UserName", userName);
            p[2] = new System.Data.SqlClient.SqlParameter("@MsgType", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };
            p[3] = new System.Data.SqlClient.SqlParameter("@MsgText", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };
            var rl = _ppnStoredProcs.ExecSp(sp_DelInvitation, p);
            msgType = p[2].Value.ToString();
            msgText = p[3].Value.ToString();

            return;
        }
    }
}
