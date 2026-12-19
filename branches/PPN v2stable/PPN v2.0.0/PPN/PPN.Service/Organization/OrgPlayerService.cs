using System;
using System.Data;
using System.Data.SqlClient;
using CodeFirstStoredProcs;
using PPN.Entities;
using PPN.Entities.StoredProcedures.Models.Lookup;
using PPN.Entities.StoredProcedures.Models.Org;
using PPN.Entities.StoredProcedures.Models.Reports;
using System.Collections.Generic;
using System.Linq;

namespace PPN.Service.Organization
{

    public interface IOrgPlayerService
    {
        OrgPlayerPaginationModel GetOrgPlayer(OrgPlayerInputModel model);

        void CopyPlayersToSeason(int seasonId, string playerIds, int requestingUserId, ref string msgType, ref string msgText);
        void CopyPlayersToOrganization(int fromOrgId, int toOrgId, string userIds, int requestingUserId, ref string msgType, ref string msgText);

        void UpdateUserStatus(ref OrgPlayerStatusUpdateModel model);
        void SeasonPlayerRemove(ref SeasonPlayerRemoveModel model);

        void OrgPlayerNotesUpdate(int playerId, string notes, int requestingUserId, ref string msgType,
            ref string msgText);


        void OrgPlayerNotesUpdate(ref OrgPlayerNoteUpdateModel model);
        List<OrgPlayerNoteModel> GetOrgPlayerNote(OrgPlayerNoteGetInputModel input);

        IList<ContractStatusPlayerCountModel> GetContractStatusWiseOrgPlayerCount(int orgId, int requestingUserId);
        void PlayerInsertByCoach(ref InsertPlayerByCoachModel input);
        TryoutReportPlayerModel PlayerDetailsofTryout(Int64 eventMetaId, int userId, int requestingUserId);
        void OrgPlayerUpdate(ref OrgPlayerUpdateInputModel model);
        OrgPlayerInvitedModel GetOrgPlayerByInviteId(string inviteGuid);
        void OrgPlayerRankUpdate(ref OrgPlayerRankUpdateModel model);
        List<PlayerOrganizationsModel> PlayerOrganizationsGet(int userId, int requestingUserId,string rootUrl="");

        void PlayerToSeasonTeam(ref PlayerToSeasonteamUpdateModel model);




    }


    public class OrgPlayerService : IOrgPlayerService
    {
        private readonly PPNContextSp _ppnStoredProcs;
        public OrgPlayerService()
        {
            _ppnStoredProcs = new PPNContextSp();
        }

