using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations.Schema;
using System.Data;
using System.Text;
using CodeFirstStoredProcs;

namespace PPN.Entities.StoredProcedures.Models.Org
{

    /// <summary>
    /// Get input param
    /// </summary>
    //public partial class OrgKPMGetInput
    //{
    //    [StoredProcAttributes.Name("SeasonTeamId")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.Int)]
    //    public int SeasonTeamId { get; set; }

    //    [StoredProcAttributes.Name("SeasonYear")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.SmallInt)]
    //    public Int16 SeasonYear { get; set; }

    //    [StoredProcAttributes.Name("SeasonId")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.Int)]
    //    public int SeasonId { get; set; }

    //    [StoredProcAttributes.Name("OrganizationId")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.Int)]
    //    public int OrganizationId { get; set; }

    //    [StoredProcAttributes.Name("PageNumber")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.Int)]
    //    public int PageNumber { get; set; }

    //    [StoredProcAttributes.Name("PageSize")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.Int)]
    //    public int PageSize { get; set; }

    //    [StoredProcAttributes.Name("ShowAll")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.Int)]
    //    public int ShowAll { get; set; }

    //}


    /// <summary>
    /// update input param
    /// </summary>
    //public partial class OrgKPMUpdateInput
    //{
    //    [StoredProcAttributes.Name("ActionType")]
    //    [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
    //    public string ActionType { get; set; }

    //    [StoredProcAttributes.Name("KPMId")]
    //    [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
    //    public int KPMId { get; set; }

    //    [StoredProcAttributes.Name("OrganizationId")]
    //    [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
    //    public int OrganizationId { get; set; }

    //    [StoredProcAttributes.Name("UserId")]
    //    [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
    //    public int UserId { get; set; }

    //    [StoredProcAttributes.Name("SportsId")]
    //    [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
    //    public int SportsId { get; set; }

    //    [StoredProcAttributes.Name("KPMName")]
    //    [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
    //    public string KPMName { get; set; }

    //    [StoredProcAttributes.Name("ClassificationId")]
    //    [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
    //    public int ClassificationId { get; set; }

    //    [StoredProcAttributes.Name("ActivityId")]
    //    [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
    //    public int ActivityId { get; set; }

    //    [StoredProcAttributes.Name("MeasurementId")]
    //    [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
    //    public int MeasurementId { get; set; }

    //    [StoredProcAttributes.Name("ChartType")]
    //    [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
    //    public string ChartType { get; set; }


    //    [StoredProcAttributes.Name("CreatedBy")]
    //    [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
    //    public int CreatedBy { get; set; }

    //    [StoredProcAttributes.Name("CreatedDate")]
    //    [StoredProcAttributes.ParameterType(System.Data.SqlDbType.DateTime)]
    //    public DateTime CreatedDate { get; set; }

    //    [StoredProcAttributes.Name("UpdatedBy")]
    //    [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
    //    public int UpdatedBy { get; set; }

    //    [StoredProcAttributes.Name("UpdatedDate")]
    //    [StoredProcAttributes.ParameterType(System.Data.SqlDbType.DateTime)]
    //    public DateTime UpdatedDate { get; set; }

    //    [StoredProcAttributes.Name("DeletedBy")]
    //    [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
    //    public int DeletedBy { get; set; }

    //    [StoredProcAttributes.Name("DeletedDate")]
    //    [StoredProcAttributes.ParameterType(System.Data.SqlDbType.DateTime)]
    //    public DateTime DeletedDate { get; set; }


    //    [StoredProcAttributes.Name("ReturnPrimaryID")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
    //    [StoredProcAttributes.Direction(ParameterDirection.Output)]
    //    [StoredProcAttributes.Size(25)]
    //    public string ReturnPrimaryID { get; set; }

    //    [StoredProcAttributes.Name("MsgType")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
    //    [StoredProcAttributes.Direction(ParameterDirection.Output)]
    //    [StoredProcAttributes.Size(10)]
    //    public string MsgType { get; set; }

    //    [StoredProcAttributes.Name("MsgText")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
    //    [StoredProcAttributes.Direction(ParameterDirection.Output)]
    //    [StoredProcAttributes.Size(200)]
    //    public string MsgText { get; set; }

    //}
    /// <summary>
    /// get return param
    /// </summary>

    //public partial class OrgKPMModel
    //{
    //    public int SeasonTeamId { get; set; }

    //    public int OrganizationId { get; set; }
    //    public Int16 SeasonYear { get; set; }
    //    public int SeasonId { get; set; }
    //    public string SeasonName { get; set; }
    //    public int OrgTeamId { get; set; }
    //    public string TeamName { get; set; }
    //    public string TeamCode { get; set; }
    //    public string TeamMail { get; set; }
    //    public string TeamPhone { get; set; }
    //    //  public bool AllowCreateRoster { get; set; }
    //    public DateTime? RosterCreateDate { get; set; }
    //    public string RosterPhoto { get; set; }
    //    public bool IsActive { get; set; }
    //    // public int OrganizationId { get; set; }


    //}



}
