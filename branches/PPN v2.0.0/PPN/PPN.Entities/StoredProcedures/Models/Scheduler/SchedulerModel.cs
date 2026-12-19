using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations.Schema;
using System.Data;
using System.Linq;
using CodeFirstStoredProcs;
using Newtonsoft.Json;
using System.ComponentModel.DataAnnotations;
using System.Xml.Serialization;
using PPN.Entities.StoredProcedures.Models.Discount;
using PPN.Entities.StoredProcedures.Models.Lookup;

namespace PPN.Entities.StoredProcedures.Models.Scheduler
{

    public class ProgramTypeModel
    {
        public int ProgramTypeId { get; set; }
        public int EventTypeId { get; set; }
        public string ProgramTypeCode { get; set; }
        public string ProgramTypeName { get; set; }
        public bool IsEvaluationRequired { get; set; }
    }

    public class ProgramTemplateModel
    {
        public int PBTemplateId { get; set; }
        public int? OrganizationId { get; set; }
        public int ProgramTypeId { get; set; }
        public int PBSkillLevelId { get; set; }
        public string PBTemplateName { get; set; }
    }
    public class ProgramTemplateGetInput
    {
        [StoredProcAttributes.Name("PBTemplateId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int PBTemplateId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("ProgramTypeId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int ProgramTypeId { get; set; }

        [StoredProcAttributes.Name("AgeGroupId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? AgeGroupId { get; set; }

        [StoredProcAttributes.Name("PBSkillLevelId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? PBSkillLevelId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("SportsId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? SportsId { get; set; }

        [StoredProcAttributes.Name("PassingScore")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Decimal)]
        public decimal? PassingScore { get; set; }

        [StoredProcAttributes.Name("PBTemplateName")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string PBTemplateName { get; set; }

        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? PageNumber { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? PageSize { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? ShowAll { get; set; }
    }

    public class EventDetailGetModel
    {
        [StoredProcAttributes.Name("UserID")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? UserID { get; set; }

        [StoredProcAttributes.Name("OwnerOrganizationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? OwnerOrganizationId { get; set; }
        [StoredProcAttributes.Name("EventMetaId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.BigInt)]
        public Int64? EventMetaId { get; set; }
        [StoredProcAttributes.Name("TimeZoneIdentifier")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string TimeZoneIdentifier { get; set; }

        [StoredProcAttributes.Name("OverrideByEventTimeZone")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool? OverrideByEventTimeZone { get; set; }
        [StoredProcAttributes.Name("EventGuid")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string EventGuid { get; set; }

        [StoredProcAttributes.Name("RootURL")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string RootURL { get; set; }

        //[StoredProcAttributes.Name("CouponCode")]
        //[StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        //public string CouponCode { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(50)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(500)]
        public string MsgText { get; set; }
    }

    public class InviteeModel
    {
        public int? InviteeCode { get; set; }
        public string InviteeType { get; set; }
        public string Name { get; set; }
        public string ID { get; set; }
        public int UserId { get; set; }
    }
    public class EventDetailOutputModel : EventDetailModel
    {
        public List<InviteeModel> Invitees { get; set; }
        public List<DiscountSelectModel> DiscountList { get; set; }
        public List<EventListModel> EventList { get; set; }
    }

    public class EventListModel
    {
        public Int64 EventMetaId { get; set; }
        public string EventTitle { get; set; }
        public DateTime StartDate { get; set; }
        public DateTime EndDate { get; set; }
        public DateTime StartDateWithTimeZone { get; set; }
        public DateTime EndDateWithTimeZone { get; set; }
        public decimal? EventFee { get; set; }
        public bool? EventAcceptedFlag { get; set; }
        public DateTime? SignUpDate { get; set; }
        public bool? PaidForEvent { get; set; }
        public DateTime? PaidDate { get; set; }
        public string AcceptType { get; set; }
        public string PaymentStatusLookupName { get; set; }
        public string PaymentStatusName { get; set; }
        public int? WillPayByCash { get; set; }
        public int? MaxMemberAllowed { get; set; }
        public int? SignupCount { get; set; }
        public bool? QuotaLimitReached { get; set; }
        public bool? IsSignUpRequired { get; set; }

    }

    public class EventDetailModel
    {
        public int? SeasonId { get; set; }
        public string SeasonName { get; set; }
        public string PaymentStatusLookupName { get; set; }
        public string PaymentStatusName { get; set; }
        public string EventTimeZone { get; set; }
        public Int64 EventMetaId { get; set; }
        public Int64? ParentEventId { get; set; }
        public bool? IsSeriesIndividual { get; set; }
        public Guid EventMetaGuid { get; set; }
        public string ProductShortName { get; set; }
        public string ProductShortDescription { get; set; }
        public int? OwnerOrganizationId { get; set; }
        public string OwnerOrganizationName { get; set; }
        public int OwnerUserID { get; set; }
        public string OwnerUserName { get; set; }
        public string OwnerFullName { get; set; }
        public int EventTypeId { get; set; }
        public string EventType { get; set; }
        public string EventTitle { get; set; }
        public DateTime StartDate { get; set; }
        public DateTime EndDate { get; set; }
        public string TimeZoneDisplayName { get; set; }
        public string TimeZoneShortName { get; set; }
        public DateTime StartDateWithTimeZone { get; set; }
        public DateTime EndDateWithTimeZone { get; set; }
        public DateTime StartDateUTC { get; set; }
        public DateTime EndDateUTC { get; set; }
        public bool EventAcceptedFlag { get; set; }
        public bool AllDayFlag { get; set; }
        public bool DisableCashCheck { get; set; }
        public string RecurrenceRule { get; set; }
        public Int64? RecurrenceID { get; set; }
        public string RecurrenceException { get; set; }
        public string Description { get; set; }
        public string Remarks { get; set; }
        public string Location { get; set; }
        public bool IsTeamEvent { get; set; }
        public int? EventStatusId { get; set; }
        public bool CheckAttendance { get; set; }
        public bool IsActive { get; set; }
        public bool? IsPublicEvent { get; set; }
        public string EventStatusName { get; set; }
        public string AgeGroupName { get; set; }
        public int? OfferedSeasonId { get; set; }
        public int? OfferedSeasonTeamId { get; set; }
        public bool IsFeeRequired { get; set; }
        public bool IsSignUpRequired { get; set; }
        public DateTime? SignUpDueDate { get; set; }
        public bool IsPublished { get; set; }
        public decimal? FeeAmount { get; set; }
        public bool? SingleFeeForGroupEvent { get; set; }
        public int? MaxMemberAllowed { get; set; }
        public string ReminderTime { get; set; }
        public string ProgramTemplateName { get; set; }
        public bool IsOrganizationEvent { get; set; }
        public bool? WaitingListAllowed { get; set; }
        public bool? VisibilityFlag { get; set; }
        public bool? ReminderFlag { get; set; }
        public string Coaches { get; set; }
        public bool AllowAddEdit { get; set; }
        public int SignupCount { get; set; }
        public string Opponent { get; set; }
        public int? OpponentTeamId { get; set; }
        public bool? CoachPaysForEvent { get; set; }
        public bool? IsAlwaysVisible { get; set; }

        public bool IsPrivate { get; set; }
        public string ImportanceLevel { get; set; }
        public int? SeasonTeamId { get; set; }
        public string SeasonTeamName { get; set; }
        public bool? IsEventCoach { get; set; }
        public int? SurveyId { get; set; }
        public bool? SurveyStatus { get; set; }
        public bool? HasSurvey { get; set; }
        public string TournamentUrl { get; set; }
        public string OrganizationLogo { get; set; }
        public string OrgBrandImage { get; set; }
        public string MimeType { get; set; }
        public bool? IsSurveySkipped { get; set; }
        public bool? IsMyTeamEvent { get; set; }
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
        public string EventCoachJson { get; set; }
        public object EventCoachList { get; set; }
        public bool IsGameRoster { get; set; }
        public bool ISRosterApproved { get; set; }
        public int? ProgramTemplateId { get; set; }
        public int? AgeGroupId { get; set; }
        public int? ProgramTypeId { get; set; }
        public string ProgramTypeCode { get; set; }
        public bool AllPlayerFlag { get; set; }
        [JsonIgnore]
        public string InviteesByEmail { get; set; }
        public bool IsInvited { get; set; }
        public bool CanExecute { get; set; }
        public string ProgramStatus { get; set; }
        public string CreatedBy { get; set; }
        public DateTime CreatedOn { get; set; }
        public string LastUpdatedBy { get; set; }
        public DateTime? LastUpdatedOn { get; set; }
        public string LicenseType { get; set; }
        public string LicenseStatus { get; set; }
        public string LicenseLookup { get; set; }
        public string[] EmailInvitees
        {
            get
            {
                if (string.IsNullOrEmpty(InviteesByEmail))
                    return new string[0];
                return InviteesByEmail.Split(',');
            }
            set
            {
                if (!string.IsNullOrEmpty(InviteesByEmail))
                    value = InviteesByEmail.Split(',');
            }
        }

        public long? LocationId { get; set; }
        public string LocationName { get; set; }
        public string Notes { get; set; }
        public string Url { get; set; }
        public string Street1 { get; set; }
        public string Street2 { get; set; }
        public string City { get; set; }
        public string State { get; set; }
        public string Country { get; set; }
        public string ZipCode { get; set; }
        public bool PaidForEvent { get; set; }
        public int? EventSportsId { get; set; }
        public string SportsName { get; set; }
        public string AcceptType { get; set; }
        public decimal? TransactionFee { get; set; }
        public decimal? CreditCardFee { get; set; }
        public decimal? CheckOutPrice { get; set; }
        public decimal? NetPay { get; set; }
        public bool CreditCardFeesByInvitee { get; set; }
        public bool TransactionFeesByInvitee { get; set; }
        public bool EnablePaymentSystem { get; set; }
        public bool EnableCashNCheque { get; set; }
        public decimal? DiscountAmount { get; set; }
        public decimal? CheckOutPriceWithoutDiscount { get; set; }
        public string EventImage { get; set; }
        public bool? PlayerCanExecute { get; set; }
        public int? WillPayByCash { get; set; }
        public string EventDocument { get; set; }
        public string EventDocumentName { get; set; }
        public decimal? TotalPaidAmount { get; set; }
        public Int64? ReservationId { get; set; }
        public string ReservationTitle { get; set; }
        public Int64? StationId { get; set; }
        public string StationName { get; set; }
        public bool? UseScore { get; set; }
        public string LocationForMap { get; set; }
    }
    public class EventSaveModel
    {
        public bool? IsExceptionUpdateOnly { get; set; }
        public bool IsTryOut { get; set; }
        public string ActionType { get; set; }
        public Int64 EventMetaId { get; set; }
        public string ProductShortName { get; set; }
        public string ProductShortDescription { get; set; }
        public string ProgramTypeCode { get; set; }
        [Required]
        [Display(Name = "Event Type")]
        [Range(1, Int32.MaxValue, ErrorMessage = "{0} is required.")]
        public int? EventTypeId { get; set; }
        [Required]
        [Display(Name = "Event Title")]
        public string EventTitle { get; set; }
        public string EventTimeZone { get; set; }
        public int? OwnerOrganizationId { get; set; }
        public int? SeasonId { get; set; }
        public string TournamentUrl { get; set; }
        public int? ProgramTemplateId { get; set; }
        public int? AgeGroupId { get; set; }
        public bool AllDayFlag { get; set; }
        [DataType(DataType.DateTime, ErrorMessage = "Invalid Start Date")]
        public DateTime? StartDate { get; set; }
        [DataType(DataType.DateTime, ErrorMessage = "Invalid End Date")]
        public DateTime? EndDate { get; set; }
        public bool IsTeamEvent { get; set; }
        public int? SeasonTeamId { get; set; }
        [Required]
        [Range(1, Int32.MaxValue, ErrorMessage = "{0} is required.")]
        [Display(Name = "Event Status")]
        public int? EventStatusId { get; set; }
        public long? LocationId { get; set; }
        public string Location { get; set; }
        public string UserTimezone { get; set; }
        public string Description { get; set; }
        public bool CheckAttendance { get; set; }
        //  public int OwnerUserID { get; set; }
        public Int64? RecurrenceID { get; set; }
        public int? OfferedSeasonId { get; set; }
        public int? OfferedSeasonTeamId { get; set; }
        public string RecurrenceRule { get; set; }
        public string RecurrenceException { get; set; }
        public string Remarks { get; set; }
        public bool? IsSignUpRequired { get; set; }
        public DateTime? SignUpDueDate { get; set; }
        public bool IsPublicEvent { get; set; }
        public bool IsPublished { get; set; }
        public decimal? FeeAmount { get; set; }
        public bool? VisibilityFlag { get; set; }
        public int? MaxMemberAllowed { get; set; }
        public bool IsOrganizationEvent { get; set; }
        public bool? WaitingListAllowed { get; set; }
        public bool? ReminderFlag { get; set; }
        public string ReminderTime { get; set; }
        public string[] Attendees { get; set; }
        public List<Int64> EventCoaches { get; set; }
        public string[] EmailInvitees { get; set; }
        public bool? DisableCashCheck { get; set; }
        public string Opponent { get; set; }
        public int? OpponentTeamId { get; set; }  //added for OpponentTeamId..
        public bool? CoachPaysForEvent { get; set; }
        public int? SurveyId { get; set; }
        public bool? HasSurvey { get; set; }
        [NotMapped]
        public string EmailInviteesXml
        {
            get
            {
                var model = "<EMAILINVITEES>";
                if (EmailInvitees != null && EmailInvitees.Any())
                {
                    foreach (var emailInvitee in EmailInvitees)
                    {
                        model += string.Format("<INVITEE>{0}</INVITEE>", emailInvitee);
                    }
                }
                model += "</EMAILINVITEES>";
                return model;
            }
        }

        [NotMapped]
        public string AttendeesXml
        {
            get
            {
                var model = "<INVITEES>";
                if (Attendees != null && Attendees.Any())
                {
                    foreach (var attendee in Attendees.Where(x => !x.Contains("?")))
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
        public bool SendNotify { get; set; }
        [MaxLength(500, ErrorMessage = "Notification message should not be more than 500 characters.")]
        public string CustomNotificationMessage { get; set; }
        public bool IsDragged { get; set; }
        public bool IsCopyEvent { get; set; }
        public bool IsPrivate { get; set; }
        public string ImportanceLevel { get; set; }
        public bool CreditCardFeesByInvitee { get; set; }
        public bool TransactionFeesByInvitee { get; set; }
        public int[] DiscountIds { get; set; }
        public string EventImage { get; set; }
        public bool? EventImageRemove { get; set; }
        public string EventDocument { get; set; }
        public bool? EventDocumentRemove { get; set; }
        public bool? PlayerCanExecute { get; set; }
        public bool? AddNewInviteesInAllIndividualEvents { get; set; }
        public Int64? CloneEventId { get; set; }
        public bool? UpdateSeriesIndividual { get; set; }

        public bool? SingleFeeForGroupEvent { get; set; }
        public string EventDocumentName { get; set; }
        public int? ReservationId { get; set; }
        public DateTime? RecurrenceEndDate { get; set; }
        public int? UserId { get; set; }
        public Int64? ParentEventId { get; set; }

        public List<RecurringEventDates> EventRecurrenceDates { get; set; }

        [NotMapped]
        public string EventRecurrenceDatesXml
        {
            get
            {
                if (EventRecurrenceDates == null || !EventRecurrenceDates.Any())
                {
                    return "";
                }
                try
                {
                    var model = "<ArrayOfRecurringEventDates>";
                    foreach (var dt in EventRecurrenceDates)
                    {
                        model += string.Format("<RecurringEventDates><StartDate>{0}</StartDate><EndDate>{1}</EndDate></RecurringEventDates>", dt.StartDate, dt.EndDate);
                    }
                    model += "</ArrayOfRecurringEventDates>";
                    return model;
                }
                catch (Exception ex)
                {
                    return "";
                }
            }
        }
    }

    public class EventSaveModelMob
    {
        public Int64 EventMetaId { get; set; }
        public bool SendNotify { get; set; }
        public bool? IsPublicEvent { get; set; }
        public string CustomNotificationMessage { get; set; }
        [Required]
        [Display(Name = "Event Title")]
        public string EventTitle { get; set; }
        public string EventTimeZone { get; set; }
        [DataType(DataType.DateTime, ErrorMessage = "Invalid Start Date")]
        public DateTime? StartDate { get; set; }
        [DataType(DataType.DateTime, ErrorMessage = "Invalid End Date")]
        public DateTime? EndDate { get; set; }
        [Required]
        [Range(1, Int32.MaxValue, ErrorMessage = "{0} is required.")]
        [Display(Name = "Event Status")]
        public int? EventStatusId { get; set; }
        public long? LocationId { get; set; }
        public bool? UpdateSeriesIndividual { get; set; }
        public bool? CheckAttendance { get; set; }

    }

    public class CoachAttendanceSaveModel
    {
        public int EventMetaId { get; set; }
        public string AttendanceList { get; set; }
    }
    public class EventRescheduledModel
    {
        public Int64 EventMetaId { get; set; }
        public DateTime? StartDate { get; set; }
        public DateTime? EndDate { get; set; }
        public string EventTimeZone { get; set; }
    }

    public class EventSignUpInputModel
    {

        [StoredProcAttributes.Name("EventMetaId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public Int64? EventMetaId { get; set; }

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? UserId { get; set; }

        [StoredProcAttributes.Name("AcceptType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string AcceptType { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? RequestingUserId { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(50)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(500)]
        public string MsgText { get; set; }

    }
    public class SignupRequest
    {
        public Int64 EventMetaId { get; set; }
        public bool? SignedUp { get; set; }
        public bool? AttendingFlag { get; set; }
        public int UserId { get; set; }

    }

    public class SignupInputModel
    {
        public Int64 EventMetaId { get; set; }
        public string AcceptType { get; set; }
        public int UserId { get; set; }
        public string ConfirmationNumber { get; set; }
    }

    public class MultipleSignupInputModel
    {
        [Required]
        [Display(Name = "Event")]
        public Int64[] EventMetaIds { get; set; }
        public string AcceptType { get; set; }
        public int UserId { get; set; }

        public int RequestingUserId { get; set; }
    }

    public class SignupCancelRequest
    {
        public Int64 EventMetaId { get; set; }
        public int UserId { get; set; }
    }
    public class MultipleSignupCancelRequest
    {
        public Int64[] EventMetaIds { get; set; }
        public int UserId { get; set; }
    }

    public class EventListFilterModel
    {
        public int UserId { get; set; }
        public int? OwnerOrganizationId { get; set; }
        public int EventTypeId { get; set; }
        public DateTime? StartDate { get; set; }
        public DateTime? EndDate { get; set; }
        public int EventStatusId { get; set; }
        public bool IsFeeRequired { get; set; }
        public bool IsSignUpRequired { get; set; }
        public Int16 ShowDeleted { get; set; }
        public string TimeZoneIdentifier { get; set; }
        public bool IsPersonalEvent { get; set; }
        public int SelectedTeam { get; set; }
    }

    public class EventListOutputModel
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
    }

    public class TeamEventListFilterParametersModel
    {
        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int UserId { get; set; }

        [StoredProcAttributes.Name("OwnerOrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OwnerOrganizationId { get; set; }

        [StoredProcAttributes.Name("EventTypeId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? EventTypeId { get; set; }

        [StoredProcAttributes.Name("EventTypeName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string EventTypeName { get; set; }

        [StoredProcAttributes.Name("StartDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? StartDate { get; set; }

        [StoredProcAttributes.Name("EndDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? EndDate { get; set; }

        [StoredProcAttributes.Name("EventStatusId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? EventStatusId { get; set; }

        [StoredProcAttributes.Name("IsFeeRequired")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsFeeRequired { get; set; }

        [StoredProcAttributes.Name("IsSignUpRequired")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsSignUpRequired { get; set; }

        [StoredProcAttributes.Name("ShowDeleted")]
        [StoredProcAttributes.ParameterType(SqlDbType.SmallInt)]
        public Int16 ShowDeleted { get; set; }

        [StoredProcAttributes.Name("TimeZoneIdentifier")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string TimeZoneIdentifier { get; set; }

        [StoredProcAttributes.Name("IsPersonalEvent")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsPersonalEvent { get; set; }

        [StoredProcAttributes.Name("SelectedTeam")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? SelectedTeam { get; set; }

        [StoredProcAttributes.Name("IsEvaluation")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsEvaluation { get; set; }

        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PageNumber { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PageSize { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool ShowAll { get; set; }
    }

    public class EventListFilterParametersModel
    {
        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int UserId { get; set; }

        [StoredProcAttributes.Name("SeasonIds")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string SeasonIds { get; set; }

        [StoredProcAttributes.Name("SeasonTeamIds")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string SeasonTeamIds { get; set; }

        [StoredProcAttributes.Name("OwnerOrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OwnerOrganizationId { get; set; }

        [StoredProcAttributes.Name("EventTitle")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string EventTitle { get; set; }

        [StoredProcAttributes.Name("EventTypeId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? EventTypeId { get; set; }

        [StoredProcAttributes.Name("SportsId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? SportsId { get; set; }

        [StoredProcAttributes.Name("EventTypeName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string EventTypeName { get; set; }

        [StoredProcAttributes.Name("StartDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? StartDate { get; set; }

        [StoredProcAttributes.Name("EndDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? EndDate { get; set; }

        [StoredProcAttributes.Name("EventStatusId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? EventStatusId { get; set; }

        [StoredProcAttributes.Name("IsFeeRequired")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsFeeRequired { get; set; }

        [StoredProcAttributes.Name("IsSignUpRequired")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsSignUpRequired { get; set; }

        [StoredProcAttributes.Name("ShowDeleted")]
        [StoredProcAttributes.ParameterType(SqlDbType.SmallInt)]
        public Int16 ShowDeleted { get; set; }

        [StoredProcAttributes.Name("TimeZoneIdentifier")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string TimeZoneIdentifier { get; set; }

        [StoredProcAttributes.Name("IsPersonalEvent")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsPersonalEvent { get; set; }

        [StoredProcAttributes.Name("IsPrivate")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsPrivate { get; set; }

        [StoredProcAttributes.Name("SelectedTeam")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? SelectedTeam { get; set; }

        [StoredProcAttributes.Name("IsEvaluation")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsEvaluation { get; set; }

        [StoredProcAttributes.Name("IsMyAgenda")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool IsMyAgenda { get; set; }

        [StoredProcAttributes.Name("SignedupEventOnly")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? SignedupEventOnly { get; set; }

        [StoredProcAttributes.Name("ProgramType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ProgramType { get; set; }

        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PageNumber { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PageSize { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool ShowAll { get; set; }
    }


    public class EventListCountsFilterParametersModel
    {
        [StoredProcAttributes.Name("UserID")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int UserId { get; set; }

        [StoredProcAttributes.Name("SeasonIds")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string SeasonIds { get; set; }

        [StoredProcAttributes.Name("OwnerOrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OwnerOrganizationId { get; set; }

        [StoredProcAttributes.Name("EventMetaId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? EventMetaId { get; set; }

        [StoredProcAttributes.Name("EventTypeId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? EventTypeId { get; set; }

        [StoredProcAttributes.Name("SportsId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? SportsId { get; set; }


        [StoredProcAttributes.Name("StartDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? StartDate { get; set; }

        [StoredProcAttributes.Name("EndDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? EndDate { get; set; }


        [StoredProcAttributes.Name("IsFeeRequired")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsFeeRequired { get; set; }

        [StoredProcAttributes.Name("IsSignUpRequired")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsSignUpRequired { get; set; }


        [StoredProcAttributes.Name("TimeZoneIdentifier")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string TimeZoneIdentifier { get; set; }

    }

    public class PublicEventListFilterParametersModel
    {
        [StoredProcAttributes.Name("SeasonIds")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string SeasonIds { get; set; }

        [StoredProcAttributes.Name("OwnerOrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OwnerOrganizationId { get; set; }

        [StoredProcAttributes.Name("PPNDomain")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string PPNDomain { get; set; }

        [StoredProcAttributes.Name("EventTitle")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string EventTitle { get; set; }

        [StoredProcAttributes.Name("EventTypeId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? EventTypeId { get; set; }

        [StoredProcAttributes.Name("SportsId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? SportsId { get; set; }

        [StoredProcAttributes.Name("LocationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? LocationId { get; set; }

        [StoredProcAttributes.Name("EventTypeName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string EventTypeName { get; set; }

        [StoredProcAttributes.Name("StartDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? StartDate { get; set; }

        [StoredProcAttributes.Name("EndDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? EndDate { get; set; }

        [StoredProcAttributes.Name("EventStatusId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? EventStatusId { get; set; }

        [StoredProcAttributes.Name("TimeZoneIdentifier")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string TimeZoneIdentifier { get; set; }


        [StoredProcAttributes.Name("RootUrl")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string RootUrl { get; set; }

        [StoredProcAttributes.Name("IsEvaluation")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsEvaluation { get; set; }

        [StoredProcAttributes.Name("ProgramType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ProgramType { get; set; }

        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PageNumber { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PageSize { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool ShowAll { get; set; }
    }

    public class EventProgramFilterParametersModel
    {
        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int UserId { get; set; }

        [StoredProcAttributes.Name("OwnerOrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OwnerOrganizationId { get; set; }

        [StoredProcAttributes.Name("StartDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? StartDate { get; set; }

        [StoredProcAttributes.Name("EndDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? EndDate { get; set; }

        [StoredProcAttributes.Name("EventStatusId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? EventStatusId { get; set; }

        [StoredProcAttributes.Name("IsFeeRequired")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsFeeRequired { get; set; }

        [StoredProcAttributes.Name("IsSignUpRequired")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsSignUpRequired { get; set; }

        [StoredProcAttributes.Name("ShowDeleted")]
        [StoredProcAttributes.ParameterType(SqlDbType.SmallInt)]
        public Int16 ShowDeleted { get; set; }

        [StoredProcAttributes.Name("TimeZoneIdentifier")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string TimeZoneIdentifier { get; set; }

        [StoredProcAttributes.Name("SeasonIds")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string SeasonIds { get; set; }

        [StoredProcAttributes.Name("SportsId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? SportsId { get; set; }



        [StoredProcAttributes.Name("IsPersonalEvent")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsPersonalEvent { get; set; }

        [StoredProcAttributes.Name("IsPrivate")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsPrivate { get; set; }

        [StoredProcAttributes.Name("SelectedTeam")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? SelectedTeam { get; set; }

        [StoredProcAttributes.Name("IsEvaluation")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsEvaluation { get; set; }

        [StoredProcAttributes.Name("IsMyAgenda")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool IsMyAgenda { get; set; }

        [StoredProcAttributes.Name("ProgramType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ProgramType { get; set; }

        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PageNumber { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PageSize { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool ShowAll { get; set; }
    }

    public class UserSignedUpEventsParam
    {
        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int UserId { get; set; }

        [StoredProcAttributes.Name("IsSignuped")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool IsSignuped { get; set; }

        [StoredProcAttributes.Name("IsAcceptEvent")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool IsAccepted { get; set; }

        [StoredProcAttributes.Name("StartDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? StartDate { get; set; }

        [StoredProcAttributes.Name("EndDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? EndDate { get; set; }

        [StoredProcAttributes.Name("TimeZoneIdentifier")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string TimeZoneIdentifier { get; set; }

        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PageNumber { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PageSize { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool ShowAll { get; set; }
    }
    public class EventListGetModel
    {
        public Int64 EventMetaId { get; set; }
        public int? OwnerOrganizationId { get; set; }
        public string EventTitle { get; set; }
        public int? EventStatusId { get; set; }
        public string EventStatusName { get; set; }
        public int EventTypeId { get; set; }
        public bool? IsAlwaysVisible { get; set; }
        public string ProductShortName { get; set; }
        public string ProductShortDescription { get; set; }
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
        public int? HomeSeasonTeamId { get; set; }
        public int? OpponentTeamId { get; set; }
        public Int64? HomeTeamGameRosterId { get; set; }
        public Int64? OpponentTeamGameRosterId { get; set; }
        public int? HomeTeamScore { get; set; }
        public int? AwayTeamScore { get; set; }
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
        public int TotalSignedUpCoaches { get; set; }
        public int TotalSignedUpPlayers { get; set; }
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

        public DateTime StartDateWithEventTimezone { get; set; }
        public DateTime EndDateWithEventTimezone { get; set; }
        public string EventTimeZoneShortName { get; set; }
        public DateTime StartDateUTC { get; set; }
        public DateTime EndDateUTC { get; set; }
    }


    public class EventCountListGetModel
    {
        public int? EventCnt { get; set; }
        public DateTime EventDate { get; set; }
    }

    public partial class PlayerLatestEvaluationModel_Pagination
    {
        public List<PlayerLatestEvaluationModel> PlayerLatestEvaluationModel { get; set; }
        public Pagination pagination { get; set; }
    }

    public partial class PlayerLatestSurveyModel_Pagination
    {
        public List<PlayerSurveyEventList> PlayerLatestSurveyModel { get; set; }
        public Pagination pagination { get; set; }
    }

    public class PlayerSurveyEventList
    {
        public int SurveyId { get; set; }
        public string Surveyname { get; set; }
        public Int64 EventMetaId { get; set; }
        public string EventTitle { get; set; }
        public string EventName { get; set; }
        public DateTime StartDate { get; set; }
    }

    //public partial class PlayerLatestEvaluationGetModel
    //{


    //   // int requestingUserId, int userId, bool isOffered, string timeZone, int pageNumber, int pageSize, int organizationId = 0
    //}
    //
    public partial class EventListPaginatioinModel
    {
        public List<EventListGetModel> EventListGetModel { get; set; }
        public Pagination pagination { get; set; }

    }
    public class PlayerLatestEvaluationModel
    {
        public int TryoutId { get; set; }
        public DateTime StartDate { get; set; }
        public DateTime? OfferedDate { get; set; }
        public Int64 EventMetaId { get; set; }
        public string EventTitle { get; set; }
        public string EventLocation { get; set; }
        public string CoachNotes { get; set; }
        public string Strength { get; set; }
        public string Weakness { get; set; }
        public string ActionPlan { get; set; }
        public string OrgName { get; set; }
        public decimal? FeeAmount { get; set; }
        public string PaymentStatusName { get; set; }
        public string OrgCity { get; set; }
        public string OrgState { get; set; }
        public string OrgLogo { get; set; }
        private object _evaluationAverage;
        public object EvaluationAverage
        {
            get
            {
                return _evaluationAverage == null ? null : JsonConvert.DeserializeObject(_evaluationAverage.ToString());
            }
            set { _evaluationAverage = value; }
        }
        public decimal? TotalScore { get; set; }
        public decimal? AverageScore { get; set; }

        public int? OrganizationId { get; set; }
    }

    public class EventAttendance
    {
        public int UserId { get; set; }
        public int EventInviteesId { get; set; }
        [XmlIgnore]
        public string FullName { get; set; }
        [XmlIgnore]
        public string UserProfileImage { get; set; }
        [XmlIgnore]
        public bool AttendanceFlag { get; set; }
    }

    public class EventAttendanceNew
    {
        public int UserId { get; set; }
        public int EventInviteesId { get; set; }
        [XmlIgnore]
        public string FullName { get; set; }
        [XmlIgnore]
        public string UserProfileImage { get; set; }
        [XmlIgnore]
        public bool AttendanceFlag { get; set; }
        public string AcceptType { get; set; }
        public decimal? PaidAmount { get; set; }
        public DateTime? PaidDate { get; set; }
        [XmlIgnore]
        public string UserType { get; set; }
        [XmlIgnore]
        public string UserTypeName { get; set; }
        public int? Age { get; set; }
        public Int16? GraduationYear { get; set; }

        public string EventPaymentStatusLookUp { get; set; }
        public string EventPaymentStatusName { get; set; }
    }

    public class EventAttendanceGetModel
    {
        public bool AllowEdit { get; set; }
        public List<EventAttendance> EventAttendance { get; set; }
    }

    public class EventAttendanceGetModelNew
    {
        public bool AllowEdit { get; set; }
        public List<EventAttendanceNew> EventAttendance { get; set; }
    }

    public class EventAttendanceSaveModel
    {
        public List<EventAttendance> EventAttendance { get; set; }
        public int EventMetaId { get; set; }
    }

    public class RecurringEventDates
    {
        public DateTime StartDate { get; set; }
        public DateTime EndDate { get; set; }
    }
    public class NotesModel
    {
        public Int64 EventMetaId { get; set; }
        public int UserId { get; set; }
        public string EventNote { get; set; }
        public DateTime CreatedDate { get; set; }
    }

    /// <summary>
    /// UnSubscribe or Subscribe scheduler event sundar 2016-45-45 update // 2565-45-454
    /// </summary>
    public class EventUnSubscribeModel
    {
        public int UserId { get; set; }
        public string EventTitle { get; set; }
        public DateTime UnSubscribeDate { get; set; }
        public int EventUnSubscribeId { get; set; }
        public Int64 EventMetaId { get; set; }
        public bool IsUnSubscribed { get; set; }

        public List<EventUnSubscribeModel> EventUnSubscribeModelList { get; set; }

    }

    public class EventFeeOutputModel
    {
        public Int64 EventMetaId { get; set; }

        public bool DisableCashCheck { get; set; }

        public decimal? DiscountAmount { get; set; }

        public decimal? CheckOutPrice { get; set; }

        public decimal? CheckOutPriceWithoutDiscount { get; set; }

        public decimal? TransactionFee { get; set; }

        public decimal? CreditCardFee { get; set; }

        public decimal? NetPay { get; set; }
    }

    public class EventDetailModelForTemplate
    {
        public Int64 EventMetaId { get; set; }
        public Guid EventMetaGuid { get; set; }
        public string EventTitle { get; set; }
        public string EventTimeZone { get; set; }
        public string TimeZoneDisplayName { get; set; }
        public DateTime StartDateWithTimeZone { get; set; }
        public DateTime EndDateWithTimeZone { get; set; }
        public string Location { get; set; }
        public int? OwnerOrganizationId { get; set; }
        public string OwnerOrganizationName { get; set; }
        public int OwnerUserID { get; set; }
        public int EventTypeId { get; set; }
        public string EventType { get; set; }
        public string OrganizationLogo { get; set; }
        public string LocationName { get; set; }
        public decimal? DiscountAmount { get; set; }
        public decimal? CheckOutPriceWithoutDiscount { get; set; }
        public bool CreditCardFeesByInvitee { get; set; }
        public bool TransactionFeesByInvitee { get; set; }
        public decimal? FeeAmount { get; set; }
        public long? LocationId { get; set; }
        public string Description { get; set; }
        public string Remarks { get; set; }
    }

    public class PlayerEval_SpInput
    {
        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? UserId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("StartDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? StartDate { get; set; }

        [StoredProcAttributes.Name("EndDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? EndDate { get; set; }

        [StoredProcAttributes.Name("SearchText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string SearchText { get; set; }

        [StoredProcAttributes.Name("SportsId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? SportsId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("TimeZone")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string TimeZone { get; set; }

        [StoredProcAttributes.Name("IsOffered")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsOffered { get; set; }

        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PageNumber { get; set; }

        [StoredProcAttributes.Name("ShowDeleted")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? ShowDeleted { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PageSize { get; set; }

        [StoredProcAttributes.Name("Field")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Field { get; set; }

        [StoredProcAttributes.Name("Dir")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Dir { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? ShowAll { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(20)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(200)]
        public string MsgText { get; set; }
    }

    public class PlayerSurvey_SpInput
    {
        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? UserId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("StartDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? StartDate { get; set; }

        [StoredProcAttributes.Name("EndDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? EndDate { get; set; }

        [StoredProcAttributes.Name("SearchText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string SearchText { get; set; }

        [StoredProcAttributes.Name("SportsId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? SportsId { get; set; }

        [StoredProcAttributes.Name("TimeZone")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string TimeZone { get; set; }

        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PageNumber { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PageSize { get; set; }

        [StoredProcAttributes.Name("Field")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Field { get; set; }

        [StoredProcAttributes.Name("Dir")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Dir { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? ShowAll { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(20)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(200)]
        public string MsgText { get; set; }
    }
}
