using CodeFirstStoredProcs;
using PPN.Entities;
using PPN.Entities.StoredProcedures.Models;
using PPN.Entities.StoredProcedures.Models.Scheduler;
using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Service.Scheduler
{
    public interface IOrgPublicService
    {
        OrganizationInfoModel GetOrgPublicInfo(string ppnDomain, int? orgId, Int64? eventMetaId,string roolUrl="");
        IList<EventListGetModel> GetPublicEventList(PublicEventListFilterParametersModel model);
    }
    public class OrgPublicService : IOrgPublicService
    {
        private readonly PPNContextSp _ppnStoredProcs;

        public OrgPublicService(PPNContextSp ppnStoredProcs)
        {
            _ppnStoredProcs = ppnStoredProcs;
        }

        public OrganizationInfoModel GetOrgPublicInfo(string ppnDomain, int? orgId, Int64? eventMetaId, string roolUrl = "")
        {
            var spGetOrgPublicInfo = new StoredProc("[sp.OrganizationPublicInfo.Get]", typeof(OrganizationInfoModel));
            var p = new SqlParameter[4];
            p[0] = new SqlParameter("@PPNDomain", ppnDomain);
            p[1] = new SqlParameter("@OrganizationId", orgId);
            p[2] = new SqlParameter("@EventMetaId", eventMetaId);
            p[3] = new SqlParameter("@RootUrl", roolUrl);
            var rl = _ppnStoredProcs.ExecSp(spGetOrgPublicInfo, p);
            return rl.ToList<OrganizationInfoModel>().FirstOrDefault();
        }

        public IList<EventListGetModel> GetPublicEventList(PublicEventListFilterParametersModel model)
        {
            var spGetEventProgramList = new StoredProc<PublicEventListFilterParametersModel>(typeof(EventListGetModel)).HasName("[sp.EventPublic.GetList]");
            var data = _ppnStoredProcs.ExecSp(spGetEventProgramList, 240, model); // 240 = timeout
            return data.ToList<EventListGetModel>();
        }
    }
}
