using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using CodeFirstStoredProcs;
using PPN.Entities;
using PPN.Entities.Models.Organization;
using PPN.Entities.StoredProcedures.Models;
using PPN.Entities.StoredProcedures.Models.Lookup;
using PPN.Entities.StoredProcedures.Models.Org;
using PPN.Entities.StoredProcedures.Models.Team;
using Repository.Pattern.Repositories;
using Service.Pattern;
using PPN.Entities.StoredProcedures;

namespace PPN.Service.Reports
{

    public interface IOrgReportService
    {
    }

    public class OrgReportService : IOrgReportService
    {
        private readonly IPPNStoredProcedures _ppnStoredProcs;

        public OrgReportService()
        {
            _ppnStoredProcs = new PPNContextSp();
        }

    }
}