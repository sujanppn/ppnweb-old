using System;
using System.Data;
using CodeFirstStoredProcs;
using PPN.Entities.StoredProcedures.Models.Lookup;
using System.Collections.Generic;
using Newtonsoft.Json;

namespace PPN.Entities.StoredProcedures.Models.Reports
{
    public class SeasonTeamGameYearlyAvailableReportGetInput
    {
        [StoredProcAttributes.Name("FromYear")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? FromYear { get; set; }

        [StoredProcAttributes.Name("ToYear")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? ToYear { get; set; }

        [StoredProcAttributes.Name("SeasonTeamId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? SeasonTeamId { get; set; }
        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? RequestingUserId { get; set; }

        [StoredProcAttributes.Name("IsSystemRequest")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsSystemRequest { get; set; }


    }

    public class SeasonTeamGameYearlyAvailableReportModel
    {
        public Int64? RowNumber { get; set; }
        public DateTime? StartDate { get; set; }
        public int? SeasonYear { get; set; }
        public decimal? AvailablePercent { get; set; }
    }





    public class SeasonTeamGameAvailableReportModel
    {

        public Int64? GameRosterId { get; set; }
        public DateTime? StartDate { get; set; }
        public int? Available { get; set; }
        public int? OnLoan { get; set; }
        public int? UnAvailable { get; set; }


    }
    public class TryoutReportInputModel
    {
        [StoredProcAttributes.Name("StartDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? StartDate { get; set; }

        [StoredProcAttributes.Name("EndDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? EndDate { get; set; }

        [StoredProcAttributes.Name("SearchText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string SearchText { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("TimeZoneIdentifier")]
        [StoredProcAttributes.ParameterType(SqlDbType.NVarChar)]
        public string TimeZoneIdentifier { get; set; }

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
        public int? ShowAll { get; set; }

    }
    public class TryoutReportPlayerInputModel
    {


        [StoredProcAttributes.Name("EventMetaId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? EventMetaId { get; set; }

        [StoredProcAttributes.Name("ActivityIds")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ActivityIds { get; set; }

        [StoredProcAttributes.Name("showAllPlayer")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? ShowAllPlayer { get; set; }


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

    public class TryoutReportModel
    {
        public Int64 EventMetaId { get; set; }
        public DateTime StartDate { get; set; }
        public DateTime EndDate { get; set; }
        public string EventTitle { get; set; }
        public int ProgramTemplateId { get; set; }
        public string Location { get; set; }
        public string SeasonName { get; set; }
        public int TryoutJoinedCnt { get; set; }
        public int TryoutCompletedCnt { get; set; }
    }
    public class TryoutReportPagination : PaginationModel
    {
        public List<TryoutReportModel> TryoutReportModel { get; set; }
    }


    public class TryoutReportPlayerModel
    {
        public int UserId { get; set; }
        public int? TryoutId { get; set; }
        public string PlayerName { get; set; }
        public DateTime? BirthDate { get; set; }
        public string ProfileImage { get; set; }
        public string UserEmail { get; set; }
        public int? Height { get; set; }
        public int? HeightInFeet { get; set; }
        public int? HeightInInch { get; set; }
        public decimal? Weight { get; set; }
        public string WeightUnit { get; set; }
        public Int16? GradYear { get; set; }
        public string PhoneNumber { get; set; }
        public string Attendance { get; set; }
        public string StatusName { get; set; }
        public decimal? AverageScore { get; set; }
        public string AverageScoreColorCode { get; set; }
        public int? AverageRanking { get; set; }
        public string OrganizationName { get; set; }
        public int? OrganizationId { get; set; }
        public string OrganizationLogo { get; set; }
        private object _activityMeasurements;
        public object ActivityMeasurements
        {
            get
            {
                if (_activityMeasurements == null)
                    return null;
                try
                {
                    return JsonConvert.DeserializeObject(_activityMeasurements.ToString());
                }
                catch (Exception ex)
                {
                    //ErrorSignal.FromCurrentContext().Raise(new Exception(orgSeasonTeam.MsgText));
                    return null;
                }

            }
            set { _activityMeasurements = value; }
        }

        public string UnitDataType { get; set; }
    }


    public class TryoutActivityReportDetail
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

    public class TryoutReportPlayerPagination : PaginationModel
    {
        //public List<TryoutActivityReportDetail> TryoutActivityReportDetails { get; set; }
        public List<TryoutReportPlayerModel> TryoutReportPlayers { get; set; }

    }


    public class PlayerReportHubInputModel
    {
        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("SportId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int SportId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("RootURL")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string RootURL { get; set; }

        [StoredProcAttributes.Name("FirstName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string FirstName { get; set; }

        [StoredProcAttributes.Name("LastName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string LastName { get; set; }

        [StoredProcAttributes.Name("SearchUserEmail")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string SearchUserEmail { get; set; }

        [StoredProcAttributes.Name("SearchGender")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string SearchGender { get; set; }

        [StoredProcAttributes.Name("SearchAvailableId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int SearchAvailableId { get; set; }

        [StoredProcAttributes.Name("SearchWeight")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int SearchWeight { get; set; }

        [StoredProcAttributes.Name("SearchHeight")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int SearchHeight { get; set; }

        [StoredProcAttributes.Name("SearchAge")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int SearchAge { get; set; }

        [StoredProcAttributes.Name("SearchSeasonTeamId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int SearchSeasonTeamId { get; set; }

        [StoredProcAttributes.Name("SearchStatusId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int SearchStatusId { get; set; }

        [StoredProcAttributes.Name("SearchGraduationYear")]
        [StoredProcAttributes.ParameterType(SqlDbType.SmallInt)]
        public int SearchGraduationYear { get; set; }

        [StoredProcAttributes.Name("Height")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int Height { get; set; }

        [StoredProcAttributes.Name("HeightOperator")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string HeightOperator { get; set; }

        [StoredProcAttributes.Name("Field")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Field { get; set; }

        [StoredProcAttributes.Name("Direction")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Direction { get; set; }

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

    public class EventListByFilterInputModel
    {
        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("FromDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? FromDate { get; set; }

        [StoredProcAttributes.Name("ToDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? ToDate { get; set; }

        [StoredProcAttributes.Name("TimeZoneIdentifier")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string TimeZoneIdentifier { get; set; }

        [StoredProcAttributes.Name("SeasonId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? SeasonId { get; set; }

        [StoredProcAttributes.Name("EventTypeLookUpName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string EventTypeLookUpName { get; set; }
        [StoredProcAttributes.Name("IsSurvey")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]

        public bool? IsSurvey { get; set; }

        [StoredProcAttributes.Name("ProgramType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ProgramType { get; set; }

        [StoredProcAttributes.Name("SearchText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string SearchText { get; set; }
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
    public class PlayerEventListInputModel
    {
        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int UserId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("FromDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? FromDate { get; set; }

        [StoredProcAttributes.Name("ToDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? ToDate { get; set; }

        [StoredProcAttributes.Name("TimeZoneIdentifier")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string TimeZoneIdentifier { get; set; }

        [StoredProcAttributes.Name("SeasonId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? SeasonId { get; set; }

        [StoredProcAttributes.Name("EventTypeLookUpName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string EventTypeLookUpName { get; set; }
        [StoredProcAttributes.Name("IsSurvey")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]

        public bool? IsSurvey { get; set; }

        [StoredProcAttributes.Name("ProgramType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ProgramType { get; set; }

        [StoredProcAttributes.Name("SearchText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string SearchText { get; set; }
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

    public class EventListByFilterModel
    {
        public Int64 EventMetaId { get; set; }
        public string Location { get; set; }
        public string EventName { get; set; }
        public string OrganizationName { get; set; }
        public DateTime EventDate { get; set; }
        public int? SurveyId { get; set; }
        public string SurveyName { get; set; }
        public int? PBTemplateId { get; set; }
        public string PBTemplateName { get; set; }
        public DateTime StartDate { get; set; }
        public DateTime EndDate { get; set; }
        public string TeamRosterStatus { get; set; }
        public int? SeasonTeamId { get; set; }
        public Int64 RecurrenceId { get; set; }
        public string SeasonName { get; set; }
        public string ProgramTypeCode { get; set; }

        public string SeasonTeamName { get; set; }
        public string Opponent { get; set; }
        public int? HomeSeasonTeamId { get; set; }
        public int? OpponentTeamId { get; set; }
        public Int64? HomeTeamGameRosterId { get; set; }
        public Int64? OpponentTeamGameRosterId { get; set; }
        public int? HomeTeamScore { get; set; }
        public int? AwayTeamScore { get; set; }
        public bool? AllDayFlag { get; set; }
    }

    public class EventListByFilterModelPagination : PaginationModel
    {
        public List<EventListByFilterModel> EventList { get; set; }

    }





    public class SurveyEventListByFilterInputModel
    {
        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("FromDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? FromDate { get; set; }

        [StoredProcAttributes.Name("ToDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? ToDate { get; set; }

        [StoredProcAttributes.Name("TimeZoneIdentifier")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string TimeZoneIdentifier { get; set; }

        [StoredProcAttributes.Name("SeasonId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? SeasonId { get; set; }

        [StoredProcAttributes.Name("SurveyId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? SurveyId { get; set; }

        [StoredProcAttributes.Name("SearchText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string SearchText { get; set; }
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

    public class SurveyEventListByFilterInputModelV2
    {

        [StoredProcAttributes.Name("ParentEventId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public Int64? ParentEventId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("FromDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? FromDate { get; set; }

        [StoredProcAttributes.Name("ToDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? ToDate { get; set; }

        [StoredProcAttributes.Name("TimeZoneIdentifier")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string TimeZoneIdentifier { get; set; }

        [StoredProcAttributes.Name("SeasonId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? SeasonId { get; set; }


        [StoredProcAttributes.Name("SearchText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string SearchText { get; set; }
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

    public class SurveyEventModel
    {
        public Int64 EventMetaId { get; set; }
        public string Location { get; set; }
        public string EventName { get; set; }
        public DateTime EventDate { get; set; }
        public int? SurveyId { get; set; }
        public string SurveyName { get; set; }
        public int? PBTemplateId { get; set; }
        public string PBTemplateName { get; set; }
        public DateTime StartDate { get; set; }
        public DateTime EndDate { get; set; }
        public string TeamRosterStatus { get; set; }
        public int? SeasonTeamId { get; set; }
        public Int64 RecurrenceId { get; set; }
        public decimal? Compliance { get; set; }
        public int? MuscleInjuries { get; set; }
        public int? OtherInjuries { get; set; }
        public int? RecurrenceCount { get; set; }
        public Int64? ParentEventId { get; set; }
        public string CreatedByName { get; set; }
        public string EventTimeZoneShortName { get; set; }
        public string EventTimeZoneDisplayName { get; set; }

    }

    public class SurveyEventListByFilterModelPagination
    {
        public List<SurveyEventModel> SurveyEventList { get; set; }
        public Pagination Pagination { get; set; }
    }

    public class SurveyReportInputModel
    {
        [StoredProcAttributes.Name("EventMetaId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public Int64 EventMetaId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("PlayerUserIds")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string PlayerUserIds { get; set; }
    }

    public class SurveyPlayerReportModel
    {
        private object _playerAnswers { get; set; }
        public int QuestionId { get; set; }
        public int QuestionNumber { get; set; }
        public string Question { get; set; }
        public object PlayerAnswers
        {
            get
            {
                return _playerAnswers == null ? null : JsonConvert.DeserializeObject(_playerAnswers.ToString());
            }
            set { _playerAnswers = value; }
        }
        public string Total { get; set; }
    }

    public class SurveyTotals
    {
        public int TotalInjured { get; set; }
        public int MuscleInjuries { get; set; }
        public decimal Compliance { get; set; }
        public int? SurveyCompletedCnt { get; set; }
        public int? SurveyNotCompletedCnt { get; set; }
    }

    public class SurveyReportModel
    {
        public List<SurveyPlayerReportModel> PlayerReports { get; set; }
        public SurveyTotals Totals { get; set; }
    }

    #region PaymentEvent
    public class PaymentEventModel
    {
        public Int64 EventMetaId { get; set; }
        public DateTime StartDate { get; set; }
        public DateTime EndDate { get; set; }
        public DateTime StartDateWithTimeZone { get; set; }
        public DateTime EndDateWithTimeZone { get; set; }
        public string OrganizationName { get; set; }
        public string TimeZoneDisplayName { get; set; }
        public string EventTitle { get; set; }
        public int ProgramTemplateId { get; set; }
        public string Location { get; set; }
        public string FeeAmount { get; set; }
        public string PPNToOrgAmount { get; set; }
        public string NetPPNToOrgAmount { get; set; }
        public int SignedUp { get; set; }
        public int Interested { get; set; }
        public int InWaitingList { get; set; }
        public int DidNotPay { get; set; }
        public string ScheduledBy { get; set; }
        public string Coaches { get; set; }
        public int SeatsAvailable { get; set; }
        public string SeasonName { get; set; }
        public string CashNChequeCharge { get; set; }
    }
    public class EventTotalAmountCollected
    {
        public string TotalPPNToOrgAmount { get; set; }
        public string TotalNetPPNToOrgAmount { get; set; }
    }
    public class PaymentEventPagination : PaginationModel
    {
        public List<PaymentEventModel> PaymentEventList { get; set; }
        public EventTotalAmountCollected TotalAmountCollectedModel { get; set; }
    }


    public class PaymentEventInputModel
    {

        [StoredProcAttributes.Name("SearchText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string SearchText { get; set; }

        [StoredProcAttributes.Name("EventMetaId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int EventMetaId { get; set; }

        [StoredProcAttributes.Name("IsSignedUp")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsSignedUp { get; set; }

        [StoredProcAttributes.Name("IsInterested")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsInterested { get; set; }

        [StoredProcAttributes.Name("IsWaitingList")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsWaitingList { get; set; }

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

    public class PaymentEventPlayerModel
    {
        public int RowNumber1 { get; set; }
        public int UserId { get; set; }
        public string Profileimage { get; set; }
        public string PlayerName { get; set; }
        public DateTime? BirthDate { get; set; }
        public int? GradYear { get; set; }
        public string TeamName { get; set; }
        public string CardType { get; set; }
        public decimal? CollectedAmtFromPlayer { get; set; }
        public decimal? PPNReceives { get; set; }
        public decimal? OrganizationReceives { get; set; }
        public decimal? PPNToOrgAmount { get; set; }
        public decimal? RefundedAmount { get; set; }
        public string Confirmation { get; set; }
        public string Category { get; set; }
        public string Note { get; set; }
        public string PaymentGUID { get; set; }
        public string PaymentStatus { get; set; }
        public decimal? MaxRefundAmount { get; set; }
        public string PaymentMethodSystemName { get; set; }
        public string SignupStatus { get; set; }
    }

    public class PaymentEventFeeModel
    {
        public decimal? CollectedAmtFromPlayer { get; set; }
        public decimal? PPNReceives { get; set; }
        public decimal? RefundedAmount { get; set; }
        public decimal? PPNToOrgAmount { get; set; }
        public decimal? OrganizationReceives { get; set; }
    }
    public class PaymentEventPlayerPagination : PaginationModel
    {
        public List<PaymentEventPlayerModel> PaymentEventPlayerList { get; set; }

        public PaymentEventFeeModel PaymentEventFee { get; set; }
    }

    public class OrgPaymentReportModelWithBalance
    {
        public decimal LastBalance { get; set; }
        public List<OrgPaymentReportModel> Reports { get; set; }
    }
    public class OrgPaymentReportModel
    {
        public string MonthName { get; set; }
        public int? MonthNumber { get; set; }
        public int? YearNumber { get; set; }
        public string OrganizationName { get; set; }
        public string CollectedByPPN { get; set; }
        public string ReceivedFromPPN { get; set; }
        public string Balance { get; set; }
        public int OrganizationId { get; set; }
        public string PreviousBalance { get; set; }
        public string SettledAmount { get; set; }
        public string EventPaymentCollection { get; set; }
        public string OrgMembershipCollection { get; set; }
        public string ReservationCollection { get; set; }

        public decimal? TransactionFee { get; set; }
        public decimal? CreditCardFee { get; set; }
    }

    // AmritModel
    public class OrgMonthlyPaymentReportModel
    {
        public int OrganizationId { get; set; }
        public string OrganizationName { get; set; }
        public decimal CollectedAmt { get; set; }
        public decimal PaidAmt { get; set; }
        public decimal? BalanceDue { get; set; }
    }

    public class PPNIncomeOrganizationwiseModel
    {
        public int OrganizationId { get; set; }
        public string OrganizationName { get; set; }
        public decimal IncomeAmt { get; set; }
    }

    // PPNIncomeOrganizationwiseModelDetail
    public class PPNIncomeOrganizationwiseDetailModel
    {
        public string IncomeFrom { get; set; }
        public string Description { get; set; }
        public string UserFullName { get; set; }
        public int? UserId { get; set; }
        public string PaymentMethod { get; set; }
        public string PaymentStatus { get; set; }
        public DateTime? PaidDate { get; set; }
        public int? PaymentId { get; set; }
        public decimal? IncomeAmt { get; set; }
    }


    public class PartnerContactedByUserDetails
    {
        public int Year { get; set; }
        public int Month { get; set; }
        public bool IsPrint { get; set; }
        public IEnumerable<PartnerContactedByUserReportModel> PartnerContactedDetails { get; set; }
    }

    public class PartnerContactedByUserReportModel
    {
        public int PartnerId { get; set; }
        public string PartnerName { get; set; }
        public int TotalSMS { get; set; }
        public int TotalCalls { get; set; }
        public int Overall { get; set; }
    }

    public class OrgMonthlyPaymentReportListModel
    {
        public int Year { get; set; }
        public int Month { get; set; }
        public bool IsPrint { get; set; }
        public IEnumerable<OrgMonthlyPaymentReportModel> Payment { get; set; }
    }

    public class PPNIncomeOrganizationwiseReportListModel
    {
        public int Year { get; set; }
        public int Month { get; set; }
        public bool IsPrint { get; set; }
        public IEnumerable<PPNIncomeOrganizationwiseModel> Payment { get; set; }

    }

    #endregion
    public class ActivityPerformanceReportList
    {
        public List<ActivityPerformanceReportModel> Activitys { get; set; }
        public List<ActivityPerformanceReportValueModel> Values { get; set; }

    }
    public class ActivityPerformanceReportModel
    {
        public string ActivityName { get; set; }
        public int PBActivityId { get; set; }
        public string MeasurementName { get; set; }
        public string MeasurementName2 { get; set; }
        public string MeasurementName3 { get; set; }
        public string MeasurementUnitName { get; set; }
        public string MeasurementUnitName2 { get; set; }
        public string MeasurementUnitName3 { get; set; }
        public bool? IsLowestBest1 { get; set; }
        public bool? IsLowestBest2 { get; set; }
        public bool? IsLowestBest3 { get; set; }
        public string AvgValue1 { get; set; }
        public string MaxValue1 { get; set; }
        public string MinValue1 { get; set; }

        public string AvgValue2 { get; set; }
        public string MaxValue2 { get; set; }
        public string MinValue2 { get; set; }

        public string AvgValue3 { get; set; }
        public string MaxValue3 { get; set; }
        public string MinValue3 { get; set; }



    }
    public class ActivityPerformanceReportValueModel
    {
        public int PBActivityId { get; set; }
        public string MeasuredValue { get; set; }
        public string MeasuredValue2 { get; set; }
        public string MeasuredValue3 { get; set; }

        public string DefaultRankingMeasurement { get; set; }
    }
}