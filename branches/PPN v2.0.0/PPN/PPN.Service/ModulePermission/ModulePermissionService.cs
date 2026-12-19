using CodeFirstStoredProcs;
using PPN.Entities;
using PPN.Entities.StoredProcedures.Models.Permission;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Service.ModulePermission
{
    public interface IModulePermissionService {
        void UpdateModule(ref PPNModuleModel model);
        List<PPNModuleGetModel> ListModules(int moduleId = 0);
        void DeleteModule(ref PPNModuleModel inputModel);

        IEnumerable<PermissionGroupGetModel> GetPermissionGroupList(int orgId, int groupId);
        void SavePermissionGroup(ref PermissionGroupModel inputModel);
        void DeletePermissionGroup(ref PermissionGroupDeleteModel inputModel);
        void GetModulePermissionLookupJSON(ref string lookupJSON, int groupId, int requestingUserId = 0);
        void AssignPermissionToGroup(OrgAssignPermissionModel model);

    }
    public class ModulePermissionService : IModulePermissionService
    {
        private readonly PPNContextSp _ppnStoredProcs;
        public ModulePermissionService()
        {
            _ppnStoredProcs = new PPNContextSp();
        }

        public void DeleteModule(ref PPNModuleModel inputModel)
        {
            var sp = new StoredProc("[MOD.usp_Module_Delete]", typeof(PPNModuleGetModel));
            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@ModuleId", inputModel.ModuleId);
            p[1] = new SqlParameter("@MsgType", System.Data.SqlDbType.VarChar, 10);
            p[1].Direction = System.Data.ParameterDirection.Output;
            p[2] = new SqlParameter("@MsgText", System.Data.SqlDbType.VarChar, 200);
            p[2].Direction = System.Data.ParameterDirection.Output;
            _ppnStoredProcs.ExecSp(sp, p);
            inputModel.MsgType = Convert.ToString(p[1].Value);
            inputModel.MsgText = Convert.ToString(p[2].Value);
        }

        public void DeletePermissionGroup(ref PermissionGroupDeleteModel inputModel)
        {
            var sp = new StoredProc<PermissionGroupDeleteModel>().HasName("[PER.usp_Group_Delete]");
            _ppnStoredProcs.ExecSp(sp, inputModel);
        }

        public IEnumerable<PermissionGroupGetModel> GetPermissionGroupList(int orgId, int groupId)
        {
            var sp = new StoredProc("[PER.usp_Group_GetList]", typeof(PermissionGroupGetModel));
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@OrganizationId", orgId);
            p[1] = new SqlParameter("@GroupId", groupId);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            var data = rl.ToList<PermissionGroupGetModel>().ToList();
            return data;
        }

        public void GetModulePermissionLookupJSON(ref string lookupJSON,int groupId,int requestingUserId=0)
        {
            var sp = new StoredProc("[PER.usp_ModulePermission.JsonGet]");

            System.Data.SqlClient.SqlParameter[] p = new System.Data.SqlClient.SqlParameter[3];
            
            p[0] = new System.Data.SqlClient.SqlParameter("@JsonOutput", SqlDbType.VarChar, 88000);
            p[1] = new System.Data.SqlClient.SqlParameter("@GroupId", groupId);
            p[2] = new System.Data.SqlClient.SqlParameter("@RequestingUserId", requestingUserId);

            p[0].Direction = ParameterDirection.Output;
            _ppnStoredProcs.ExecSp(sp, p);
            lookupJSON = p[0].Value.ToString();
        }

        public List<PPNModuleGetModel> ListModules(int moduleId = 0)
        {
            var sp = new StoredProc("[MOD.usp_Module_GetList]", typeof(PPNModuleGetModel));
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@ModuleId", moduleId);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            var data = rl.ToList<PPNModuleGetModel>().ToList();
            return data;
        }

        public void SavePermissionGroup(ref PermissionGroupModel inputModel)
        {
            var sp = new StoredProc<PermissionGroupModel>().HasName("[PER.usp_Group_Update]");
            _ppnStoredProcs.ExecSp(sp, inputModel);
        }

        public void UpdateModule(ref PPNModuleModel model)
        {
            var sp = new StoredProc<PPNModuleModel>().HasName("[MOD.usp_Module_Update]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public void AssignPermissionToGroup(OrgAssignPermissionModel model)
        {
            var sp = new StoredProc<OrgAssignPermissionModel>().HasName("[PER.usp_AssignPermission_Update]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

    }
}
