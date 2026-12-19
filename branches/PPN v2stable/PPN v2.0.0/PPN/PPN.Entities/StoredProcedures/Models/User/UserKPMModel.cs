using System;
using System.Collections.Generic;
using System.Data;
using CodeFirstStoredProcs;
using PPN.Entities.StoredProcedures.Models.Lookup;

namespace PPN.Entities.StoredProcedures.Models.User
{

    /// <summary>
    /// input param to retrieve value for KPM Base Table
    /// </summary>
    public class OrgKPMBase_GetInput
    {
        [StoredProcAttributes.Name("KPMId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int KPMId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("SportsId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int SportsId { get; set; }

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int UserId { get; set; }


        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PageNumber { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PageSize { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int ShowAll { get; set; }

    }

    /// <summary>
    /// KPM  Model Contains 
    /// #1 List of KPM measure at performance center
    /// #2 Pagination for KPM Measure at performance center
    /// #3 List of KPM Bio metric chart Front
    /// #4 List of KPM Bio Metric Chart Back
    /// </summary>
    public class OrgUserKPMModel
    {
        public IList<KPMPPcenterModel> KPMPCenter { get; set; }
        public Pagination KPMCenter_Pagination { get; set; } 

        //public KPMBioMetricFrontModel KPMBioMetricFront { get; set; }
        //public KPMBioMetricBackModel KPMBioMetricBack { get; set; }
    }

    public class KPMPPcenterModel {
        public int KPMId { get; set; }
        public int? OrganizationId { get; set; }
        public int UserId { get; set; }
        public string KPMName { get; set; }
        public int ClassificationId { get; set; }
        public string ClassificationName { get; set; }
        public int SportsId { get; set; }
        public int ActivityId{ get; set; }
        public string ActivityName { get; set; }
        public int MeasurementId { get; set; }
        public string MeasurementShortName { get; set; }
        public string ChartType { get; set; }
    }
    /// <summary>
    /// KPM Bio metric chart front
    /// </summary>
    public class KPMBioMetricFrontModel
    {
    
    }
    /// <summary>
    /// KPM Bio metric Chart Back
    /// </summary>

    public class KPMBioMetricBackModel
    {

    }

    public class OrgKPMBase_UpdateInput
    {
        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("KPMId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int KPMId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? UserId { get; set; }

        [StoredProcAttributes.Name("SportsId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int SportsId { get; set; }

        [StoredProcAttributes.Name("KPMName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string KPMName { get; set; }

        [StoredProcAttributes.Name("ClassificationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int ClassificationId { get; set; }

        [StoredProcAttributes.Name("ActivityId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int ActivityId { get; set; }

        [StoredProcAttributes.Name("MeasurementId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int MeasurementId { get; set; }

        [StoredProcAttributes.Name("ChartType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ChartType { get; set; }


        [StoredProcAttributes.Name("CreatedBy")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int CreatedBy { get; set; }

        [StoredProcAttributes.Name("CreatedDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? CreatedDate { get; set; }

        [StoredProcAttributes.Name("UpdatedBy")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int UpdatedBy { get; set; }

        [StoredProcAttributes.Name("UpdatedDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? UpdatedDate { get; set; }

        [StoredProcAttributes.Name("DeletedBy")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int DeletedBy { get; set; }

        [StoredProcAttributes.Name("DeletedDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? DeletedDate { get; set; }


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
        [StoredProcAttributes.Size(200)]
        public string MsgText { get; set; }

    }


}
