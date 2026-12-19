using CodeFirstStoredProcs;
using PPN.Entities;
using PPN.Entities.StoredProcedures.Models.Lookup;
using PPN.Entities.StoredProcedures.Models.OrgLeaderBoard;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.Linq;

namespace PPN.Service.Organization
{
    public interface IOrgLeaderBoardService
    {
        IEnumerable<LeaderBoardGameStatLookup> GameStatLookupGet(int organizationId = 0, int sportsId = 0);
        void OrgLeaderBoardSettingUpdate(ref OrgLeaderBoardSettingUpdateModel model);
        List<OrgLeaderBoardSettingModel> OrgLeaderBoardSettingGet(int organizationId, int requestingUserId, int seasonTeamId = 0);
        OrgLeaderBoardPagination OrgLeaderBoardGet(OrgLeaderBoardGetModel input);

        List<OrgLeaderBoardByTypeModel> OrgLeaderBoardGetByType(OrgLeaderBoardGetByTypeModel input);
    }
    public class OrgLeaderBoardService : IOrgLeaderBoardService
    {
        private readonly PPNContextSp _ppnStoredProcs;
        public OrgLeaderBoardService()
        {
            _ppnStoredProcs = new PPNContextSp();
        }

        public IEnumerable<LeaderBoardGameStatLookup> GameStatLookupGet(int organizationId = 0, int sportsId = 0)
        {
            var sp = new StoredProc("[sp.LeaderBoard.GameStatLookup]", typeof(LeaderBoardGameStatLookup));
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@OrganizationId", organizationId);
            p[1] = new SqlParameter("@SportsId", sportsId);
            var result = _ppnStoredProcs.ExecSp(sp, p);
            return result.ToList<LeaderBoardGameStatLookup>().ToList();
        }

        public OrgLeaderBoardPagination OrgLeaderBoardGet(OrgLeaderBoardGetModel input)
        {
            var sp = new StoredProc<OrgLeaderBoardGetModel>(typeof(OrgLeaderBoardModel), typeof(Pagination)).HasName("[Sp.OrgLeaderBoard.Get]");
            var rl = _ppnStoredProcs.ExecSp(sp, 60, input);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var data = new OrgLeaderBoardPagination
            {
                LeaderBoard = rl.ToList<OrgLeaderBoardModel>(),
                Pagination = paginationItm
            };
            return data;

        }
        public List<OrgLeaderBoardByTypeModel> OrgLeaderBoardGetByType(OrgLeaderBoardGetByTypeModel input)
        {
            var sp = new StoredProc<OrgLeaderBoardGetByTypeModel>(typeof(OrgLeaderBoardByTypeModel)).HasName("[Sp.OrgLeaderBoard.TypewiseGet]");
            var rl = _ppnStoredProcs.ExecSp(sp, input);
            return rl.ToList<OrgLeaderBoardByTypeModel>();
        }
        public List<OrgLeaderBoardSettingModel> OrgLeaderBoardSettingGet(int organizationId, int requestingUserId, int seasonTeamId = 0)
        {
            var sp = new StoredProc("[sp.OrgLeaderBoardSetting.Get]", typeof(OrgLeaderBoardSettingModel));
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@OrganizationId", organizationId);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            var result = _ppnStoredProcs.ExecSp(sp, p);
            return result.ToList<OrgLeaderBoardSettingModel>().ToList();
        }

        public void OrgLeaderBoardSettingUpdate(ref OrgLeaderBoardSettingUpdateModel model)
        {
            var sp = new StoredProc<OrgLeaderBoardSettingUpdateModel>().HasName("[sp.OrgLeaderBoardSetting.Update]");
            _ppnStoredProcs.ExecSp(sp, model);
        }
    }


}
