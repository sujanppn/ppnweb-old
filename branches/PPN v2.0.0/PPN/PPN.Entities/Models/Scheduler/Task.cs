using CodeFirstStoredProcs;
using System;
using System.Collections.Generic;
using System.Linq;
using Repository.Pattern.Ef6;
using System.ComponentModel.DataAnnotations.Schema;
using Newtonsoft.Json;

namespace PPN.Entities.Models.Scheduler
{

    public class EventNotificaitonViewModel
    {
        public EventNotificaitonViewModel()
        {
            var eventDateText = string.Empty;
            const string dateFormat = "MM-dd-yyyy";
            const string timeFormat = "h:mm tt";
            if (AllDayFlag == true)
            {
                if (this.StartDate.ToShortDateString() == this.EndDate.ToShortDateString())
                {
                    eventDateText = this.StartDate.ToString(dateFormat);
                }
                else
                {
                    eventDateText = this.StartDate.ToString(dateFormat) + " - " + this.EndDate.ToString(dateFormat);
                }
            }
            else if (this.StartDate.ToShortDateString() == this.EndDate.ToShortDateString())
            {
                eventDateText = eventDateText + this.StartDate.ToString(dateFormat);
                var eventTime = this.StartDate.ToString(timeFormat) + " - " + this.EndDate.ToString(timeFormat);
                eventDateText = eventDateText + " " + eventTime;
            }
            else
            {
                eventDateText = this.StartDate.ToString(dateFormat + "  " + timeFormat) + " - " + this.EndDate.ToString(dateFormat + "  " + timeFormat);
            }
            this.EventDateText = eventDateText + " (" + this.EventTimeZone + ")";
            this.EventDateTextShortTimeZone = eventDateText + " (" + this.EventTimeZoneShortName + ")";

        }
        public Int64 EventMetaId { get; set; }
        public int? OwnerOrganizationId { get; set; }
        public DateTime StartDate { get; set; }
        public DateTime EndDate { get; set; }
        public DateTime StartDateUtc { get; set; }
        public DateTime EndDateUtc { get; set; }
        public string EventTitle { get; set; }
        public string Location { get; set; }
        public string Description { get; set; }
        public int? SeasonId { get; set; }
        public string SeasonName { get; set; }
        public string EventOwner { get; set; }
        public string EventTimeZone { get; set; }
        public string EventTimeZoneShortName { get; set; }
        public bool? AllDayFlag { get; set; }
        //[NotMapped]
        public string EventDateText { get; set; }
        //  [NotMapped]
        public string EventDateTextShortTimeZone { get; set; }





    }
    public class EventDetailsViewModel
    {
        public Int64 EventMetaId { get; set; }
        public int? OwnerOrganizationId { get; set; }
        public int EventTypeId { get; set; }
        public DateTime StartDate { get; set; }
        public DateTime EndDate { get; set; }
        public DateTime StartDateUtc { get; set; }
        public DateTime EndDateUtc { get; set; }
        public int? SeasonTeamId { get; set; }
        public string EventTitle { get; set; }
        public int? EventStatusId { get; set; }
        public string Location { get; set; }
        public string Description { get; set; }
        //public string Notes { get; set; }
        public bool AllDayFlag { get; set; }
        public bool? DisableCashCheck { get; set; }
        public bool CheckAttendance { get; set; }
        public int OwnerUserID { get; set; }
        public Int64? RecurrenceID { get; set; }
        public string RecurrenceRule { get; set; }
        public string RecurrenceException { get; set; }
        public string Remarks { get; set; }
        public bool IsTeamEvent { get; set; }
        public bool IsSignUpRequired { get; set; }
        public DateTime? SignUpDueDate { get; set; }
        public bool IsPublicEvent { get; set; }
        //  public bool IsFeeRequired { get; set; }
        public decimal? FeeAmount { get; set; }
        public bool? VisibilityFlag { get; set; }
        public int? MaxMemberAllowed { get; set; }
        public bool IsOrganizationEvent { get; set; }
        public bool? WaitingListAllowed { get; set; }
        public bool? ReminderFlag { get; set; }
        public string ReminderTime { get; set; }
        public string[] Attendees { get; set; }
        public List<Int64> EventCoaches { get; set; }
        public List<Int64> Coaches { get; set; }
        [NotMapped]
        public string SeasonName { get; set; }

