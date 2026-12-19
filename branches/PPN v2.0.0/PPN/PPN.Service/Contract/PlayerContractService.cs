using CodeFirstStoredProcs;
using PPN.Entities;
using PPN.Entities.StoredProcedures.Models.Contract;
using PPN.Service.Common;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Service.Contract
{
    public interface IPlayerContractService
    {
        void UpdatePlayerContract(ref OrgPlayerContractStatus_UpdateInput model);
        List<PlayerContractList_Get> GetUserContracts(int playerUserId, int organizationId, int requestingUserId,bool activeOnly=false);
        List<MyContractList_Get> GetMyContracts(int organizationId, int requestingUserId, bool activeOnly = false);
        PlayerContractList_Get GetUserContractDetail(int requestingUserId, int contractId);
        void UpdatePlayerContractDoc(ref OrgPlayerContractDoc_UpdateInput model);

        string GetContractDocByCode(string code, int requestingUserId);
        string GetSignedContractDocByCode(string code, int requestingUserId);
        List<ContractDoc> GetContractDocHistory(int contractId, int userId, ref string msgType, ref string msgText);
    }
    public class PlayerContractService : IPlayerContractService
    {
        private readonly PPNContextSp _ppnStoredProcs;

        public PlayerContractService(ICommonSystemAndJobService commonSystemAndJobService)
        {
            _ppnStoredProcs = new PPNContextSp();
        }

        public void UpdatePlayerContract(ref OrgPlayerContractStatus_UpdateInput model)
        {
            var spPlayerContract = new StoredProc<OrgPlayerContractStatus_UpdateInput>().HasName("[sp.OrgPlayerContractStatus.Update]");
           
            _ppnStoredProcs.ExecSp(spPlayerContract, model);
        }

        public List<PlayerContractList_Get> GetUserContracts(int playerUserId, int organizationId, int requestingUserId, bool activeOnly = false)
        {
            var spPlayerContracts = new StoredProc("[sp.OrgPlayerContractStatus.Get]", typeof(PlayerContractList_Get));

            var p = new SqlParameter[4];
            p[0] = new SqlParameter("@UserId", playerUserId);
            p[1] = new SqlParameter("@OrganizationId", organizationId);
            p[2] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[3] = new SqlParameter("@ActiveOnly", activeOnly);
            //p[4] = new SqlParameter("@IsCurrent", pullCurrent);
            var data = _ppnStoredProcs.ExecSp(spPlayerContracts, p);
            return data.ToList<PlayerContractList_Get>();
        }

        public List<MyContractList_Get> GetMyContracts(int organizationId, int requestingUserId, bool activeOnly = false)
        {
            var spMyContracts = new StoredProc("[sp.MyContractStatus.Get]", typeof(MyContractList_Get));

            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@ActiveOnly", activeOnly);
            p[1] = new SqlParameter("@OrganizationId", organizationId);
            p[2] = new SqlParameter("@RequestingUserId", requestingUserId);
           
            //p[4] = new SqlParameter("@IsCurrent", pullCurrent);
            var data = _ppnStoredProcs.ExecSp(spMyContracts, p);
            return data.ToList<MyContractList_Get>();
        }

        public PlayerContractList_Get GetUserContractDetail(int requestingUserId, int contractId)
        {
            var spPlayerContracts = new StoredProc("[sp.OrgPlayerContractStatus.GetDetail]", typeof(PlayerContractList_Get));

            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[1] = new SqlParameter("@OrgPlayerContractStatusId", contractId);
            //p[4] = new SqlParameter("@IsCurrent", pullCurrent);
            var data = _ppnStoredProcs.ExecSp(spPlayerContracts, p);
            return data.ToList<PlayerContractList_Get>().FirstOrDefault();
        }

        public void UpdatePlayerContractDoc(ref OrgPlayerContractDoc_UpdateInput model)
        {
            var spPlayerContractDoc = new StoredProc<OrgPlayerContractDoc_UpdateInput>().HasName("[sp.OrgPlayerContractDoc.Update]");
           
            _ppnStoredProcs.ExecSp(spPlayerContractDoc, model);
        }

        public string GetContractDocByCode(string code, int requestingUserId)
        {
            var spContractFile = new StoredProc("[sp.OrgPlayerContractDoc.GetFile]");

            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@Code", code);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[2] = new SqlParameter("@FilePath", SqlDbType.VarChar, 1000)
            {
                Direction = ParameterDirection.Output
            };
            
            _ppnStoredProcs.ExecSp(spContractFile, p);

            if (p[2].Value != null)
            {
                return p[2].Value.ToString();
            }
            else
            {
                return string.Empty;
            }
        }

        public string GetSignedContractDocByCode(string code, int requestingUserId)
        {
            var spContractFile = new StoredProc("[sp.OrgPlayerContractDoc.GetSignedFile]");

            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@Code", code);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[2] = new SqlParameter("@FilePath", SqlDbType.VarChar, 1000)
            {
                Direction = ParameterDirection.Output
            };

            _ppnStoredProcs.ExecSp(spContractFile, p);

            if (p[2].Value != null)
            {
                return p[2].Value.ToString();
            }
            else
            {
                return string.Empty;
            }
        }

        public List<ContractDoc> GetContractDocHistory(int contractId, int userId, ref string msgType, ref string msgText)
        {
            var spContractDoc = new StoredProc("[sp.OrgPlayerContractDoc.Get]", typeof(ContractDoc));

            var p = new SqlParameter[8];
            p[0] = new SqlParameter("@OrgPlayerContractStatusId", contractId);
            p[1] = new SqlParameter("@RequestingUserId", userId);
            p[2] = new SqlParameter("@PageNumber", 1);
            p[3] = new SqlParameter("@PageSize", 20);
            p[4] = new SqlParameter("@ShowAll", 1);
            p[5] = new SqlParameter("@MsgType", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };
            p[6] = new SqlParameter("@MsgText", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };
            p[7] = new SqlParameter("@IsSent", null);
            
            //p[4] = new SqlParameter("@IsCurrent", pullCurrent);
            var data = _ppnStoredProcs.ExecSp(spContractDoc, p);
            return data.ToList<ContractDoc>();
        }

    }
}
