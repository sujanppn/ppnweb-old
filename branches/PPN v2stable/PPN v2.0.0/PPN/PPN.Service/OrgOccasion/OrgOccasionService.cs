using CodeFirstStoredProcs;
using PPN.Entities;
using PPN.Entities.StoredProcedures.Models.OrgOccasion;
using System.Collections.Generic;
using System.Data.SqlClient;

namespace PPN.Service.OrgOccasion
{
    public interface IOrgOccasionService
    {
        List<OrgOccasion_SpGetModel> GetOrgOccasionList(OrgOccasion_SpInputGetModel model);
        void OrgOccasionUpdate(ref OrgOccasion_SpInputUpdateModel model);
        void OrgOccasionCopyCalendar(ref OrgOccasion_SpCopyInputModel model);
        void OrgOccasionDelete(int orgOccasionId, int requestingUserId);
    }

    public class OrgOccasionService : IOrgOccasionService
    {
        private readonly PPNContextSp _ppnStoredProcs;
        public OrgOccasionService()
        {
            _ppnStoredProcs = new PPNContextSp();
        }

        public List<OrgOccasion_SpGetModel> GetOrgOccasionList(OrgOccasion_SpInputGetModel model)
        {
            var sp = new StoredProc<OrgOccasion_SpInputGetModel>(typeof(OrgOccasion_SpGetModel)).HasName("[sp.OrgOccasion.Get]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            var data = rl.ToList<OrgOccasion_SpGetModel>();
            return data;
        }

        public void OrgOccasionUpdate(ref OrgOccasion_SpInputUpdateModel model)
        {
            var sp = new StoredProc<OrgOccasion_SpInputUpdateModel>().HasName("[sp.OrgOccasion.Update]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public void OrgOccasionCopyCalendar(ref OrgOccasion_SpCopyInputModel model)
        {
            var sp = new StoredProc<OrgOccasion_SpCopyInputModel>().HasName("[sp.OrgOccasionCalendar.Copy]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public void OrgOccasionDelete(int orgOccasionId, int requestingUserId)
        {
            var sp = new StoredProc("[sp.OrgOccasion.Delete]");
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@OrgOccasionId", orgOccasionId);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            _ppnStoredProcs.ExecSp(sp, p);
        }

    }
}