        [NotMapped]
        public string AttendeesXml
        {
            get
            {
                var model = "<INVITEES>";
                if (Attendees != null && Attendees.Any())
                {
                    foreach (var attendee in Attendees)
                    {
                        //attendees format "1053:Team"
                        var split = attendee.Split(':');
                        if (split.Count() <= 1) continue;
                        var type = split[1].ToCharArray()[0];
                        model += string.Format("<INVITE TYPE=\"{0}\">{1}</INVITE>", type, split[0]);
                    }
                }
                model += "</INVITEES>";
                return model;
            }
        }

        [NotMapped]
        public string EventCoachesXml
        {
            get
            {
                var model = "<EVENTCOACHES>";
                //if (EventCoaches != null && EventCoaches.Any())
                if (EventCoaches != null && EventCoaches.Any())
                {
                    model = EventCoaches.Aggregate(model, (current, eventCoach) => current + string.Format("<EVENTCOACH>{0}</EVENTCOACH>", eventCoach));
                }
                model += "</EVENTCOACHES>";
                return model;
            }
        }
        [NotMapped]
        // public int? Team { get; set; }
        public string Opponent { get; set; }
        public int SignupCount { get; set; }
        public string EventTimeZone { get; set; }
    }
    public class EventModel : Entity
    {
        public int EventMetaId { get; set; }
        //public int TeamID { get; set; }
        public int? OwnerOrganizationId { get; set; }
        public int EventTypeId { get; set; }
        public DateTime StartDate { get; set; }
        public DateTime EndDate { get; set; }

        //public DateTime start { get; set; }
        //public DateTime end { get; set; }
        public DateTime? DeletedDate { get; set; }
        //public string StartTimeZone { get; set; }
        //public string EndTimeZone { get; set; }
        public string EventTitle { get; set; }
        public int? EventStatusId { get; set; }
        public string Location { get; set; }
        public string Description { get; set; }
        //public string Notes { get; set; }
        public bool AllDayFlag { get; set; }
        public bool CheckAttendance { get; set; }
        public int OwnerUserID { get; set; }
        public Int64? RecurrenceID { get; set; }
        public string RecurrenceRule { get; set; }
        public string RecurrenceException { get; set; }
        public string Remarks { get; set; }
        public bool IsActive { get; set; }
        public bool IsTeamEvent { get; set; }
        public int? DeletedBy { get; set; }
        public bool IsSignUpRequired { get; set; }
        public DateTime? SignUpDueDate { get; set; }
        public bool IsPublished { get; set; }
        public bool IsFeeRequired { get; set; }
        public decimal? FeeAmount { get; set; }
        public bool? VisibilityFlag { get; set; }
        public int? MaxMemberAllowed { get; set; }
        public bool? WaitingListAllowed { get; set; }
        public bool? ReminderFlag { get; set; }
        public string ReminderTime { get; set; }
        public string[] Attendees { get; set; }
        public List<Int64> EventCoaches { get; set; }
        [NotMapped]
        public string AttendeesXml
        {
            get
            {
                var model = "<INVITEES>";
                if (Attendees != null && Attendees.Any())
                {
                    foreach (var attendee in Attendees)
                    {
                        //attendees format "1053:Team"
                        var split = attendee.Split(':');
                        if (split.Count() <= 1) continue;
                        var type = split[1].ToCharArray()[0];
                        model += string.Format("<INVITE TYPE=\"{0}\">{1}</INVITE>", type, split[0]);
                    }
                }
                model += "</INVITEES>";
                return model;
            }
        }

        [NotMapped]
        public string EventCoachesXml
        {
            get
            {
                var model = "<EVENTCOACHES>";
                if (EventCoaches != null && EventCoaches.Any())
                {
                    model = EventCoaches.Aggregate(model, (current, eventCoach) => current + string.Format("<EVENTCOACH>{0}</EVENTCOACH>", eventCoach));
                }
                model += "</EVENTCOACHES>";
                return model;
            }
        }
        [NotMapped]
        public int? Team { get; set; }
        public string Opponent { get; set; }

    }
}
public class AttendeesList
{
    public int id { get; set; }
    public string attendeeName { get; set; }
    //public string email { get; set; }
}
public class TaskParam
{
    public int UserId { get; set; }
    public Int64 EventMetaId { get; set; }
    public int? OwnerOrganizationId { get; set; }
    public int EventTypeId { get; set; }
    public DateTime? StartDate { get; set; }
    public DateTime? EndDate { get; set; }
    public int EventStatusId { get; set; }
    public bool? IsFeeRequired { get; set; }
    public bool? IsSignUpRequired { get; set; }
    public int PageNumber { get; set; }
    public Int16 ShowDeleted { get; set; }
    public int PageSize { get; set; }
    public string OwnerUserName { get; set; }
    public int ShowAll { get; set; }
    public string TimeZoneIdentifier { get; set; }
    public bool IsPersonalEvent { get; set; }
    public int SelectedTeam { get; set; }
    public string ProgramType { get; set; }
}

