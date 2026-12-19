using System;
using System.Collections.Generic;
using System.Data;
using CodeFirstStoredProcs;
using PPN.Entities.StoredProcedures.Models.Lookup;

namespace PPN.Entities.StoredProcedures.Models.Org
{
    #region OrganizationApp
    public class OrganizationAppModel
    {
        public int OrganizationAppId { get; set; }
        public string Name { get; set; }
        public string URL { get; set; }
        public string ImageURL { get; set; }
        public int? OrganizationId { get; set; }
        public bool? DisplayInChildOrg { get; set; }

    }

    public class OrganizationAppPaginationModel
    {
        public IList<OrganizationAppModel> OrganizationAppModels { get; set; }
        public Pagination Pagination { get; set; }
    }
    public class OrganizationApp_GetInput
    {
        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PageNumber { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PageSize { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int ShowAll { get; set; }

    }

    public class OrganizationApp_UpdateInput
    {
        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("OrganizationAppId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrganizationAppId { get; set; }

        [StoredProcAttributes.Name("Name")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Name { get; set; }

        [StoredProcAttributes.Name("URL")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string URL { get; set; }

        [StoredProcAttributes.Name("ImageURL")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ImageURL { get; set; }
        
        [StoredProcAttributes.Name("DisplayInChildOrg")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? DisplayInChildOrg { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("CreatedBy")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? CreatedBy { get; set; }

        [StoredProcAttributes.Name("CreatedOnUTC")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? CreatedOnUTC { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryID")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
        public string ReturnPrimaryID { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(100)]
        public string MsgText { get; set; }

    }
    #endregion

    #region CoachApp
    public class CoachApp_UpdateInput
    {
        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("CoachAppId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int CoachAppId { get; set; }

        [StoredProcAttributes.Name("Name")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Name { get; set; }

        [StoredProcAttributes.Name("URL")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string URL { get; set; }

        [StoredProcAttributes.Name("ImageURL")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ImageURL { get; set; }

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? UserId { get; set; }

        [StoredProcAttributes.Name("CreatedBy")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? CreatedBy { get; set; }

        [StoredProcAttributes.Name("CreatedOnUTC")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? CreatedOnUTC { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryID")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
        public string ReturnPrimaryID { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(100)]
        public string MsgText { get; set; }

    }

    public class CoachAppModel
    {
        public int CoachAppId { get; set; }
        public string Name { get; set; }
        public string URL { get; set; }
        public string ImageURL { get; set; }
        public int? UserId { get; set; }

    }

    #endregion
}
