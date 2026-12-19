using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using CodeFirstStoredProcs;
using PPN.Entities;
using PPN.Entities.StoredProcedures.Models.GameManagement;
using PPN.Entities.StoredProcedures.Models.Org;

namespace PPN.Service.GameManagement
{
    public interface IGameManagementService
    {
        GameRosterScoreAndUmpireInfoModel GetGameRosterTeamScore(int eventMetaId, int userId, string orderList, string rootUrl = "");

        List<OrgGameCoachModel> GameRosterCoachAssigned(int eventMetaId, int requestingUserId, string rootUrl = "");
        void GameRosterTeamScoreUpdate(ref GameRosterTeamScoreInputModel model);
        void GetGameStatFields(int gameRosterId, int userId, ref string statTypeJson);

        void GetGameStatFieldsPc(int organizationId, int userId, string gameStatFor, ref string statTypeJson);

        void GameRosterPlayerStatUpdate(ref GameRosterPlayerStatInputModel model);
        void SoftballGameRosterPlayerStatUpdate(ref SoftballGameRosterPlayerStatInputModel model);

        GmBaseballPlayerStatModel GetBaseballGameRosterPlayerStat(GameRosterPlayerGameStatGetInputModel model);
        GmSoftballPlayerStatModel GetSoftballGameRosterPlayerStat(GameRosterPlayerGameStatGetInputModel model);

        List<GmGamePlayersStatModel> GetGamePlayersStat(Int64 gameRosterId, int requestingUserId);

        List<GmBaseballPlayerStatReportModel> PlayerBaseballStatReport(int userId, int requestingUserId, int seasonId = 0);


        List<GmBaseballPlayerStatReportByTeamModel> PlayerProfileBaseballStatByTeam(int seasonTeamId, int userId, int requestingUserId);

        List<GmBaseballOrgStatReportModel> OrganizationBaseballTeamStat(int seasonId, int requestingUserId);

        List<GmBaseballOrgStatReportByTeamModel> OrganizationBaseballStatGameWise(int seasonTeamId, int requestingUserId);

        List<GamePlayerBaseballStat> GamePlayerBaseballStatGet(int GameRosterId, int RequestingUserId);

        GmSoccerPlayerStatModel GetSoccerGameRosterPlayerStat(GameRosterPlayerSoccerGameStatGetInputModel model);

        void SoccerPlayerStatsUpdate(ref SoccerGameRosterPlayerStatInputModel model);

        List<GamePlayerSoccerStat> GamePlayerSoccerStatGet(long GameRosterId, int RequestingUserId);
        List<GmSoccerOrgStatReportModel> OrganizationSoccerTeamStat(int seasonId, int requestingUserId);
        List<GmSoccerPlayerStatReportModel> PlayerSoccerStatReport(int userId, int requestingUserId, int seasonId = 0);
        List<GmSoccerOrgStatReportByTeamModel> OrganizationSoccerStatGameWise(int seasonTeamId, int requestingUserId);
        List<GmSoccerPlayerStatReportByTeamModel> PlayerProfileSoccerStatByTeam(int seasonTeamId, int userId, int requestingUserId);

        //PlayerSeasonTeamStatSummeryBaseball PlayerSeasonTeamStatSummeryBaseballGet(int seasonTeamId, int userId, int requestingUserId);
        //PlayerSeasonTeamStatSummerySoccer PlayerSeasonTeamStatSummerySoccerGet(int seasonTeamId, int userId, int requestingUserId);
        //List<PlayerSeasonTeamStatSoccer> PlayerSeasonTeamStatSoccerGet(int seasonTeamId, int userId, int requestingUserId);
        //List<PlayerSeasonTeamStatBaseball> PlayerSeasonTeamStatBaseballGet(int seasonTeamId, int userId, int requestingUserId);

        PerformanceCenterStatSummaryModel PerformanceCenterStatSummary(string seasonTeamIds, int userId, int requestingUserId);


    }
    public class GameManagementService : IGameManagementService
    {
        private readonly PPNContextSp _ppnStoredProcs;
        public GameManagementService()
        {
            _ppnStoredProcs = new PPNContextSp();
        }
        public GameRosterScoreAndUmpireInfoModel GetGameRosterTeamScore(int eventMetaId, int userId, string orderList,
            string rootUrl = "")
        {
            var spGetNotificeReceivers = new StoredProc("[GM.GMGameStat.GetDetail]", typeof(GameRosterScoreAndUmpireInfoModel), typeof(OrgUmpiresModel), typeof(AssignedEventUmpiresModel));
            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@GameRosterId", eventMetaId);
            p[1] = new SqlParameter("@RequestingUserId", userId);
            p[2] = new SqlParameter("@RootURL", rootUrl);
            var rl = _ppnStoredProcs.ExecSp(spGetNotificeReceivers, p);

            var output = rl.ToList<GameRosterScoreAndUmpireInfoModel>().FirstOrDefault();

            if (output != null)
            {
                output.OrgUmpires = rl.ToList<OrgUmpiresModel>().ToList();
                output.AssignedEventUmpiresDetails = rl.ToList<AssignedEventUmpiresModel>().ToList();

            }

            return output;
        }


