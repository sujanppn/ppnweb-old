using CodeFirstStoredProcs;
using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Data;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.StoredProcedures.Models.Permission
{
    public class PPNModule
    {
        
    }

    #region AdminPanel
    public class PPNModuleModel {
        [StoredProcAttributes.Name("ModuleId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int ModuleId { get; set; }

        [StoredProcAttributes.Name("ModuleName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Size(80)]
        public string ModuleName { get; set; }

        [StoredProcAttributes.Name("LookupName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Size(80)]
        public string LookupName { get; set; }

        [StoredProcAttributes.Name("IsActive")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool IsActive { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryId")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
        public string ReturnPrimaryId { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(200)]
        public string MsgText { get; set; }
    }
    public class PPNModuleGetModel {
        /// <summary>
        /// ModuleId
        /// </summary>
        /// 
        public int? ModuleId { get; set; }

        /// <summary>
        /// Module Name
        /// </summary>
        /// 
        [Display(Name = "Module Name")]
        public string ModuleName { get; set; }

        /// <summary>
        /// Lookup Name
        /// </summary>
        /// 
        [Display(Name = "Lookup Name")]
        public string LookupName { get; set; }

        /// <summary>
        /// IsActive : Default value is true.
        /// </summary>
        /// 
        [Display(Name = "Is Active?")]
        public bool IsActive { get; set; }
    }
    #endregion

    #region UI

    public class PermissionGroupGetModel {
        public int OrganizationId { get; set; }
        public int GroupId { get; set; }
        public string GroupName { get; set; }
        public bool IsActive { get; set; }
    }

    public class PermissionGroupModel {
        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("GroupId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int GroupId { get; set; }

        [StoredProcAttributes.Name("GroupName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string GroupName { get; set; }

        [StoredProcAttributes.Name("IsActive")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool IsActive { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryId")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
        public string ReturnPrimaryId { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(200)]
        public string MsgText { get; set; }
    }

    public class PermissionGroupDeleteModel {

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("GroupId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int GroupId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryId")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
        public string ReturnPrimaryId { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(200)]
        public string MsgText { get; set; }
    }

    public class OrgAssignPermissionModel {

        [StoredProcAttributes.Name("GroupWithPermission")]
        [StoredProcAttributes.ParameterType(SqlDbType.Structured)]
        public IEnumerable<GroupModulePermissionModel> GroupWithPermission { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryId")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
        public string ReturnPrimaryId { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(200)]
        public string MsgText { get; set; }
    }


    /// <summary>
    /// Class representing a row of data for a table valued parameter.  
    /// Property names (or Name attribute) must match table type column names
    /// </summary>
    [StoredProcAttributes.Schema("dbo")]
    [StoredProcAttributes.TableName("GroupPermissionType")]
    public class GroupModulePermissionModel
    {
        [StoredProcAttributes.Name("GroupId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        [StoredProcAttributes.Size(512)] 
        public int GroupId { get; set; }

        [StoredProcAttributes.Name("ModuleId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        [StoredProcAttributes.Size(512)] 
        public int ModuleId { get; set; }

        [StoredProcAttributes.Name("PermissionId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        [StoredProcAttributes.Size(512)] 
        public int PermissionId { get; set; }
    }
    #endregion
}
