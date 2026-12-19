using CodeFirstStoredProcs;
using PPN.Entities;
using PPN.Entities.StoredProcedures.Models;
using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Service.Organization
{

    public interface IOrganizationUsesServices
    {
        List<OrganizationUsesListModel> GetOrganizationUsesList(OrganizationUsesGetInputModel input);
    }
    public class OrganizationUsesServices : IOrganizationUsesServices
    {
        private readonly PPNContextSp _ppnStoredProcs;
        public OrganizationUsesServices()
        {
            _ppnStoredProcs = new PPNContextSp();
        }
        public List<OrganizationUsesListModel> GetOrganizationUsesList(OrganizationUsesGetInputModel model)
        {
            //var sp = new StoredProc("[sp.OrgDataUsage.Get]", typeof(OrganizationUsesListModel));
            //var p = new SqlParameter[3];
            //p[0] = new SqlParameter("@OrganizationId", organizationId);
            //p[1] = new SqlParameter("@FromDate", fromDate);
            //p[2] = new SqlParameter("@ToDate", toDate);
            //var rl = _ppnStoredProcs.ExecSp(sp, p);
            //var data = rl.ToList<OrganizationUsesListModel>().ToList();
            //return data;
            var sp = new StoredProc<OrganizationUsesGetInputModel>(typeof(OrganizationUsesListModel)).HasName("[sp.OrgDataUsage.Get]");
            var data = _ppnStoredProcs.ExecSp(sp, model);
            return data.ToList<OrganizationUsesListModel>();

        }
    }
}