        public OrgPlayerPaginationModel GetOrgPlayer(OrgPlayerInputModel model)
        {
            var sp = new StoredProc<OrgPlayerInputModel>(typeof(OrgPlayerModel), typeof(Pagination)).HasName("[sp.OrgPlayer.Get]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var orgP = new OrgPlayerPaginationModel
            {
                Players = rl.ToList<OrgPlayerModel>(),
                Pagination = paginationItm
            };
            return orgP;
        }

        public void OrgPlayerNotesUpdate(int playerId, string notes, int requestingUserId, ref string msgType, ref string msgText)
        {
            var p = new SqlParameter[5];
            p[0] = new SqlParameter("@PlayerId", playerId);
            p[1] = new SqlParameter("@Notes", notes);
            p[2] = new SqlParameter("@RequestingUserId", requestingUserId);

            p[3] = new SqlParameter("@MsgType", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };
            p[4] = new SqlParameter("@MsgText", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };
            var sp = new StoredProc("[sp.OrgPlayerNotes.Update]");
            _ppnStoredProcs.ExecSp(sp, p);
            msgType = p[3].Value.ToString();
            msgText = p[4].Value.ToString();
        }

        public void OrgPlayerNotesUpdate(ref OrgPlayerNoteUpdateModel model)
        {
            var sp = new StoredProc<OrgPlayerNoteUpdateModel>().HasName("[sp.OrgPlayerNote.Update]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public List<OrgPlayerNoteModel> GetOrgPlayerNote(OrgPlayerNoteGetInputModel input)
        {
            var sp = new StoredProc<OrgPlayerNoteGetInputModel>(typeof(OrgPlayerNoteModel), typeof(Pagination)).HasName("[sp.OrgPlayerNote.Get]");
            var rl = _ppnStoredProcs.ExecSp(sp, input);
            return rl.ToList<OrgPlayerNoteModel>();
        }
        public void CopyPlayersToSeason(int seasonId, string playerIds, int requestingUserId, ref string msgType, ref string msgText)
        {
            var p = new SqlParameter[5];
            p[0] = new SqlParameter("@SeasonId", seasonId);
            p[1] = new SqlParameter("@PlayerIds", playerIds);
            p[2] = new SqlParameter("@RequestingUserId", requestingUserId);

            p[3] = new SqlParameter("@MsgType", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };
            p[4] = new SqlParameter("@MsgText", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };
            var sp = new StoredProc("[sp.SeasonPlayer.UpdateBulk]");
            _ppnStoredProcs.ExecSp(sp, p);
            msgType = p[3].Value.ToString();
            msgText = p[4].Value.ToString();
        }

        public void CopyPlayersToOrganization(int fromOrgId, int toOrgId, string userIds, int requestingUserId, ref string msgType, ref string msgText)
        {
            var p = new SqlParameter[6];
            p[0] = new SqlParameter("@FromOrgId", fromOrgId);
            p[1] = new SqlParameter("@ToOrgId", toOrgId);
            p[2] = new SqlParameter("@UserIds", userIds);
            p[3] = new SqlParameter("@RequestingUserId", requestingUserId);

            p[4] = new SqlParameter("@MsgType", SqlDbType.VarChar, 20)
            {
                Direction = ParameterDirection.Output
            };
            p[5] = new SqlParameter("@MsgText", SqlDbType.VarChar, 500)
            {
                Direction = ParameterDirection.Output
            };
            var sp = new StoredProc("[Sp.OrgPlayerMove]");
            _ppnStoredProcs.ExecSp(sp, p);
            msgType = p[4].Value.ToString();
            msgText = p[5].Value.ToString();
        }

        public void UpdateUserStatus(ref OrgPlayerStatusUpdateModel model)
        {
            var sp = new StoredProc<OrgPlayerStatusUpdateModel>().HasName("[sp.OrgPlayerStatus.Update]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public void SeasonPlayerRemove(ref SeasonPlayerRemoveModel model)
        {
            var sp = new StoredProc<SeasonPlayerRemoveModel>().HasName("[sp.SeasonPlayer.Remove]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public IList<ContractStatusPlayerCountModel> GetContractStatusWiseOrgPlayerCount(int orgId, int requestingUserId)
        {
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@OrgId", orgId);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            var sp = new StoredProc("[sp.OrgPlayer.ContractStatusWiseCount]", typeof(ContractStatusPlayerCountModel));
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<ContractStatusPlayerCountModel>();
        }


        public void PlayerInsertByCoach(ref InsertPlayerByCoachModel input)
        {
            var sp = new StoredProc<InsertPlayerByCoachModel>().HasName("[sp.PlayerAddedByCoach]");
            _ppnStoredProcs.ExecSp(sp, input);
        }


        public TryoutReportPlayerModel PlayerDetailsofTryout(Int64 eventMetaId, int userId, int requestingUserId)
        {
            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@EventMetaId", eventMetaId);
            p[1] = new SqlParameter("@UserId", userId);
            p[2] = new SqlParameter("@RequestingUserId", requestingUserId);

            var sp = new StoredProc("[rep.PlayerPerformanceforTryouts]", typeof(TryoutReportPlayerModel));
            var rl = _ppnStoredProcs.ExecSp(sp, 3000, p);
            var output = rl.ToList<TryoutReportPlayerModel>();
            return output.FirstOrDefault();
        }

        public void OrgPlayerUpdate(ref OrgPlayerUpdateInputModel model)
        {
            var sp = new StoredProc<OrgPlayerUpdateInputModel>().HasName("[sp.OrgPlayer.Update]");
            _ppnStoredProcs.ExecSp(sp, model);
        }


        public OrgPlayerInvitedModel GetOrgPlayerByInviteId(string inviteGuid)
        {
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@InvitationGuid", inviteGuid);
            var sp = new StoredProc("[sp.OrgPlayer.GetByInviteId]", typeof(OrgPlayerInvitedModel));
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<OrgPlayerInvitedModel>().FirstOrDefault();
        }

        public void OrgPlayerRankUpdate(ref OrgPlayerRankUpdateModel model)
        {
            var sp = new StoredProc<OrgPlayerRankUpdateModel>().HasName("[sp.OrgPlayerRank.Update]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public List<PlayerOrganizationsModel> PlayerOrganizationsGet(int userId, int requestingUserId, string rootUrl)
        {
            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@UserId", userId);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[2] = new SqlParameter("@RootURL", rootUrl);
            var sp = new StoredProc("[sp.PlayerOrganizations.Get]", typeof(PlayerOrganizationsModel));
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<PlayerOrganizationsModel>().ToList();
        }

        public void PlayerToSeasonTeam(ref PlayerToSeasonteamUpdateModel model)
        {
            var sp = new StoredProc<PlayerToSeasonteamUpdateModel>().HasName("[sp.SeasonTeam.Join]");
            _ppnStoredProcs.ExecSp(sp, model);
        }
    }
}
