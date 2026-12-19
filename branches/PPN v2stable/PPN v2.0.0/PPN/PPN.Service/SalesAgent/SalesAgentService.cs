using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.Linq;
using CodeFirstStoredProcs;
using PPN.Entities;
using PPN.Entities.StoredProcedures.Models.SalesAgent;
using PPN.Entities.StoredProcedures.Models.Lookup;

namespace PPN.Service.SalesAgent
{
    public interface ISalesAgentService
    {
        SalesAgentPagination GetSalesAgentList(SalesAgentGetInputModel model);
        List<SalesAgentDetailModel> GetSalesAgentWithPackage(int userId,int salesAgentId=0);
        List<SalesAgentPaymentDetailModel> GetPaymentHistory(SalesAgentPaymentHistoryModel inputModel);
        void PayToAgent(ref SalesAgentPaymentModel inputModel);
        IEnumerable<SalesAgentTransactionSummaryModel> GetSalesAgentTransactionSummary(int userId, DateTime? startDate, DateTime? endDate);
        AgentCommissionTransactionSummaryWithListModel GetAgentCommissionTransactionSummaryForPDF(int userId, DateTime? startDate, DateTime? endDate, string agentName = "");
        void UpdateOrgSalesAgent(ref OrgSalesAgentUpdateModel inputModel);

        void AddSalesAgent(ref SalesAgentAddModel inputModel);
        void DeleteSalesAgent(ref SalesAgentDeleteModel inputModel);
        OrgSalesAgentPagination OrgSalesAgentGet(OrgSalesAgentGetInputModel inputModel);
        OrgSalesAgentDetailModel OrgSalesAgentDetail(int orgSalesAgentId);

    }

    public class SalesAgentService : ISalesAgentService
    {
        private readonly PPNContextSp _ppnStoredProcs;
        public SalesAgentService()
        {
            _ppnStoredProcs = new PPNContextSp();
        }

        public void AddSalesAgent(ref SalesAgentAddModel inputModel)
        {
            var sp = new StoredProc<SalesAgentAddModel>().HasName("[Sp.SalesAgent.BulkInsert]");
            _ppnStoredProcs.ExecSp(sp, inputModel);
        }

        public void DeleteSalesAgent(ref SalesAgentDeleteModel inputModel)
        {
            var sp = new StoredProc<SalesAgentDeleteModel>().HasName("[Sp.SalesAgent.Inactivate]");
            _ppnStoredProcs.ExecSp(sp, inputModel);
        }

        public IEnumerable<SalesAgentTransactionSummaryModel> GetSalesAgentTransactionSummary(int userId, DateTime? startDate, DateTime? endDate)
        {
            var sp = new StoredProc("[sp.SalesAgent.TransactionSummary.Get]", typeof(SalesAgentTransactionSummaryModel));
            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@UserId", userId);
            p[1] = new SqlParameter("@StartDate", startDate);
            p[2] = new SqlParameter("@EndDate", endDate);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            var data = rl.ToList<SalesAgentTransactionSummaryModel>().ToList();
            return data;
        }
        public AgentCommissionTransactionSummaryWithListModel GetAgentCommissionTransactionSummaryForPDF(int userId, DateTime? startDate, DateTime? endDate, string agentName = "")
        {
            var agentCommissionSummaryModelWithListModel = new AgentCommissionTransactionSummaryWithListModel();
            agentCommissionSummaryModelWithListModel.StartDate = startDate;
            agentCommissionSummaryModelWithListModel.EndDate = endDate;
            agentCommissionSummaryModelWithListModel.AgentName = agentName;
            agentCommissionSummaryModelWithListModel.AgentCommissionTransactionSummaryModelList = this.GetSalesAgentTransactionSummary(userId, startDate, endDate);
            return agentCommissionSummaryModelWithListModel;
        }
        public List<SalesAgentPaymentDetailModel> GetPaymentHistory(SalesAgentPaymentHistoryModel inputModel)
        {
            var sp = new StoredProc<SalesAgentPaymentHistoryModel>(typeof(SalesAgentPaymentDetailModel)).HasName("[sp.SalesAgentCommission.Get]");
            var rl = _ppnStoredProcs.ExecSp(sp, inputModel);
            var data = rl.ToList<SalesAgentPaymentDetailModel>().ToList();
            return data;
        }
        public SalesAgentPagination GetSalesAgentList(SalesAgentGetInputModel model)
        {

            var sp = new StoredProc<SalesAgentGetInputModel>(typeof(SalesAgentModel), typeof(Pagination)).HasName("[sp.SalesAgent.GetList]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var orgP = new SalesAgentPagination
            {
                SalesAgents = rl.ToList<SalesAgentModel>(),
                Pagination = paginationItm
            };
            return orgP;


        }
        public List<SalesAgentDetailModel> GetSalesAgentWithPackage(int userId, int salesAgentId = 0)
        {
            var sp = new StoredProc("[sp.SalesAgent.GetSalesAgentWithPackage]", typeof(SalesAgentDetailModel));
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@UserId", userId);
            p[1] = new SqlParameter("@SalesAgentId", salesAgentId);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            var salesAgentList = rl.ToList<SalesAgentDetailModel>();
            return salesAgentList;
        }
        public void PayToAgent(ref SalesAgentPaymentModel inputModel)
        {
            var sp = new StoredProc<SalesAgentPaymentModel>().HasName("[sp.OrgSalesAgentPayment.Update]");
            _ppnStoredProcs.ExecSp(sp, inputModel);
        }
        public void UpdateOrgSalesAgent(ref OrgSalesAgentUpdateModel inputModel)
        {
            var sp = new StoredProc<OrgSalesAgentUpdateModel>().HasName("[sp.OrgSalesAgent.Update]");
            _ppnStoredProcs.ExecSp(sp, inputModel);
        }

        public OrgSalesAgentPagination OrgSalesAgentGet(OrgSalesAgentGetInputModel inputModel)
        {
            var sp = new StoredProc<OrgSalesAgentGetInputModel>(typeof(OrgSalesAgentWithPackages), typeof(Pagination)).HasName("[sp.OrgSalesAgent.Get]");
            var rl = _ppnStoredProcs.ExecSp(sp, inputModel);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var orgP = new OrgSalesAgentPagination
            {
                SalesAgents = rl.ToList<OrgSalesAgentWithPackages>(),
                Pagination = paginationItm
            };
            return orgP;
           
        }

        public OrgSalesAgentDetailModel OrgSalesAgentDetail(int orgSalesAgentId)
        {
            var sp = new StoredProc("[sp.OrgSalesAgent.GetDetail]", typeof(OrgSalesAgentDetailModel), typeof(OrgSalesAgentCommissionPackage));
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@OrgSalesAgentId", orgSalesAgentId);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            var data = rl.ToList<OrgSalesAgentDetailModel>().FirstOrDefault();
            data.Packages = rl.ToList<OrgSalesAgentCommissionPackage>().ToList();
            return data;

        }
    }
}
