using System.Data;
using CodeFirstStoredProcs;

namespace PPN.Entities.StoredProcedures.Models.ProgramBuilder
{

    public class PlayerActivityMeasurementLogInputModel
    {

        [StoredProcAttributes.Name("TryoutId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? TryoutId { get; set; }

        [StoredProcAttributes.Name("PBTemplateActivityId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PBTemplateActivityId { get; set; }

        [StoredProcAttributes.Name("MeasuredValue")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal? MeasuredValue { get; set; }

        [StoredProcAttributes.Name("MeasuredValue2")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal? MeasuredValue2 { get; set; }
        [StoredProcAttributes.Name("MeasuredValue3")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal? MeasuredValue3 { get; set; }

        [StoredProcAttributes.Name("HasAccuracy")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? HasAccuracy { get; set; }

        [StoredProcAttributes.Name("AccuracyValue")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal? AccuracyValue { get; set; }

        [StoredProcAttributes.Name("Strikes")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? Strikes { get; set; }

        [StoredProcAttributes.Name("Balls")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? Balls { get; set; }

        [StoredProcAttributes.Name("Reps")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? Reps { get; set; }

        [StoredProcAttributes.Name("SetOrder")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? SetOrder { get; set; }

        [StoredProcAttributes.Name("Duration")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? Duration { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(500)]
        public string MsgText { get; set; }

        [StoredProcAttributes.Name("MsgCode")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(100)]
        public string MsgCode { get; set; }

        [StoredProcAttributes.Name("Overwrite")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? Overwrite { get; set; }

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? UserId { get; set; }
        
    }
   
    public class PlayerActivityMeasurementEvaluationInputModel
    {

        [StoredProcAttributes.Name("TryoutId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? TryoutId { get; set; }

        [StoredProcAttributes.Name("PBTemplateActivityId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PBTemplateActivityId { get; set; }

        [StoredProcAttributes.Name("EvaluationPoint")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? EvaluationPoint { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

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

    public class PlayerActivityGroupNote_SpInputModel
    {

        [StoredProcAttributes.Name("TryoutId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? TryoutId { get; set; }

        [StoredProcAttributes.Name("Note")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Note { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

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

    public class PlayerActivityNote_SpInputModel
    {

        [StoredProcAttributes.Name("TryoutId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? TryoutId { get; set; }

        [StoredProcAttributes.Name("PBTemplateActivityId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PBTemplateActivityId { get; set; }

        [StoredProcAttributes.Name("Note")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Note { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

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

    public class PlayerActivityNote_SpGetInputModel
    {

        [StoredProcAttributes.Name("TryoutId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? TryoutId { get; set; }

        [StoredProcAttributes.Name("PBTemplateActivityId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PBTemplateActivityId { get; set; }
        
        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }
        
    }

    public class PbTemplateCoachSummary_SpInputModel
    {

        [StoredProcAttributes.Name("TryoutId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? TryoutId { get; set; }

        [StoredProcAttributes.Name("Strength")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Strength { get; set; }

        [StoredProcAttributes.Name("Weakness")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Weakness { get; set; }

        [StoredProcAttributes.Name("ActionPlan")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ActionPlan { get; set; }

        [StoredProcAttributes.Name("CoachNotes")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CoachNotes { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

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


    public class CopyProgramToOrg_SpInputModel
    {

        [StoredProcAttributes.Name("PBTemplateIds")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string PBTemplateIds { get; set; }

        [StoredProcAttributes.Name("FromOrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int FromOrganizationId { get; set; }

        [StoredProcAttributes.Name("ToOrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int ToOrganizationId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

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