        public List<OrgGameCoachModel> GameRosterCoachAssigned(int eventMetaId, int userId, string rootUrl = "")
        {
            var spGetNotificeReceivers = new StoredProc("[sp.GameRosterCoach.Get]", typeof(OrgGameCoachModel));
            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@GameRosterId", eventMetaId);
            p[1] = new SqlParameter("@RequestingUserId", userId);
            p[2] = new SqlParameter("@RootURL", rootUrl);
            var rl = _ppnStoredProcs.ExecSp(spGetNotificeReceivers, p);
            return rl.ToList<OrgGameCoachModel>().ToList();
        }

        public void GameRosterTeamScoreUpdate(ref GameRosterTeamScoreInputModel model)
        {
            var sp = new StoredProc<GameRosterTeamScoreInputModel>().HasName("[GM.GMGameStat.Update]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public void GetGameStatFields(int gameRosterId, int userId, ref string statTypeJson)
        {
            var p = new SqlParameter[3];

            p[0] = new SqlParameter("@GameRosterId", gameRosterId);
            p[1] = new SqlParameter("@RequestingUserId", userId);
            p[2] = new SqlParameter("@StatTypeJson", SqlDbType.VarChar, 80000)
            {
                Direction = ParameterDirection.Output
            };
            var sp = new StoredProc().HasName("[GM.GMGameStatFields.Get]");
            _ppnStoredProcs.ExecSp(sp, p);
            statTypeJson = p[2].Value.ToString();
        }

        public void GetGameStatFieldsPc(int organizationId, int userId, string gameStatFor, ref string statTypeJson)
        {
            var p = new SqlParameter[4];

            p[0] = new SqlParameter("@GameStatFor", gameStatFor);
            p[1] = new SqlParameter("@RequestingUserId", userId);
            p[2] = new SqlParameter("@OrganizationId", organizationId);
            p[3] = new SqlParameter("@StatTypeJson", SqlDbType.VarChar, 80000)
            {
                Direction = ParameterDirection.Output
            };
            var sp = new StoredProc().HasName("[GM.GMGameStatFields_PC.Get]");
            _ppnStoredProcs.ExecSp(sp, p);
            statTypeJson = p[3].Value.ToString();
        }

        // This is for updating Player stat for Baseball game only
        public void GameRosterPlayerStatUpdate(ref GameRosterPlayerStatInputModel model)
        {
            var sp = new StoredProc<GameRosterPlayerStatInputModel>().HasName("[GM.GMBaseballPlayerStat.Update]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        // This is for updating Player stat for Softball game only
        public void SoftballGameRosterPlayerStatUpdate(ref SoftballGameRosterPlayerStatInputModel model)
        {
            var sp = new StoredProc<SoftballGameRosterPlayerStatInputModel>().HasName("[GM.GMSoftballPlayerStat.Update]");
            _ppnStoredProcs.ExecSp(sp, model);
        }


        public GmBaseballPlayerStatModel GetBaseballGameRosterPlayerStat(GameRosterPlayerGameStatGetInputModel model)
        {
            var sp = new StoredProc<GameRosterPlayerGameStatGetInputModel>(typeof(GmBaseballPlayerStatModel)).HasName("[GM.GMBaseballPlayerStat.Get]");
            // _ppnStoredProcs.ExecSp(sp, model);
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            var data = rl.ToList<GmBaseballPlayerStatModel>().FirstOrDefault();
            return data;
        }

        public GmSoftballPlayerStatModel GetSoftballGameRosterPlayerStat(GameRosterPlayerGameStatGetInputModel model)
        {
            var sp = new StoredProc<GameRosterPlayerGameStatGetInputModel>(typeof(GmSoftballPlayerStatModel)).HasName("[GM.GMSoftballPlayerStat.Get]");
            // _ppnStoredProcs.ExecSp(sp, model);
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            var data = rl.ToList<GmSoftballPlayerStatModel>().FirstOrDefault();
            return data;
        }

        public List<GmBaseballPlayerStatReportModel> PlayerBaseballStatReport(int userId, int requestingUserId, int seasonId = 0)
        {
            var p = new SqlParameter[3];

            p[0] = new SqlParameter("@SeasonId", seasonId);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[2] = new SqlParameter("@UserId", userId);

            var sp = new StoredProc("[GM.PlayerProfileBaseballStat.Get]", typeof(GmBaseballPlayerStatReportModel));
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<GmBaseballPlayerStatReportModel>().ToList();

        }


        public List<GmBaseballPlayerStatReportByTeamModel> PlayerProfileBaseballStatByTeam(int seasonTeamId, int userId, int requestingUserId)
        {
            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[1] = new SqlParameter("@UserId", userId);
            p[2] = new SqlParameter("@SeasonTeamId", seasonTeamId);

            var sp = new StoredProc("[GM.PlayerBaseballstatTeamwise.Get]", typeof(GmBaseballPlayerStatReportByTeamModel));
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<GmBaseballPlayerStatReportByTeamModel>().ToList();
        }

        public List<GmBaseballOrgStatReportModel> OrganizationBaseballTeamStat(int seasonId, int requestingUserId)
        {
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@SeasonId", seasonId);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            var sp = new StoredProc("[GM.OrganizationBaseballTeamStat.Get]", typeof(GmBaseballOrgStatReportModel));
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<GmBaseballOrgStatReportModel>().ToList();

        }

        public List<GmBaseballOrgStatReportByTeamModel> OrganizationBaseballStatGameWise(int seasonTeamId, int requestingUserId)
        {
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@SeasonTeamId", seasonTeamId);
            p[1] = new SqlParameter("@requestingUserId", requestingUserId);
            var sp = new StoredProc("[GM.OrganizationBaseballStatGameWise.Get]", typeof(GmBaseballOrgStatReportByTeamModel));
            var result = _ppnStoredProcs.ExecSp(sp, p);
            return result.ToList<GmBaseballOrgStatReportByTeamModel>().ToList();
        }

        public List<GamePlayerBaseballStat> GamePlayerBaseballStatGet(int GameRosterId, int RequestingUserId)
        {
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@GameRosterId", GameRosterId);
            p[1] = new SqlParameter("@RequestingUserId", RequestingUserId);
            var sp = new StoredProc("[GM.GamePlayerBaseballStat.Get]", typeof(GamePlayerBaseballStat));
            var result = _ppnStoredProcs.ExecSp(sp, p);
            return result.ToList<GamePlayerBaseballStat>().ToList();

        }

        public GmSoccerPlayerStatModel GetSoccerGameRosterPlayerStat(GameRosterPlayerSoccerGameStatGetInputModel model)
        {
            var sp = new StoredProc<GameRosterPlayerSoccerGameStatGetInputModel>(typeof(GmSoccerPlayerStatModel)).HasName("[GM.GMSoccerPlayerStat.Get]");
            // _ppnStoredProcs.ExecSp(sp, model);
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            var data = rl.ToList<GmSoccerPlayerStatModel>().FirstOrDefault();
            return data;
        }

        public void SoccerPlayerStatsUpdate(ref SoccerGameRosterPlayerStatInputModel model)
        {
            var sp = new StoredProc<SoccerGameRosterPlayerStatInputModel>().HasName("[GM.GMSoccerPlayerStat.Update]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public List<GamePlayerSoccerStat> GamePlayerSoccerStatGet(long GameRosterId, int RequestingUserId)
        {
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@GameRosterId", GameRosterId);
            p[1] = new SqlParameter("@RequestingUserId", RequestingUserId);
            var sp = new StoredProc("[GM.GamePlayerSoccerStat.Get]", typeof(GamePlayerSoccerStat));
            var result = _ppnStoredProcs.ExecSp(sp, p);
            return result.ToList<GamePlayerSoccerStat>().ToList();

        }

        public List<GmSoccerOrgStatReportModel> OrganizationSoccerTeamStat(int seasonId, int requestingUserId)
        {
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@SeasonId", seasonId);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            var sp = new StoredProc("[GM.OrganizationSoccerTeamStat.Get]", typeof(GmSoccerOrgStatReportModel));
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<GmSoccerOrgStatReportModel>().ToList();

        }

        public List<GmSoccerPlayerStatReportModel> PlayerSoccerStatReport(int userId, int requestingUserId, int seasonId = 0)
        {
            var p = new SqlParameter[3];

            p[0] = new SqlParameter("@SeasonId", seasonId);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[2] = new SqlParameter("@UserId", userId);

            var sp = new StoredProc("[GM.PlayerProfileSoccerStat.Get]", typeof(GmSoccerPlayerStatReportModel));
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<GmSoccerPlayerStatReportModel>().ToList();

        }

        public List<GmSoccerOrgStatReportByTeamModel> OrganizationSoccerStatGameWise(int seasonTeamId, int requestingUserId)
        {
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@SeasonTeamId", seasonTeamId);
            p[1] = new SqlParameter("@requestingUserId", requestingUserId);
            var sp = new StoredProc("[GM.OrganizationSoccerStatGameWise.Get]", typeof(GmSoccerOrgStatReportByTeamModel));
            var result = _ppnStoredProcs.ExecSp(sp, p);
            return result.ToList<GmSoccerOrgStatReportByTeamModel>().ToList();
        }

        public List<GmSoccerPlayerStatReportByTeamModel> PlayerProfileSoccerStatByTeam(int seasonTeamId, int userId, int requestingUserId)
        {
            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[1] = new SqlParameter("@UserId", userId);
            p[2] = new SqlParameter("@SeasonTeamId", seasonTeamId);

            var sp = new StoredProc("[GM.PlayerSoccerstatTeamwise.Get]", typeof(GmSoccerPlayerStatReportByTeamModel));
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<GmSoccerPlayerStatReportByTeamModel>().ToList();
        }

        //public PlayerSeasonTeamStatSummeryBaseball PlayerSeasonTeamStatSummeryBaseballGet(int seasonTeamId, int userId, int requestingUserId)
        //{
        //    var p = new SqlParameter[3];
        //    p[0] = new SqlParameter("@RequestingUserId", requestingUserId);
        //    p[1] = new SqlParameter("@UserId", userId);
        //    p[2] = new SqlParameter("@SeasonTeamId", seasonTeamId);

        //    var sp = new StoredProc("[GM.PlayerSeasonTeamStatSummery.Baseball.Get]", typeof(PlayerSeasonTeamStatSummeryBaseball));
        //    var rl = _ppnStoredProcs.ExecSp(sp, p);
        //    return rl.ToList<PlayerSeasonTeamStatSummeryBaseball>().FirstOrDefault();
        //}
        //public PlayerSeasonTeamStatSummerySoccer PlayerSeasonTeamStatSummerySoccerGet(int seasonTeamId, int userId, int requestingUserId)
        //{
        //    var p = new SqlParameter[3];
        //    p[0] = new SqlParameter("@RequestingUserId", requestingUserId);
        //    p[1] = new SqlParameter("@UserId", userId);
        //    p[2] = new SqlParameter("@SeasonTeamId", seasonTeamId);

        //    var sp = new StoredProc("[GM.PlayerSeasonTeamStatSummery.Soccer.Get]", typeof(PlayerSeasonTeamStatSummerySoccer));
        //    var rl = _ppnStoredProcs.ExecSp(sp, p);
        //    return rl.ToList<PlayerSeasonTeamStatSummerySoccer>().FirstOrDefault();
        //}

        //public List<PlayerSeasonTeamStatSoccer> PlayerSeasonTeamStatSoccerGet(int seasonTeamId, int userId, int requestingUserId)
        //{
        //    var p = new SqlParameter[3];
        //    p[0] = new SqlParameter("@RequestingUserId", requestingUserId);
        //    p[1] = new SqlParameter("@UserId", userId);
        //    p[2] = new SqlParameter("@SeasonTeamId", seasonTeamId);

        //    var sp = new StoredProc("[GM.PlayerSeasonTeamStat.Soccer.Get]", typeof(PlayerSeasonTeamStatSoccer));
        //    var rl = _ppnStoredProcs.ExecSp(sp, p);
        //    return rl.ToList<PlayerSeasonTeamStatSoccer>().ToList();
        //}
        //public List<PlayerSeasonTeamStatBaseball> PlayerSeasonTeamStatBaseballGet(int seasonTeamId, int userId, int requestingUserId)
        //{
        //    var p = new SqlParameter[3];
        //    p[0] = new SqlParameter("@RequestingUserId", requestingUserId);
        //    p[1] = new SqlParameter("@UserId", userId);
        //    p[2] = new SqlParameter("@SeasonTeamId", seasonTeamId);

        //    var sp = new StoredProc("[GM.PlayerSeasonTeamStat.Baseball.Get]", typeof(PlayerSeasonTeamStatBaseball));
        //    var rl = _ppnStoredProcs.ExecSp(sp, p);
        //    return rl.ToList<PlayerSeasonTeamStatBaseball>().ToList();
        //}

        public PerformanceCenterStatSummaryModel PerformanceCenterStatSummary(string seasonTeamIds, int userId, int requestingUserId)
        {

            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[1] = new SqlParameter("@UserId", userId);
            p[2] = new SqlParameter("@SeasonTeamIds", seasonTeamIds);

            var sp = new StoredProc("[Sp.PerformanceCenterStatSummary.get]", typeof(PerformanceCenterStatSummaryModel));
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<PerformanceCenterStatSummaryModel>().FirstOrDefault();

        }

        public List<GmGamePlayersStatModel> GetGamePlayersStat(long gameRosterId, int requestingUserId)
        {
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[1] = new SqlParameter("@GameRosterId", gameRosterId);
            var sp = new StoredProc("[GM.GamePlayersStat.Get]", typeof(GmGamePlayersStatModel));
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<GmGamePlayersStatModel>().ToList();
        }
    }
}
