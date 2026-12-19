using System.Collections.Generic;
using CodeFirstStoredProcs;
using PPN.Entities;
using PPN.Entities.Models.User;
using Repository.Pattern.Repositories;
using Service.Pattern;

namespace PPN.Service.User
{
    public interface IPLayerImportService : IService<PlayerImport>
    {
        List<ImportErrorLog> InsertPlayerList(PlayerImportInputModel model);
        List<ImportErrorLog> InsertCoachList(CoachImportInputModel model);
        //void UpdateImportedPlayer(ref PlayerImport_UpdateInput model);
        //List<PlayerImport> ImportPlayerList(int? ImportNumber, int? OrganizationId);
    }
    public class PlayerImportService : Service<PlayerImport>, IPLayerImportService
    {
        private readonly PPNContextSp _ppnStoredProcs;
        public PlayerImportService(IRepositoryAsync<PlayerImport> repository)
            : base(repository)
        {
            _ppnStoredProcs = new PPNContextSp();
        }

        public List<ImportErrorLog> InsertPlayerList(PlayerImportInputModel model)
        {
            var sp = new StoredProc<PlayerImportInputModel>(typeof(ImportErrorLog)).HasName("[Sp.PlayerImportFromExcel]");
            var r1 = _ppnStoredProcs.ExecSp(sp, model);
            var importErrorLogList = r1.ToList<ImportErrorLog>();
            return importErrorLogList;
        }


        //public void UpdateImportedPlayer(ref PlayerImport_UpdateInput model)
        //{
        //    var sp = new StoredProc<PlayerImport_UpdateInput>().HasName("[sp.PlayerImport.Update]");
        //    _ppnStoredProcs.ExecSp(sp, model);
        //}


        //public List<PlayerImport> ImportPlayerList(int? ImportNumber, int? OrganizationId)
        //{
        //    var p = new SqlParameter[2];
        //    p[0] = new SqlParameter("@OrganizationId", OrganizationId);
        //    p[1] = new SqlParameter("@ImportNumber", ImportNumber);

        //    var sp = new StoredProc("[sp.PlayerImport.Get]", typeof(PlayerImport));
        //    var rl = _ppnStoredProcs.ExecSp(sp, p);
        //    return rl.ToList<PlayerImport>();
        //}


        public List<ImportErrorLog> InsertCoachList(CoachImportInputModel model)
        {
            var sp = new StoredProc<CoachImportInputModel>(typeof(ImportErrorLog)).HasName("[Sp.CoachImportFromExcel]");
            var r1 = _ppnStoredProcs.ExecSp(sp, model);
            var importErrorLogList = r1.ToList<ImportErrorLog>();
            return importErrorLogList;
        }
    }
}
