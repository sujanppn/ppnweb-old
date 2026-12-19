using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using CodeFirstStoredProcs;
using PPN.Entities;
using PPN.Entities.StoredProcedures.Models.Kpm;
using PPN.Entities.StoredProcedures.Models.Lookup;

namespace PPN.Service.Kpm
{
    public interface IKpmService
    {
        void KpmUpdate(ref KpmUpdateInputModel model);
        KpmPagination KpmGet(KpmGetInputModel searchModel);
        void KpmLookupJSON(int typeId, int subtypeId, int sportsId, ref string lookupJSON, string lookupFor = "ALL");
        List<BiometricsKpmReportModel> BiometricsKpmReportGet(int kpmId, int userId, int kpmYear, int kpmMonth,int requestinguserId, ref string msgType, ref string msgText);
        ActivityKpmReportModel ActivityKpmReportGet(int kpmId, int userId, int kpmYear, int kpmMonth, int requestinguserId, ref string msgType, ref string msgText);
        StatsKpmReportModel BaseballStatsKpmReportGet(int kpmId, int userId, int kpmYear, int kpmMonth, int requestinguserId, ref string msgType, ref string msgText);

        KpmSportsType SportsTypeFromKpmGet(int kpmId);
        StatsKpmReportModel SoccerStatsKpmReportGet(int kpmId, int userId, int kpmYear, int kpmMonth, int requestinguserId, ref string msgType, ref string msgText);
        List<OrgKpmInviteeModel> KpmOrgGetDetail(OrgKpmGetInputModel searchModel);
        void OrgKpmUpdate(ref OrgKpmUpdateInputModel model);
        List<OrgAssignedKpmModel> OrgAssignedKpmGet(int orgId, int requestingUserId, int userId);
        OrgKpmPagination KpmOrgGetList(OrgKpmGetListInputModel searchModel);
        OrgKpmPlayerListPagination KpmOrgGetPlayerList(OrgKpmGetPlayersInputModel searchModel);
    }
    public class KpmService : IKpmService
    {
        private readonly PPNContextSp _ppnStoredProcs;
        public KpmService()
        {
            _ppnStoredProcs = new PPNContextSp();
            
        }
        public void KpmUpdate(ref KpmUpdateInputModel model)
        {
            var sp = new StoredProc<KpmUpdateInputModel>().HasName("[Kpm.Kpm.Update]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public KpmPagination KpmGet(KpmGetInputModel searchModel)
        {
            var sp = new StoredProc<KpmGetInputModel>(typeof(KpmModel), typeof(Pagination)).HasName("[Kpm.Kpm.Get]");
            var rl = _ppnStoredProcs.ExecSp(sp, searchModel);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var orgP = new KpmPagination
            {
                Kpm = rl.ToList<KpmModel>(),
                Pagination = paginationItm
            };
            return orgP;

        }

        public void KpmLookupJSON(int typeId, int subtypeId, int sportsId, ref string lookupJSON, string lookupFor = "ALL")
        {
            SqlParameter[] p = new SqlParameter[5];
            p[0] = new SqlParameter("@KpmTypeId", typeId);
            p[1] = new SqlParameter("@KpmSubTypeId", subtypeId);
            p[2] = new SqlParameter("@SportsId", sportsId);
            p[3] = new SqlParameter("@LookupForCSV", lookupFor);
            p[4] = new SqlParameter("@LookupJSON", SqlDbType.VarChar, 88000);
            p[4].Direction = ParameterDirection.Output;
            var sp = new StoredProc("[Kpm.Lookup.GetJSON]");
            _ppnStoredProcs.ExecSp(sp, p);
            lookupJSON = p[4].Value.ToString();
        }

        public List<BiometricsKpmReportModel> BiometricsKpmReportGet(int kpmId, int userId, int kpmYear, int kpmMonth, int requestinguserId,
            ref string msgType, ref string msgText)
        {
            var p = new SqlParameter[7];
            p[0] = new SqlParameter("@KpmId", kpmId);
            p[1] = new SqlParameter("@UserId", userId);
            p[2] = new SqlParameter("@KpmYear", kpmYear);
            p[3] = new SqlParameter("@KpmMonth", kpmMonth);
            

            p[4] = new SqlParameter("@RequestinguserId", requestinguserId);
            p[5] = new SqlParameter("@MsgType", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };
            p[6] = new SqlParameter("@MsgText", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };
            var sp = new StoredProc("[Kpm.BiometricsKpm]", typeof(BiometricsKpmReportModel));
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            var data = rl.ToList<BiometricsKpmReportModel>();

            msgType = p[5].Value.ToString();
            msgText = p[6].Value.ToString();
            return data;

        }

        public ActivityKpmReportModel ActivityKpmReportGet(int kpmId, int userId, int kpmYear, int kpmMonth, int requestinguserId,
            ref string msgType, ref string msgText)
        {
            var p = new SqlParameter[7];
            p[0] = new SqlParameter("@KpmId", kpmId);
            p[1] = new SqlParameter("@UserId", userId);
            p[2] = new SqlParameter("@KpmYear", kpmYear);
            p[3] = new SqlParameter("@KpmMonth", kpmMonth);
            p[4] = new SqlParameter("@RequestinguserId", requestinguserId);
            p[5] = new SqlParameter("@MsgType", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };
            p[6] = new SqlParameter("@MsgText", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };
            var sp = new StoredProc("[Kpm.PBActivityKpm]", typeof(ActivityKpmReportModel), typeof(PlayerActivityMeasurement));
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            var data = rl.ToList<ActivityKpmReportModel>().FirstOrDefault();
            if (data != null)
            {
                data.Measurements = rl.ToList<PlayerActivityMeasurement>();
            }
            
            msgType = p[5].Value.ToString();
            msgText = p[6].Value.ToString();
            return data;

        }

        public StatsKpmReportModel BaseballStatsKpmReportGet(int kpmId, int userId, int kpmYear, int kpmMonth, int requestinguserId, ref string msgType, ref string msgText)
        {
            var p = new SqlParameter[7];
            p[0] = new SqlParameter("@KpmId", kpmId);
            p[1] = new SqlParameter("@UserId", userId);
            p[2] = new SqlParameter("@KpmYear", kpmYear);
            p[3] = new SqlParameter("@KpmMonth", kpmMonth);
            p[4] = new SqlParameter("@RequestinguserId", requestinguserId);
            p[5] = new SqlParameter("@MsgType", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };
            p[6] = new SqlParameter("@MsgText", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };
            var sp = new StoredProc("[Kpm.BaseballStatsKpm]", typeof(StatsKpmReportModel), typeof(StatMeasurement));
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            var data = rl.ToList<StatsKpmReportModel>().FirstOrDefault();
            if (data != null)
            {
                data.Measurements = rl.ToList<StatMeasurement>();
            }

            msgType = p[5].Value.ToString();
            msgText = p[6].Value.ToString();
            return data;
        }

        public KpmSportsType SportsTypeFromKpmGet(int kpmId)
        {
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@KpmId", kpmId);

            var sp = new StoredProc("[sp.GetSportsTypeFromKpm]", typeof(KpmSportsType));
            var r1 = _ppnStoredProcs.ExecSp(sp, p);

            return r1.ToList<KpmSportsType>().FirstOrDefault();
      
        }

        public StatsKpmReportModel SoccerStatsKpmReportGet(int kpmId, int userId, int kpmYear, int kpmMonth, int requestinguserId, ref string msgType, ref string msgText)
        {
            var p = new SqlParameter[7];
            p[0] = new SqlParameter("@KpmId", kpmId);
            p[1] = new SqlParameter("@UserId", userId);
            p[2] = new SqlParameter("@KpmYear", kpmYear);
            p[3] = new SqlParameter("@KpmMonth", kpmMonth);
            p[4] = new SqlParameter("@RequestinguserId", requestinguserId);
            p[5] = new SqlParameter("@MsgType", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };
            p[6] = new SqlParameter("@MsgText", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };
            var sp = new StoredProc("[Kpm.SoccerStatsKpm]", typeof(StatsKpmReportModel), typeof(StatMeasurement));
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            var data = rl.ToList<StatsKpmReportModel>().FirstOrDefault();
            if (data != null)
            {
                data.Measurements = rl.ToList<StatMeasurement>();
            }

            msgType = p[5].Value.ToString();
            msgText = p[6].Value.ToString();
            return data;
        }

        public List<OrgKpmInviteeModel> KpmOrgGetDetail(OrgKpmGetInputModel searchModel)
        {
            var sp = new StoredProc<OrgKpmGetInputModel>(typeof(OrgKpmInviteeModel)).HasName("[Kpm.OrganizationKpm.GetDetail]");
            var rl = _ppnStoredProcs.ExecSp(sp, searchModel);
            return rl.ToList<OrgKpmInviteeModel>();

        }

        public OrgKpmPagination KpmOrgGetList(OrgKpmGetListInputModel searchModel)
        {
            var sp = new StoredProc<OrgKpmGetListInputModel>(typeof(OrgKpmModel), typeof(Pagination)).HasName("[Kpm.OrganizationKpm.GetList]");
            var rl = _ppnStoredProcs.ExecSp(sp, searchModel);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var orgP = new OrgKpmPagination
            {
                Kpm = rl.ToList<OrgKpmModel>(),
                Pagination = paginationItm
            };
            return orgP;

        }

        public void OrgKpmUpdate(ref OrgKpmUpdateInputModel model)
        {
            var sp = new StoredProc<OrgKpmUpdateInputModel>().HasName("[Kpm.OrganizationKpm.Update]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public List<OrgAssignedKpmModel> OrgAssignedKpmGet(int orgId, int requestingUserId, int userId)
        {
            var sp = new StoredProc<OrgKpmGetInputModel>(typeof(OrgAssignedKpmModel)).HasName("[Kpm.AssignedKpmToUser.getList]");
            var p = new SqlParameter[3];
            p[0] = new SqlParameter("OrganizationId", orgId);
            p[1] = new SqlParameter("UserId", userId);
            p[2] = new SqlParameter("RequestingUserId", requestingUserId);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            
            return rl.ToList<OrgAssignedKpmModel>();

        }

        public OrgKpmPlayerListPagination KpmOrgGetPlayerList(OrgKpmGetPlayersInputModel searchModel)
        {
            var sp = new StoredProc<OrgKpmGetPlayersInputModel>(typeof(OrgKpmPlayer), typeof(Pagination)).HasName("[Kpm.AssignedPlayer.GetList]");
            var rl = _ppnStoredProcs.ExecSp(sp, searchModel);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var orgP = new OrgKpmPlayerListPagination
            {
                KpmPlayers = rl.ToList<OrgKpmPlayer>(),
                Pagination = paginationItm
            };
            return orgP;

        }
    }

    //public interface IKpmReportService
    //{
    //    PlayerKpmReport GetKpmReport(int kpmId, int userId, int kpmYear, int kpmMonth, int requestinguserId, ref string msgType, ref string msgText);
    //}

    //public class BiometricsKpmReportService : IKpmReportService
    //{
    //    private readonly PPNContextSp _ppnStoredProcs;
    //    public BiometricsKpmReportService()
    //    {
    //        _ppnStoredProcs = new PPNContextSp();
    //    }

    //    public PlayerKpmReport GetKpmReport(int kpmId, int userId, int kpmYear, int kpmMonth, int requestinguserId, ref string msgType, ref string msgText)
    //    {
    //        var p = new SqlParameter[7];
    //        p[0] = new SqlParameter("@KpmId", kpmId);
    //        p[1] = new SqlParameter("@UserId", userId);
    //        p[2] = new SqlParameter("@KpmYear", kpmYear);
    //        p[3] = new SqlParameter("@KpmMonth", kpmMonth);


    //        p[4] = new SqlParameter("@RequestinguserId", requestinguserId);
    //        p[5] = new SqlParameter("@MsgType", SqlDbType.VarChar, 8000)
    //        {
    //            Direction = ParameterDirection.Output
    //        };
    //        p[6] = new SqlParameter("@MsgText", SqlDbType.VarChar, 8000)
    //        {
    //            Direction = ParameterDirection.Output
    //        };
    //        var sp = new StoredProc("[Kpm.BiometricsKpm]", typeof(BiometricsKpmReportModel));
    //        var rl = _ppnStoredProcs.ExecSp(sp, p);
    //        var data = rl.ToList<BiometricsKpmReportModel>();

    //        msgType = p[5].Value.ToString();
    //        msgText = p[6].Value.ToString();
    //        return data;
    //    }
    //}
}
