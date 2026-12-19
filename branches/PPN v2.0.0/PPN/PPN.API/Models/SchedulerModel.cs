using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using PPN.Entities.Models.Scheduler;
using System.ComponentModel.DataAnnotations;

namespace PPN.API.Models
{
    public class TaskRequest
    {
        public string UserName { get; set; }
        //public string FilterCriteria{get; set;}
        public string TeamPlayers { get; set; }
        public string UserTimezone { get; set; }
        public EventModel Task { get; set; }
        public EventDetailsViewModel ObjEventDetailsViewModel { get; set; }
    }

    public class PBTemplateLookupParamModel
    {
        public int? OrganizationId { get; set; }
        public int? AgeGroupId { get; set; }
        [Display(Name = "Program Type")]
        [Required]
        public int? ProgramTypeId { get; set; }
    }

    public class EventProgramParamModel
    {
        public string FilterByStartDate { get; set; }
        public string FilterByEndDate { get; set; }
        public int? FilterByEventStatus { get; set; }
        public bool? FilterByPersonalEvent { get; set; }
        public bool? FilterBySignUpRequired { get; set; }
        public bool? FilterByPaidOrFree { get; set; }
        public int? SelectedTeam { get; set; }
        public bool? IsMyAgenda { get; set; }
        public string SeasonIds { get; set; }
        public string SeasonTeamIds { get; set; }
        public bool? FilterByEvaluation { get; set; }
        public int? OrgId { get; set; }
        public string UserTimezone { get; set; }
        public string ProgramType { get; set; }
        public int? SportsId { get; set; }
        public bool? SignedupEventOnly { get; set; }

    }

    public class EventListParamModel : EventProgramParamModel
    {
        public int? UserId { get; set; }
        public int? FilterByEventType { get; set; }
        public string FilterByTitle { get; set; }
        public string FilterByEventTypeName { get; set; }
        public bool RecurringToIndividual { get; set; }
    }

    /// <summary>
    /// Access API publicly for event list
    /// </summary>
    public class EventInfoPublic
    {
        public string StartDate { get; set; }
        public string EndDate { get; set; }
        public string SeasonIds { get; set; }
        public string SeasonTeamIds { get; set; }
        public int? SelectedTeamId { get; set; }
        public string EventTitle { get; set; }
        public string UserTimezone { get; set; }
    }

    public class EventDetailParamModel
    {
        public int? OwnerOrganizationId { get; set; }
        [Display(Name = "Event Id")]
        [Required]
        public Int64? EventMetaId { get; set; }
        public string UserTimezone { get; set; }
        public bool? OverrideByEventTimeZone { get; set; }
        // public string CouponCode { get; set; }
        public string EventGuid { get; set; }
        public int? UserId { get; set; }
    }

    public class TeamsAndPlayersFilterParamModel
    {
        public int? OrganizationId { get; set; }
        public int? SeasonId { get; set; }
        public string AgeGroupIdArray { get; set; }
        public string GraduationYearArray { get; set; }
        public DateTime? BirthDateFrom { get; set; }
        public DateTime? BirthDateTo { get; set; }
        public string Type { get; set; }
        public bool FromCurrentSeasonOnly { get; set; }
        public string SearchText { get; set; }
        public int? Page { get; set; }
        public int? PageSize { get; set; }
        public bool? TryoutNonMembers { get; set; }
        public int? MonthBefore { get; set; }
        public string Field { get; set; }
        public string Dir { get; set; }
        public string PositionArray { get; set; }

    }

    public class PlayersForEventGetModel
    {
        public int? OrganizationId { get; set; }
        public int? EventMetaId { get; set; }
        public int? Page { get; set; }
        public int? PageSize { get; set; }
        public string Field { get; set; }
        public string Dir { get; set; }
        public bool ShowAll { get; set; }
        public string SearchText { get; set; }
    }

}

public class TryoutReportParamModel
{
    public string EventTitle { get; set; }
    public int? Year { get; set; }
    public DateTime? FromDate { get; set; }
    public DateTime? EndDate { get; set; }
}

public class TryoutPlayerListParamModel
{
    [Display(Name = "Event Id")]
    [Required]
    public int? EventMetaId { get; set; }
    [Display(Name = "Organization")]
    [Required]
    public int? OwnerOrganizationId { get; set; }
    public int? SportsId { get; set; }
    public string PositionIdList { get; set; }
    public bool? AllInvitees { get; set; }
    public string SearchText { get; set; }
    public string TimeZoneIdentifier { get; set; }
    public string Field { get; set; }
    public string Direction { get; set; }
    public int? PageNumber { get; set; }
    public int? PageSize { get; set; }
    public bool? ShowAll { get; set; }
    public bool? TryoutAttendOnly { get; set; }

    public Int16? PlayerAgeFrom { get; set; }
    public Int16? PlayerAgeTo { get; set; }

    public Int16? GraduationFrom { get; set; }
    public Int16? GraduationTo { get; set; }

}

public class PlayerEvaluationListParamModel
{
    public int? OrgId { get; set; }
    public int? SportsId { get; set; }
    public string UserTimezone { get; set; }
    public int? PageSize { get; set; }
    public int? PageNumber { get; set; }
    public int? UserId { get; set; }
    public string SearchText { get; set; }
    public string Field { get; set; }
    public string Dir { get; set; }
    public bool? ShowAll { get; set; }
    public DateTime? StartDate { get; set; }
    public DateTime? EndDate { get; set; }


}

public class PlayerSurveyListParamModel
{
    public Guid? Guid { get; set; }
    public int? OrgId { get; set; }
    public int? SportsId { get; set; }
    public string UserTimezone { get; set; }
    public int? PageSize { get; set; }
    public int? PageNumber { get; set; }
    public int? UserId { get; set; }
    public string SearchText { get; set; }
    public string Field { get; set; }
    public string Dir { get; set; }
    public bool? ShowAll { get; set; }
    public DateTime? StartDate { get; set; }
    public DateTime? EndDate { get; set; }
}

public class EvaluationListByPlayerIdParamModel : PlayerEvaluationListParamModel
{
    [Display(Name = "Player Id")]
    [Required]
    public int? PlayerId { get; set; }
}

public class EvaluationListByUserNameParamModel : PlayerEvaluationListParamModel
{
    [Display(Name = "UserName")]
    // [Required]
    public string UserName { get; set; }
    public Guid? Guid { get; set; }
}

public class TaskRequestModel
{
    public string UserTimezone { get; set; }
    public EventDetailsViewModel Task { get; set; }
}

public class SaveAttendanceModel
{
    public int EventMetaId { get; set; }
    public int[] AttendanceList { get; set; }
}

public class SaveCoachAttendanceModel
{
    public int EventMetaId { get; set; }
    public int[] AttendanceList { get; set; }
}

public class GeneralResponseModel
{
    public bool Error { get; set; }
    public string Message { get; set; }
    public object Data { get; set; }
}

public class SuccessMessage
{
    public List<string> WarningMessage { get; set; }
}

public class EventChangedProperties
{
    public bool TitleChanged { get; set; }
    public bool DateChanged { get; set; }
    public bool LocationChanged { get; set; }
    public bool TimeChanged { get; set; }
    public bool NoChange
    {
        get { return !(TitleChanged || DateChanged || LocationChanged || TimeChanged); }
    }
}
