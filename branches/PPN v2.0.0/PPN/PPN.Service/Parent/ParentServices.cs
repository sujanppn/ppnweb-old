using CodeFirstStoredProcs;
using PPN.Entities;
using PPN.Entities.Models.User;
using PPN.Entities.StoredProcedures.Models;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Text;
using System.Threading.Tasks;


namespace PPN.Service.Parent
{

    public interface IParentServices
    {
        void ParentPlayersGetJson(int userId, ref string lookupJson);
        void ParentPlayerMap(ref ParentPlayerMapRequestModel model);
        List<ParentPlayerMapedModel> ListOfParentPlayerMap(int requestingUserId, string requestedBy);
        void ParentPlayerMapCancel(int requestingUserId, int mapId, ref ParentPlayerMapCancelModel model);
        void ParentToPlayerRequest(ref ParentPlayerMapRequestModel model);
        void PlayerParentMapAccept(ref PlayerParentMapAcceptModel model);
        void ParentPlayerMapJoin(ref ParentPlayerMapJoin model);
        void RemoveParentMappedByPlayer(ref RemoveParentMappedModel model);
        List<FamilyGuardian> GetNotificationReceivingGuardiansUsingUserId(int userId);
    }
    public class ParentServices : IParentServices
    {
        private readonly PPNContextSp _ppnStoredProcs;
        public ParentServices()
        {
            _ppnStoredProcs = new PPNContextSp();
        }

        public void ParentPlayerMap(ref ParentPlayerMapRequestModel model)
        {
            //var sp = new StoredProc("[sp.UserNotificationSettingList.Get]", typeof(UserNotificationListModel));
            //var p = new SqlParameter[3];
            //p[0] = new SqlParameter("@OrganizationId", orgId);
            //p[1] = new SqlParameter("@UserId", userId);
            //p[2] = new SqlParameter("@RequestingUserId", requestingUserId);
            //var rl = _ppnStoredProcs.ExecSp(sp, p);
            //var data = rl.ToList<UserNotificationListModel>().ToList();
            //return data;
            //var sp = new StoredProc<ParentPlayerMapModel>().HasName("[sp.ParentPlayerMap.Join]");

            var sp = new StoredProc<ParentPlayerMapRequestModel>().HasName("[sp.ParentPlayerMap.Request]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public List<ParentPlayerMapedModel> ListOfParentPlayerMap(int requestingUserId, string requestedBy)
        {
            var sp = new StoredProc("[sp.Parent.GetChildList]", typeof(ParentPlayerMapedModel));
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[1] = new SqlParameter("@RequestedBy", requestedBy);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            var data = rl.ToList<ParentPlayerMapedModel>().ToList();
            return data;
        }

        public void ParentPlayerMapCancel(int requestingUserId, int mapId, ref ParentPlayerMapCancelModel model)
        {
            var sp = new StoredProc<ParentPlayerMapCancelModel>().HasName("[sp.ParentPlayerMap.JoinCancel]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public void ParentToPlayerRequest(ref ParentPlayerMapRequestModel model)
        {
            var sp = new StoredProc<ParentPlayerMapRequestModel>().HasName("[sp.ParentPlayerMap.Request]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public void PlayerParentMapAccept(ref PlayerParentMapAcceptModel model)
        {
            var sp = new StoredProc<PlayerParentMapAcceptModel>().HasName("[sp.ParentPlayerMap.Accept]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public void ParentPlayerMapJoin(ref ParentPlayerMapJoin model)
        {
            var sp = new StoredProc<ParentPlayerMapJoin>().HasName("[sp.ParentPlayerMap.Join]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public void ParentPlayersGetJson(int userId, ref string lookupJson)
        {
            var sp = new StoredProc("[sp.Parent.PlayersGetJson]");
            if (lookupJson == null) throw new ArgumentNullException("lookupJson");
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@ParentUserId", userId);
            p[1] = new SqlParameter("@LookupJSON", SqlDbType.VarChar, 800000);
            p[1].Direction = ParameterDirection.Output;
            _ppnStoredProcs.ExecSp(sp, p);
            lookupJson = p[1].Value.ToString();
        }

        public void RemoveParentMappedByPlayer(ref RemoveParentMappedModel model)
        {
            var sp = new StoredProc<RemoveParentMappedModel>().HasName("[Sp.RemoveParentMapped]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public List<FamilyGuardian> GetNotificationReceivingGuardiansUsingUserId(int userId)
        {
            var sp = new StoredProc("[sp.GetNotificationReceivingParentsUsingUserId]", typeof(FamilyGuardian));
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@UserId", userId);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            var data = rl.ToList<FamilyGuardian>().ToList();
            return data;
        }

    }
}
