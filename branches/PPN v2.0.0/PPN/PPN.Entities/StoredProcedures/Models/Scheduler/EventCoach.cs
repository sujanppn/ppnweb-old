using CodeFirstStoredProcs;
using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations.Schema;
using System.Text;

namespace PPN.Entities.StoredProcedures.Models.Scheduler
{
    public class EventCoach{}
    public class EventCoachUpdatModel
    {
        [StoredProcAttributes.Name("EventMetaId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int EventMetaId { get; set; }
        public List<int> EventCoachId { get; set; }
        public int CreatedBy { get; set; }
        public string MsgType { get; set; }
        public string MsgText { get; set; }
        [NotMapped]
        public string CoachListXML
        {
            get
            {
                var sb = new StringBuilder();
                sb.Append("<eventcoach>");
                foreach (var item in this.EventCoachId)
                {
                    sb.Append("<coachid>" + item + "</coachid>");
                }
                sb.Append("</eventcoach>");
                return sb.ToString();
            }
        }
    }

    public class EventCoachCalendar
    {
        public Int64 EventMetaId { get; set; }
        public int? OwnerOrganizationId { get; set; }
        public string EventTitle { get; set; }
        public int? EventStatusId { get; set; }
        public string EventStatusName { get; set; }
        public int EventTypeId { get; set; }
        public string EventType { get; set; }
        public string EventTypeLookUpName { get; set; }
        public DateTime StartDate { get; set; }
        public DateTime EndDate { get; set; }
        public string Location { get; set; }
        public string Color { get; set; }
        public bool AllDayFlag { get; set; }
        public bool? HasInvitees { get; set; }
        public int OwnerUserID { get; set; }
        public Int64? RecurrenceID { get; set; }
        public string RecurrenceRule { get; set; }
        public string RecurrenceException { get; set; }
        public bool AllowAddEdit { get; set; }
        public Guid EventMetaGuid { get; set; }
        public int? SeasonTeamId { get; set; }
        public int JoinedCount { get; set; }
        public bool IsPrivate { get; set; }
        public string ImportanceLevel { get; set; }
        public string TeamRosterStatus { get; set; }
        public string SeasonTeamName { get; set; }
        public decimal? FeeAmount { get; set; }
        public bool? IsSignUpRequired { get; set; }
        public string ProgramTypeName { get; set; }
        public string Opponent { get; set; }
        public string GameScore { get; set; }
        public string EventImage { get; set; }
        public bool? IsSeriesIndividual { get; set; }
        public int? SeatsAvailable { get; set; }
        public bool? IsPublicEvent { get; set; }
        public int? MaxMemberAllowed { get; set; }
        public int? SignupedCount { get; set; }
        public bool? IsInvited { get; set; }
        public string OrganizationName { get; set; }
        public string SeasonName { get; set; }
        public int? ProgramTemplateId { get; set; }
        public string GameRosterStatus { get; set; }
        public string SeasonTeamLogo { get; set; }
        public DateTime StartDateWithTimeZone { get; set; }
        public DateTime EndDateWithTimeZone { get; set; }
        public string EventTimeZone { get; set; }
        public string TimeZoneDisplayName { get; set; }
        public string TimeZoneShortName { get; set; }
        public string LocationForMap { get; set; }
        public List<DateTime> RecurrenceDates { get; set; }
        public int CoachId { get; set; }
        public DateTime StartDateWithEventTimezone { get; set; }
        public DateTime EndDateWithEventTimezone { get; set; }
        public string EventTimeZoneShortName { get; set; }

    }
    public class EventCoachCalendarParamModel {
        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("LocationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.BigInt)]
        public Int64 LocationId { get; set; }

        [StoredProcAttributes.Name("LocationName")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string LocationName { get; set; }

        [StoredProcAttributes.Name("CoachIds")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string CoachIds { get; set; }

        [StoredProcAttributes.Name("SeasonIds")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string SeasonIds { get; set; }

        [StoredProcAttributes.Name("TimezoneIdentifier")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string TimezoneIdentifier { get; set; }

        [StoredProcAttributes.Name("StartDate")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.DateTime)]
        public DateTime? StartDate { get; set; }

        [StoredProcAttributes.Name("EndDate")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.DateTime)]
        public DateTime? EndDate { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("EventCoachOnly")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool? EventCoachOnly { get; set; }
    }
}
