using System;
using System.Data;
using CodeFirstStoredProcs;
using PPN.Entities.StoredProcedures.Models.Lookup;
using System.Collections.Generic;

namespace PPN.Entities.StoredProcedures.Models.Reports
{
    public class PlayerRankingHeightAndWeightPagination : PaginationModel
    {
        public List<PlayerRankingHeightAndWeightModel> PlayerRankingHeightAndWeightModel { get; set; }
    }
    public class PlayerRankingHeightAndWeightModel
    {
        public int UserId { get; set; }
        public string PlayerName { get; set; }
        public int PlayerId { get; set; }

        public string Positions { get; set; }
        public string Height { get; set; }
        public string Weight { get; set; }







    }

    public class PlayerRankingBiometricsPagination : PaginationModel
    {
        public List<PlayerRankingBiometrics> PlayerRankingBiometrics { get; set; }
    }

    public class PlayerRankingBiometrics
    {
        public int UserId { get; set; }
        public int PlayerId { get; set; }
        public string PlayerName { get; set; }
        public string Wingspan { get; set; }
        public string Positions { get; set; }
        public string BodyFatPercentage { get; set; }
        public string HeartRate { get; set; }
        public string BloodPressure { get; set; }

    }
    public class PlayerRankingInputModel
    {

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("SeasonId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int SeasonId { get; set; }

        [StoredProcAttributes.Name("SeasonTeamId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int SeasonTeamId { get; set; }

        [StoredProcAttributes.Name("UserIds")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string UserIds { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }


        [StoredProcAttributes.Name("Field")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]


        public string Field { get; set; }

        [StoredProcAttributes.Name("Dir")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Dir { get; set; }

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

    public class ActivityReportPagination : PaginationModel
    {
        public List<ActivityReport> ActivityReports { get; set; }
    }
    public class ActivityReport
    {
        public int UserId { get; set; }
        public string PlayerName { get; set; }
        public decimal? MeasuredValue { get; set; }
        public decimal? EvaluationPoint { get; set; }
    }

    public class ActivityReportInputModel
    {
        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("ActivityId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int ActivityId { get; set; }

        [StoredProcAttributes.Name("SeasonId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int SeasonId { get; set; }

        [StoredProcAttributes.Name("SeasonTeamId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int SeasonTeamId { get; set; }

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? UserId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }


        [StoredProcAttributes.Name("Field")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Field { get; set; }

        [StoredProcAttributes.Name("Dir")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Dir { get; set; }

        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PageNumber { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PageSize { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int ShowAll { get; set; }

        [StoredProcAttributes.Name("MeasurementTypeId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? MeasurementTypeId { get; set; }

        [StoredProcAttributes.Name("LowestValueAtTop")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? LowestValueAtTop { get; set; }


    }

    public class ActivityMeasurementReportInputModel
    {
        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("ActivityId")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ActivityId { get; set; }

        [StoredProcAttributes.Name("EventMetaId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]

        public int EventMetaId { get; set; }

        [StoredProcAttributes.Name("NumOfRow")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]

        public int NumOfRow { get; set; }

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? UserId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

    }

    public class ActivityMeasurementComparisonReportInputModel
    {
        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("ActivityId")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ActivityId { get; set; }

        [StoredProcAttributes.Name("EventMetaId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int EventMetaId { get; set; }

        [StoredProcAttributes.Name("EventMetaId2")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int EventMetaId2 { get; set; }

        [StoredProcAttributes.Name("NumOfRow")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int NumOfRow { get; set; }

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? UserId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

    }

    public class ActivityReportMeasurement
    {
        public int UserId { get; set; }
        public string PlayerName { get; set; }
        public string ActivityName { get; set; }
        public int PBActivityId { get; set; }
        public string MeasuredValue { get; set; }
        public string MeasuredValue2 { get; set; }
        public string MeasuredValue3 { get; set; }
        public decimal? EvaluationPoint { get; set; }
        

    }


    public class ActivityReportMeasurementComparison
    {
        public int RowNumber { get;set; }
        public int UserId { get; set; }
        public int EventMetaId { get; set; }
        public string EventStartDate { get; set; }
        public int DaysBetweenEvents { get; set; }
        public string PlayerName { get; set; }
        public string DOB { get; set; }
        public int Age { get; set; }
        public string ActivityName { get; set; }
        public int PBActivityId { get; set; }
        public string MeasuredValue { get; set; }
        public string MeasuredValue2 { get; set; }
        public string MeasuredValue3 { get; set; }
        public decimal? EvaluationPoint { get; set; }
        public int DefaultRankingMeasurement { get; set; }
        public bool IsLowestBest1 { get; set; }
        public bool IsLowestBest2 { get; set; }
        public bool IsLowestBest3 { get; set; }
       // public string OrganizationName { get; set; }
    }


    public class ActivityReportMeasurementFinal
    {
        public int UserId { get; set; }
        public string PlayerName { get; set; }
        public string ActivityName { get; set; }
        public int PBActivityId { get; set; }
        public string MeasuredValue { get; set; }
        public string MeasuredValue2 { get; set; }
        public string MeasuredValue3 { get; set; }

        public string EvaluationPoint { get; set; }
    }

    public class ActivityReportMeasurementComparisonFinal
    {
        public int UserId { get; set; }
        public int EventMetaId { get; set; }
        public string PlayerName { get; set; }
        public string ActivityName { get; set; }
        public int PBActivityId { get; set; }
        public string MeasuredValue { get; set; }
        public string MeasuredValue2 { get; set; }
        public string MeasuredValue3 { get; set; }
        public string EvaluationPoint { get; set; }
        public int DefaultRankingMeasurement { get; set; }
        public bool IsLowestBest1 { get; set; }
        public bool IsLowestBest2 { get; set; }
        public bool IsLowestBest3 { get; set; }
    }


    public class ActivityReportMeasurementUnits
    {
        public string ActivityName { get; set; }
        public int PBActivityId { get; set; }
        public string MeasuredValue { get; set; }
        public string MeasuredValue2 { get; set; }
        public string MeasuredValue3 { get; set; }
        public string MeasuredValueUnit { get; set; }
        public string MeasuredValueUnit2 { get; set; }
        public string MeasuredValueUnit3 { get; set; }

    }

    public class ActivityReportMeasurementOutput
    {
        public ActivityReportMeasurementUnits activityReportMeasurementUnits { get; set; }
        public List<ActivityReportMeasurement> ActivityReportMeasurements { get; set; }

    }
    public class ActivityReportMeasurementOutputDerived
    {
        public string ActivityName { get; set; }
        public int PBActivityId { get; set; }
        public string MeasuredValue { get; set; }
        public string MeasuredValue2 { get; set; }
        public string MeasuredValue3 { get; set; }
        public string MeasuredValueUnit { get; set; }
        public string MeasuredValueUnit2 { get; set; }
        public string MeasuredValueUnit3 { get; set; }
        public List<ActivityReportMeasurementFinal> ActivityReportMeasurements { get; set; } //change for sec test
    }

    public class ActivityReportMeasurementComparisonOutputDerived
    {
        public ActivityComparisonBasicInfoForDisplay activityComparisonBasicInfoForDisplay { get; set; }
        public List<ActivityComparisonFinalOutputForDisplay> activityComparisonFinalOutputForDisplay { get; set; }
        //public List<ActivityReportMeasurementComparison> activityReportMeasurementComparisons { get; set; }
        //public List<ActivityReportMeasurementUnits> activityReportMeasurementUnits { get; set; }
    }

    public class ActivityComparisonFinalOutputForDisplay
    {
        public int ActivityId { get; set; }
        public string ActivityName { get; set; }
        public decimal BenchMarkScore { get; set; }
        public decimal Rescore { get; set; }
        public decimal Improvement { get; set; }
        public string Color { get; set; }
        public string ColorCode { get; set; }
    }

    public class ActivityComparisonBasicInfoForDisplay
    {
        public string PlayerName { get; set; }
        public string DOB { get; set; }
        public int Age { get; set; }
        public string EventStartDateofBenchmarkEvent { get; set; }
        public string EventStartDateofRetestEvent { get; set; }
        public string OrganizationName { get; set; }
        public int DaysBetweenEvents { get; set; }
    }

    public class FinalModel
    {
        public List<ActivityReportMeasurementOutputDerived> Reports { get; set; }
    }

    #region ActivityHistoryInputModel
    public class ActivityHistoryInputModel
    {
        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("ActivityId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int ActivityId { get; set; }

        [StoredProcAttributes.Name("SeasonTeamId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]

        public int SeasonTeamId { get; set; }

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string UserId { get; set; }

        [StoredProcAttributes.Name("StartDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? StartDate { get; set; }

        [StoredProcAttributes.Name("EndDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? EndDate { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

    }

    public class PlayerActivityHistory
    {
        public int UserId { get; set; }
        public string PlayerName { get; set; }
    }

    public class PlayerActivityHistoryMeasurement
    {
        public int UserId { get; set; }
        public string MeasuredValue { get; set; }
        public string MeasuredValue2 { get; set; }
        public string MeasuredValue3 { get; set; }

        public decimal? EvaluationPoint { get; set; }

        public DateTime? CreatedDate { get; set; }

    }

    public class PlayerActivityHistoryFinal
    {
        public List<ActivityReportMeasurementUnits> activityReportMeasurementUnits { get; set; }
        public List<PlayerActivityHistory> playerList { get; set; }
        public List<PlayerActivityHistoryMeasurement> playerActivityHistoryMeasurement { get; set; }
    }

    public class PlayerActivityMeasurement
    {
        public int UserId { get; set; }
        public string PlayerName { get; set; }
        public List<PlayerActivityHistoryMeasurement> playerActivityHistoryMeasurement { get; set; }
    }
    public class PlayerActivityHistoryFinalOutPut
    {
        public ActivityDetail activityReportMeasurementUnits { get; set; }

        public List<PlayerActivityMeasurement> PlayerActivityMeasurementList { get; set; }
    }

    public class ActivityDetail
    {
        public string ActivityName { get; set; }
        public int PBActivityId { get; set; }
        public string MeasuredValue { get; set; }
        public string MeasuredValue2 { get; set; }
        public string MeasuredValue3 { get; set; }
        public string MeasuredValueUnit { get; set; }
        public string MeasuredValueUnit2 { get; set; }
        public string MeasuredValueUnit3 { get; set; }

        public List<Measurement> measurementDetail { get; set; }
    }
    public class Measurement
    {
        public string MeasurementValue { get; set; }
        public string MeasurementUnit { get; set; }
    }
    #endregion
    // 7/1/2016 raj

    #region PlayerProgressreport
    public class PlayerProgressReportInputModel
    {
        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrganizationId { get; set; }
        [StoredProcAttributes.Name("CompareToOrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int CompareToOrganizationId { get; set; }

        [StoredProcAttributes.Name("ActivityId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int ActivityId { get; set; }

        [StoredProcAttributes.Name("SeasonTeamId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]

        public int SeasonTeamId { get; set; }
        [StoredProcAttributes.Name("CompareToSeasonTeamId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]

        public int CompareToSeasonTeamId { get; set; }

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int UserId { get; set; }
        [StoredProcAttributes.Name("CompareToUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int CompareToUserId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

    }

    public class ProgressReportMeasurement
    {
        public int Id { get; set; }
        public string Name { get; set; }
        public decimal? MeasuredValue { get; set; }
        public decimal? MeasuredValue2 { get; set; }
        public decimal? MeasuredValue3 { get; set; }

        public decimal? EvaluationPoint { get; set; }
    }

    public class ProgressReportMeasurementFinal
    {
        public List<ActivityReportMeasurementUnits> activityReportMeasurementUnits { get; set; }
        public List<ProgressReportMeasurement> progressReportMeasurementModel { get; set; }
    }

    public class ProgressReportMeasurementFinalOutput
    {
        public ActivityReportMeasurementUnits activityReportMeasurementUnit { get; set; }
        public ProgressReportMeasurement progressReportMeasurementModel { get; set; }
        public ProgressReportMeasurement progressReportMeasurementComparedToModel { get; set; }
    }
    #endregion
    // 7/29/2016 raj
    #region MeasurementForTryout
    public class PlayerActivityMeasurementTryout
    {
        public int UserId { get; set; }
        public string PlayerName { get; set; }
        public List<ActivityDetailForTryout> ActivityDetail { get; set; }
    }

    public class ActivityDetailForTryout
    {
        public int PBActivityId { get; set; }
        public string ActivityName { get; set; }
        public string MeasuredValue { get; set; }
        public string MeasuredValue2 { get; set; }
        public string MeasuredValue3 { get; set; }
        public string MeasuredValueUnit { get; set; }
        public string MeasuredValueUnit2 { get; set; }
        public string MeasuredValueUnit3 { get; set; }
        public PlayerActivityHistoryMeasurement PlayerMeasurementList { get; set; }
    }
    public class ActivityReportMeasurementOutputForTryout
    {
        public List<ActivityReportMeasurementUnits> activityReportMeasurementUnits { get; set; }
        public List<ActivityReportMeasurement> ActivityReportMeasurements { get; set; }

    }
    #endregion

    public class PlayerActivityLogReportModel
    {
        public DateTime? ActivityMeasuredDate { get; set; }
        public DateTime? EventStartDate { get; set; }
        public int PBActivityId { get; set; }
        public string ActivityName { get; set; }
        public string MeasuredValue { get; set; }
        public string MeasuredValue2 { get; set; }
        public string MeasuredValue3 { get; set; }
        public string MeasurementUnitShortName { get; set; }
        public string MeasurementUnitShortName2 { get; set; }
        public string MeasurementUnitShortName3 { get; set; }
        public string PaymentStatusName { get; set; }
        public string ActivityCompleteStatus { get; set; }
        public string MeasurementReps { get; set; }
        public int? Reps { get; set; }
        public int? SetOrder { get; set; }
        public int? PlayerActivitySetId { get; set; }
        public int? ActivityDuration { get; set; }
        public string MeasurementTypeName { get; set; }
        public string MeasurementTypeName2 { get; set; }
        public string MeasurementTypeName3 { get; set; }
        public bool CanEdit { get; set; }
        public Int64? EventMetaId { get; set; }
        public int? PlayerDailyActivityLogId { get; set; }

        public int? TryoutId { get; set; }
        public int? PBTemplateActivityId { get; set; }

        public string UnitDataType1 { get; set; }
        public string UnitDataType2 { get; set; }
        public string UnitDataType3 { get; set; }

        // public int? PlayerActivitySetId { get; set; }
    }

    public partial class PlayerActivityLogReportModel_Pagination
    {
        public List<PlayerActivityLogReportModel> PlayerActivityLogReportModelByGuid { get; set; }
        public Pagination pagination { get; set; }
    }

    public class PlayerActivityLogReportInputModel
    {
        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? UserId { get; set; }

        [StoredProcAttributes.Name("PlayerId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PlayerId { get; set; }

        [StoredProcAttributes.Name("SportsId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? SportsId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("FromDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? FromDate { get; set; }

        [StoredProcAttributes.Name("ToDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? ToDate { get; set; }

        [StoredProcAttributes.Name("PBActivityIds")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string PBActivityIds { get; set; }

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

    }

    public class PlayerActivityLogReportByGuidInputModel
    {
        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? UserId { get; set; }

        [StoredProcAttributes.Name("PlayerId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PlayerId { get; set; }

        [StoredProcAttributes.Name("SportsId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? SportsId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("FromDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? FromDate { get; set; }

        [StoredProcAttributes.Name("ToDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? ToDate { get; set; }

        [StoredProcAttributes.Name("PBActivityIds")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string PBActivityIds { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PageNumber { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PageSize { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int ShowAll { get; set; }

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

    }

}


