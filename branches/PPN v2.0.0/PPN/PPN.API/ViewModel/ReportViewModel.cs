using System;
using System.ComponentModel.DataAnnotations;

namespace PPN.API.ViewModel
{
    public class ActivityPerformanceReportDownloadModel
    {
        public string Name { get; set; }
        public string ProgramName { get; set; }
        public string Html { get; set; }

    }

    public class EventMetaIdUserIdInputViewModel
    {
        [Required]
        public Int64? EventMetaId { get; set; }
        public int? UserId { get; set; }
    }

    public class SeasonTeamGameYearlyAvailableReportInputViewModel
    {
        [Required]
        public int? SeasonTeamId { get; set; }
        public int? FromYear { get; set; }
        public int? ToYear { get; set; }


    }
    public class AvailabilityReportGetInputViewModel
    {
        [Required]
        public int? OrganizationId { get; set; }
        public int? UserId { get; set; }
        public bool? IsInjuredOnly { get; set; }
        public DateTime? FromDate { get; set; }
        public DateTime? ToDate { get; set; }
        public int? PageNumber { get; set; }
        public int? PageSize { get; set; }
        public int? ShowAll { get; set; }
        public string UserTimezone { get; set; }
        public int? SportsId { get; set; }
        public int? OrgSeasonTeamId { get; set; }
        public string SortBy { get; set; }
        public string SortOrder { get; set; }
        public int? OrgGroupId { get; set; }
    }
    public class TryoutReportInputViewModel
    {
        [Required]
        public DateTime? StartDate { get; set; }
        [Required]
        public DateTime? EndDate { get; set; }
        public string SearchText { get; set; }
        [Required]
        public int? OrganizationId { get; set; }
        public string TimeZoneIdentifier { get; set; }
        public string Field { get; set; }
        public string Dir { get; set; }
        public int? PageNumber { get; set; }
        public int? PageSize { get; set; }

    }
    public class TryoutReportPlayerInputViewModel
    {

        [Required]
        public int? EventMetaId { get; set; }
        [Required]
        public string ActivityIds { get; set; }
        public bool? ShowAllPlayer { get; set; }
        public string Field { get; set; }
        public string Dir { get; set; }
        public int? PageNumber { get; set; }
        public int? PageSize { get; set; }
        public int ShowAll { get; set; }

    }

    public class EventListByFilterViewModel
    {
        [Required]
        public int? OrganizationId { get; set; }
        [Required]
        public DateTime? FromDate { get; set; }
        [Required]
        public DateTime? ToDate { get; set; }
        public string TimeZoneIdentifier { get; set; }
        public int? SeasonId { get; set; }
        public string EventTypeLookUpName { get; set; }
        public bool? IsSurvey { get; set; }
        public string ProgramType { get; set; }
        public string SearchText { get; set; }
        public string Field { get; set; }
        public string Dir { get; set; }
        public int? PageNumber { get; set; }
        public int? PageSize { get; set; }
        public int? ShowAll { get; set; }
        public bool IsRecruting { get; set; } = false;
    }

    public class PlayerEventListViewModel
    {
        [Required]
        public int? OrganizationId { get; set; }
        [Required]
        public int UserId { get; set; }
        [Required]
        public DateTime? FromDate { get; set; }
        [Required]
        public DateTime? ToDate { get; set; }
        public string TimeZoneIdentifier { get; set; }
        public int? SeasonId { get; set; }
        public string EventTypeLookUpName { get; set; }
        public bool? IsSurvey { get; set; }
        public string ProgramType { get; set; }
        public string SearchText { get; set; }
        public string Field { get; set; }
        public string Dir { get; set; }
        public int? PageNumber { get; set; }
        public int? PageSize { get; set; }
        public int? ShowAll { get; set; }
        public bool IsRecruting { get; set; } = false;
    }

    public class SurveyEventListByFilterViewModel
    {
        [Required]
        public int? OrganizationId { get; set; }
        [Required]
        public DateTime? FromDate { get; set; }
        [Required]
        public DateTime? ToDate { get; set; }
        public string TimeZoneIdentifier { get; set; }
        public int? SeasonId { get; set; }
        public string SearchText { get; set; }
        public string Field { get; set; }
        public string Dir { get; set; }
        public int? PageNumber { get; set; }
        public int? PageSize { get; set; }
        public int? ShowAll { get; set; }
        public Int64? ParentEventId { get; set; }
        public int? SurveyId { get; set; }

    }

    public class SurveyReportInputViewModel
    {
        public Int64 EventMetaId { get; set; }
        public string PlayerUserIds { get; set; }
    }

    public class SurveyReportIndividualInputViewModel
    {
        public Int64 EventMetaId { get; set; }
        public Guid? Guid { get; set; }
        public string PlayerUserIds { get; set; }
    }

    public class PaymentEventViewModel
    {
        [Required]
        public DateTime? StartDate { get; set; }
        [Required]
        public DateTime? EndDate { get; set; }
        public string SearchText { get; set; }
        [Required]
        public int OrganizationId { get; set; }
        public string TimeZoneIdentifier { get; set; }
        public string Field { get; set; }
        public string Dir { get; set; }
        public int? PageNumber { get; set; }
        public int? PageSize { get; set; }
        public int? ShowAll { get; set; }

    }

    public class PaymentEventPlayerViewModel
    {
        [Required]
        public int EventMetaId { get; set; }
        public string SearchText { get; set; }
        public bool? IsSignedUp { get; set; }
        public bool? IsInterested { get; set; }
        public bool? IsWaitingList { get; set; }
        public string Field { get; set; }
        public string Dir { get; set; }
        public int? PageNumber { get; set; }
        public int? PageSize { get; set; }

    }
    public class OrgPaymentReportInputModel
    {
        [Required]
        public int? organizationId { get; set; }
        [Required]
        public DateTime? StartDate { get; set; }
        [Required]
        public DateTime? EndDate { get; set; }

    }

    public class OrgPaymentReportFileModel
    {
        [Required]
        public int? OrgPaymentId { get; set; }
        [Required]
        public string ReferenceFileCode { get; set; }
    }

    public class OrgPaymentReportCommonInput
    {
        [Required]
        public DateTime? StartDate { get; set; }
        [Required]
        public DateTime? EndDate { get; set; }
        public string SearchText { get; set; }
        public string SearchText2 { get; set; }

        [Required]
        public int OrganizationId { get; set; }
        public int? PageNumber { get; set; }
        public int? PageSize { get; set; }
        public int? ShowAll { get; set; }

        //kendo variables for paging
        public int? page { get; set; }
        //public int? pageSize { get; set; }
        public int? take { get; set; }
        public int? skip { get; set; }
    }

    public class EventPaymentReportByUser_Input
    {
        [Required]
        public DateTime? StartDate { get; set; }
        [Required]
        public DateTime? EndDate { get; set; }
        public string EventTitle { get; set; }
        public int? OrganizationId { get; set; }
        public int? PageNumber { get; set; }
        public int? PageSize { get; set; }
        public int? ShowAll { get; set; }
        public int UserId { get; set; }
    }
}