public class EventListForDeviceParam
{
    [StoredProcAttributes.Name("UserId")]
    [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
    public int UserId { get; set; }

    [StoredProcAttributes.Name("OwnerOrganizationId")]
    [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
    public int? OwnerOrganizationId { get; set; }

    [StoredProcAttributes.Name("SeasonId")]
    [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
    public int? SeasonId { get; set; }

    [StoredProcAttributes.Name("EventTypeId")]
    [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
    public int EventTypeId { get; set; }
    [StoredProcAttributes.Name("StartDate")]
    [StoredProcAttributes.ParameterType(System.Data.SqlDbType.DateTime)]
    public DateTime? StartDate { get; set; }
    [StoredProcAttributes.Name("EndDate")]
    [StoredProcAttributes.ParameterType(System.Data.SqlDbType.DateTime)]
    public DateTime? EndDate { get; set; }
    [StoredProcAttributes.Name("EventStatusId")]
    [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
    public int EventStatusId { get; set; }
    [StoredProcAttributes.Name("IsFeeRequired")]
    [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
    public bool? IsFeeRequired { get; set; }
    [StoredProcAttributes.Name("IsSignUpRequired")]
    [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
    public bool? IsSignUpRequired { get; set; }
    [StoredProcAttributes.Name("PageNumber")]
    [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
    public int PageNumber { get; set; }
    [StoredProcAttributes.Name("ShowDeleted")]
    [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
    public Int16 ShowDeleted { get; set; }
    [StoredProcAttributes.Name("PageSize")]
    [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
    public int PageSize { get; set; }
    [StoredProcAttributes.Name("ShowAll")]
    [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
    public int ShowAll { get; set; }
    [StoredProcAttributes.Name("TimeZoneIdentifier")]
    [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
    public string TimeZoneIdentifier { get; set; }
    [StoredProcAttributes.Name("IsPersonalEvent")]
    [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
    public bool IsPersonalEvent { get; set; }
    [StoredProcAttributes.Name("SelectedTeam")]
    [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
    public int? SelectedTeam { get; set; }
    [StoredProcAttributes.Name("ProgramType")]
    [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
    public string ProgramType { get; set; }
}

public class EventParamModel
{
    public int EventMetaId { get; set; }
    public string EventTitle { get; set; }
    public DateTime? StartDate { get; set; }
    public DateTime? EndDate { get; set; }
    public int UserId { get; set; }
    public int Year { get; set; }
    public int PageIndex { get; set; }
    public int PageSize { get; set; }
}
public partial class InitEventViewModel
{
    public Int64 EventMetaId { get; set; }
    public int? OwnerOrganizationId { get; set; }
    public string EventTitle { get; set; }
    public int? EventStatusId { get; set; }
    public int EventTypeId { get; set; }
    public DateTime StartDate { get; set; }
    public DateTime EndDate { get; set; }
    public bool AllDayFlag { get; set; }
    public int OwnerUserID { get; set; }
    public Int64? RecurrenceID { get; set; }
    public string RecurrenceRule { get; set; }
    public string RecurrenceException { get; set; }
    public bool AllowAddEdit { get; set; }
    public bool CheckAttendance { get; set; }
    public bool IsSignUpRequired { get; set; }
    public string EventMetaGuid { get; set; }
}

public partial class EventViewModel
{
    public Int64 EventMetaId { get; set; }
    public int? OwnerOrganizationId { get; set; }
    public int EventTypeId { get; set; }
    public DateTime StartDate { get; set; }
    public DateTime EndDate { get; set; }
    public string EventTitle { get; set; }
    public int? EventStatusId { get; set; }
    public string Location { get; set; }
    public string Description { get; set; }
    public bool AllDayFlag { get; set; }
    public bool CheckAttendance { get; set; }
    public int OwnerUserID { get; set; }
    public string OwnerUserName { get; set; }
    public string OwnerFullName { get; set; }
    public Int64? RecurrenceID { get; set; }
    public string RecurrenceRule { get; set; }
    public string RecurrenceException { get; set; }
    public string Remarks { get; set; }
    public bool AllowAddEdit { get; set; }
    public bool IsSignUpRequired { get; set; }
    public DateTime? SignUpDueDate { get; set; }
    public bool IsPublished { get; set; }
    public bool IsFeeRequired { get; set; }
    public decimal? FeeAmount { get; set; }
    public bool? VisibilityFlag { get; set; }
    public int? MaxMemberAllowed { get; set; }
    public bool? WaitingListAllowed { get; set; }
    public bool? ReminderFlag { get; set; }
    public string ReminderTime { get; set; }
    public string EventAttendees { get; set; }
    public bool IsOrganizationEvent { get; set; }


    private object _nvitees;
    public object Invitees
    {
        get
        {
            return _nvitees == null ? null : JsonConvert.DeserializeObject(_nvitees.ToString());
        }
        set
        {
            _nvitees = value;
        }
    }

    public string[] Attendees
    {
        get
        {
            if (string.IsNullOrEmpty(EventAttendees))
                return null;
            return EventAttendees.Split(',');
        }
        set
        {
            if (!string.IsNullOrEmpty(EventAttendees))
                value = EventAttendees.Split(',');
        }
    }
    public string Coaches { get; set; }
    public int[] EventCoaches
    {
        get
        {
            return (!string.IsNullOrEmpty(Coaches)) ? Array.ConvertAll<string, int>(Coaches.Split(','), Convert.ToInt32) : new int[0];
        }
        set
        {
            if (!string.IsNullOrEmpty(Coaches))
            {
                value = Array.ConvertAll<string, int>(Coaches.Split(','), Convert.ToInt32);
            }
        }
    }
    public bool IsTeamEvent { get; set; }
    public string Opponent { get; set; }
    public int? SeasonTeamId { get; set; }
    public bool? EventAcceptedFlag { get; set; }
    public bool? IsInvited { get; set; }
    public int SignupCount { get; set; }
}

public class GetEventsMobileModel
{
    public DateTime StartDateTime { get; set; }
    public DateTime EndDateTime { get; set; }
    public string UserTimeZone { get; set; }
    public int? OrgId { get; set; }
    public int? TeamId { get; set; }

}

public partial class EventViewModelMobile
{
    public Int64 EventMetaId { get; set; }
    public string StartDate { get; set; }
    public string EndDate { get; set; }
    public string StartTime { get; set; }
    public string EndTime { get; set; }
    public string EventTitle { get; set; }
    public string Location { get; set; }
    public string Description { get; set; }
    public bool AllDayFlag { get; set; }
    public string EventType { get; set; }
    public string RecurrenceRule { get; set; }
    public string ReminderTime { get; set; }
    public bool? IsSignUpRequired { get; set; }
    public bool? Isinvited { get; set; }
    public bool? EventAcceptedFlag { get; set; }
    public bool CanExecute { get; set; }
    public string ProgramTypeCode { get; set; }
    public int? SurveyId { get; set; }
}

public partial class EventListModelForDevice
{
    public Int64 EventMetaId { get; set; }
    public string StartDate { get; set; }
    public string EndDate { get; set; }
    public string StartTime { get; set; }
    public string EndTime { get; set; }
    public string EventTitle { get; set; }
    public string Location { get; set; }
    public string Description { get; set; }
    public bool AllDayFlag { get; set; }
    public string EventType { get; set; }
    public string RecurrenceRule { get; set; }
    public string ReminderTime { get; set; }
    public bool? IsSignUpRequired { get; set; }
    public string ProgramTypeCode { get; set; }
}

public class EventMetaReminderUserModel
{

    public int UserId { get; set; }
    public string FullName { get; set; }
    public string UserEmail { get; set; }
    public string UserType { get; set; }
    public bool BlockPushNotification { get; set; }
    public bool BlockEmail { get; set; }
}
public class EventMetaReminderModel
{
    public long EventMetaId { get; set; }
    public int EventTypeId { get; set; }
    public DateTime StartDate { get; set; }
    public string StartDateWithTimeZone { get; set; }
    public string ReminderTime { get; set; }

    public string TimeZoneShortName { get; set; }

    public DateTime ReminderDate { get; set; }

    public bool IsTeamEvent { get; set; }

    public int OwnerUserId { get; set; }

    public int OwnerOrganizationId { get; set; }

    public string EventTitle { get; set; }

    public int EventStatusId { get; set; }

    public string EventStatusName { get; set; }


}

public class EventGeneralSettingsModel
{
    public bool HasTemplate { get; set; }
    public bool CheckAttendance { get; set; }
}

public class EventDateTimeRangeModel
{
    public string EventDateRange { get; set; }
    public string EventTimeRange { get; set; }
}


public class OrgSeasonExpireReminderModel
{
    public int OrganizationId { get; set; }
    public string OrganizationName { get; set; }
    public string OrgAdminIds { get; set; }
    public int SeasonId { get; set; }
    public string SeasonName { get; set; }
    public DateTime SeasonEndDate { get; set; }
}