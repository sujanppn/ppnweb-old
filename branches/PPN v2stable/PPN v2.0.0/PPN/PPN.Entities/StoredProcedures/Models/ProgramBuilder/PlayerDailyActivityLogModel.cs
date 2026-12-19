using System;
using System.Data;
using CodeFirstStoredProcs;
using PPN.Entities.StoredProcedures.Models.Lookup;
using System.Collections.Generic;

namespace PPN.Entities.StoredProcedures.Models.ProgramBuilder
{
    public class PlayerDailyActivityLogModel
    {
        public int Id { get; set; }
        public int OrgId { get; set; }
        public DateTime Date { get; set; }
        public string Description { get; set; }
        public string MeasurementRep { get; set; }
        public string OrganizationName { get; set; }
        public int? PBActivityId { get; set; }
        public decimal? MeasuredValue1 { get; set; }
        public decimal? MeasuredValue2 { get; set; }
        public decimal? MeasuredValue3 { get; set; }
        public string ActivityName { get; set; }
        public string MeasurementUnitShortName1 { get; set; }
        public string MeasurementUnitShortName2 { get; set; }
        public string MeasurementUnitShortName3 { get; set; }
        public string MeasurementUnitName1 { get; set; }
        public string MeasurementUnitName2 { get; set; }
        public string MeasurementUnitName3 { get; set; }
        public string MeasurementTypeName1 { get; set; }
        public string MeasurementTypeName2 { get; set; }
        public string MeasurementTypeName3 { get; set; }
    }

    public class PlayerDailyActivityLogPaginationModel : PaginationModel
    {
        public List<PlayerDailyActivityLogModel> DailyActivityLog { get; set; }
    }

    public partial class PlayerDailyActivityLog_GetInput
    {

        [StoredProcAttributes.Name("OrgId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrgId { get; set; }

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int UserId { get; set; }

        [StoredProcAttributes.Name("Date")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? Date { get; set; }

        [StoredProcAttributes.Name("Description")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Description { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? RequestingUserId { get; set; }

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

    public partial class PlayerDailyActivityLog_UpdateInput
    {
        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("Id")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? Id { get; set; }

        [StoredProcAttributes.Name("OrgId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? OrgId { get; set; }

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int UserId { get; set; }

        [StoredProcAttributes.Name("Date")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.DateTime)]
        public DateTime? Date { get; set; }

        [StoredProcAttributes.Name("Description")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string Description { get; set; }

        [StoredProcAttributes.Name("MeasurementRep")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string MeasurementRep { get; set; }

        [StoredProcAttributes.Name("CreatedBy")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? CreatedBy { get; set; }

        [StoredProcAttributes.Name("UpdatedBy")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? UpdatedBy { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? RequestingUserId { get; set; }

        [StoredProcAttributes.Name("PBActivityId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? PBActivityId { get; set; }
        [StoredProcAttributes.Name("MeasuredValue1")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Decimal)]
        public decimal? MeasuredValue1 { get; set; }
        [StoredProcAttributes.Name("MeasuredValue2")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Decimal)]
        public decimal? MeasuredValue2 { get; set; }
        [StoredProcAttributes.Name("MeasuredValue3")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Decimal)]
        public decimal? MeasuredValue3 { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryID")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
        public string ReturnPrimaryID { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(100)]
        public string MsgText { get; set; }

    }


}
