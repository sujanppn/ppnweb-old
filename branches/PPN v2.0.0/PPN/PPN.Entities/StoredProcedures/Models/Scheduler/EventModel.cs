using System;
using System.Data;
using CodeFirstStoredProcs;

namespace PPN.Entities.StoredProcedures.Models.Scheduler
{
    public class EventSaveInputModel
    {
        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("EventMetaId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public Int64 EventMetaId { get; set; }

        [StoredProcAttributes.Name("ParentEventId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public Int64? ParentEventId { get; set; }


        [StoredProcAttributes.Name("OwnerOrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OwnerOrganizationId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? RequestingUserId { get; set; }


        [StoredProcAttributes.Name("OfferedSeasonId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OfferedSeasonId { get; set; }

        [StoredProcAttributes.Name("OfferedSeasonTeamId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OfferedSeasonTeamId { get; set; }

        [StoredProcAttributes.Name("EventTypeId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? EventTypeId { get; set; }

        [StoredProcAttributes.Name("EventTitle")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string EventTitle { get; set; }

        [StoredProcAttributes.Name("StartDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? StartDate { get; set; }

        [StoredProcAttributes.Name("EndDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? EndDate { get; set; }

        [StoredProcAttributes.Name("EventTimeZone")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string EventTimeZone { get; set; }

        [StoredProcAttributes.Name("AllDayFlag")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? AllDayFlag { get; set; }

        [StoredProcAttributes.Name("DisableCashCheck")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? DisableCashCheck { get; set; }

        [StoredProcAttributes.Name("RecurrenceRule")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string RecurrenceRule { get; set; }

        [StoredProcAttributes.Name("RecurrenceID")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public Int64? RecurrenceID { get; set; }

        [StoredProcAttributes.Name("RecurrenceException")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string RecurrenceException { get; set; }

        [StoredProcAttributes.Name("Description")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Description { get; set; }

        [StoredProcAttributes.Name("Remarks")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Remarks { get; set; }

        [StoredProcAttributes.Name("ProductShortName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ProductShortName { get; set; }

        [StoredProcAttributes.Name("ProductShortDescription")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ProductShortDescription { get; set; }

        //For Location Table
        [StoredProcAttributes.Name("LocationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public long? LocationId { get; set; }

        [StoredProcAttributes.Name("Location")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Location { get; set; }


        [StoredProcAttributes.Name("UserTimeZone")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string UserTimeZone { get; set; }


        [StoredProcAttributes.Name("IsTeamEvent")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsTeamEvent { get; set; }

        [StoredProcAttributes.Name("EventStatusId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? EventStatusId { get; set; }

        [StoredProcAttributes.Name("CheckAttendance")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? CheckAttendance { get; set; }

        [StoredProcAttributes.Name("Opponent")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Opponent { get; set; }

        [StoredProcAttributes.Name("IsPublicEvent")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsPublicEvent { get; set; }

        [StoredProcAttributes.Name("IsSignUpRequired")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsSignUpRequired { get; set; }

        //[StoredProcAttributes.Name("CoachPaysForEvent")]
        //[StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        //public bool? CoachPaysForEvent { get; set; }

        [StoredProcAttributes.Name("SignUpDueDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime2)]
        public DateTime? SignUpDueDate { get; set; }

        [StoredProcAttributes.Name("IsPublished")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsPublished { get; set; }

        [StoredProcAttributes.Name("SingleFeeForGroupEvent")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? SingleFeeForGroupEvent { get; set; }

        [StoredProcAttributes.Name("EventDocumentName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string EventDocumentName { get; set; }

        [StoredProcAttributes.Name("PublishedDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime2)]
        public DateTime? PublishedDate { get; set; }

        [StoredProcAttributes.Name("FeeAmount")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal? FeeAmount { get; set; }

        [StoredProcAttributes.Name("MaxMemberAllowed")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? MaxMemberAllowed { get; set; }

        [StoredProcAttributes.Name("ReminderTime")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ReminderTime { get; set; }

        [StoredProcAttributes.Name("IsOrganizationEvent")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsOrganizationEvent { get; set; }

        [StoredProcAttributes.Name("WaitingListAllowed")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? WaitingListAllowed { get; set; }

        [StoredProcAttributes.Name("VisibilityFlag")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? VisibilityFlag { get; set; }

        [StoredProcAttributes.Name("InviteeXML")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string InviteeXML { get; set; }

        [StoredProcAttributes.Name("EventCoachesXML")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string EventCoachesXML { get; set; }

        [StoredProcAttributes.Name("SeasonTeamId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? SeasonTeamId { get; set; }


        [StoredProcAttributes.Name("OpponentTeamId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OpponentTeamId { get; set; }


        [StoredProcAttributes.Name("ProgramTypeCode")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ProgramTypeCode { get; set; }

        [StoredProcAttributes.Name("DiscountIds")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string DiscountIds { get; set; }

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

        [StoredProcAttributes.Name("EmailInviteesXML")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string EmailInviteesXML { get; set; }

        [StoredProcAttributes.Name("AgeGroupId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? AgeGroupId { get; set; }


        [StoredProcAttributes.Name("ReturnGUID")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(100)]
        public string ReturnGUID { get; set; }

        [StoredProcAttributes.Name("ProgramTemplateId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? ProgramTemplateId { get; set; }

        [StoredProcAttributes.Name("ReminderFlag")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? ReminderFlag { get; set; }

        [StoredProcAttributes.Name("EventDates")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string EventDates { get; set; }

        [StoredProcAttributes.Name("IsCopyEvent")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsCopyEvent { get; set; }

        [StoredProcAttributes.Name("IsPrivate")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsPrivate { get; set; }

        [StoredProcAttributes.Name("ImportanceLevel")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ImportanceLevel { get; set; }

        [StoredProcAttributes.Name("UnSubscribeFlag")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? UnSubscribeFlag { get; set; }

        [StoredProcAttributes.Name("SeasonId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? SeasonId { get; set; }

        [StoredProcAttributes.Name("SurveyId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? SurveyId { get; set; }

        [StoredProcAttributes.Name("HasSurvey")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? HasSurvey { get; set; }

        [StoredProcAttributes.Name("TournamentUrl")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string TournamentUrl { get; set; }


        [StoredProcAttributes.Name("IsExceptionUpdateOnly")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsExceptionUpdateOnly { get; set; }

        [StoredProcAttributes.Name("CreditCardFeesByInvitee")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? CreditCardFeesByInvitee { get; set; }

        [StoredProcAttributes.Name("TransactionFeesByInvitee")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? TransactionFeesByInvitee { get; set; }

        [StoredProcAttributes.Name("EventImage")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string EventImage { get; set; }

        [StoredProcAttributes.Name("EventImageRemove")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool EventImageRemove { get; set; }

        [StoredProcAttributes.Name("PlayerCanExecute")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool PlayerCanExecute { get; set; }


        [StoredProcAttributes.Name("AddNewInviteesInAllIndividualEvents")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? AddNewInviteesInAllIndividualEvents { get; set; }

        [StoredProcAttributes.Name("EventDocument")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string EventDocument { get; set; }

        [StoredProcAttributes.Name("EventDocumentRemove")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool EventDocumentRemove { get; set; }

        [StoredProcAttributes.Name("DeleteAllIndividualEvents")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool DeleteAllIndividualEvents { get; set; }

        [StoredProcAttributes.Name("UpdateSeriesIndividual")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool UpdateSeriesIndividual { get; set; }

        [StoredProcAttributes.Name("ReservationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public Int64? ReservationId { get; set; }

        [StoredProcAttributes.Name("RecurrenceEndDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? RecurrenceEndDate { get; set; }

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? UserId { get; set; }
    }



    //   @EventMetaId = 2785
    //,@EventTitle  = 'ABC'
    //,@StartDate  = NULL
    //,@EndDate  = NULL
    //,@EventTimeZone  = NULL
    //,@LocationId  = NULL
    //,@Location  = NULL
    //,@RequestingUserID  = 3
    //,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
    //   , @ReturnGUID = @ReturnGUID OUTPUT
    //,@MsgType =	@MsgType OUTPUT
    //   , @MsgText = @MsgText OUTPUT


    public class EventSaveInputModelMob
    {

        [StoredProcAttributes.Name("EventMetaId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public Int64 EventMetaId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? RequestingUserId { get; set; }

        [StoredProcAttributes.Name("EventStatusId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int EventStatusId { get; set; }

        [StoredProcAttributes.Name("EventTitle")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string EventTitle { get; set; }

        [StoredProcAttributes.Name("StartDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? StartDate { get; set; }

        [StoredProcAttributes.Name("EndDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? EndDate { get; set; }


        [StoredProcAttributes.Name("EventTimeZone")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string EventTimeZone { get; set; }


        //For Location Table
        [StoredProcAttributes.Name("LocationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public long? LocationId { get; set; }

        [StoredProcAttributes.Name("Location")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Location { get; set; }


        [StoredProcAttributes.Name("UpdateSeriesIndividual")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool UpdateSeriesIndividual { get; set; }

        [StoredProcAttributes.Name("IsPublicEvent")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsPublicEvent { get; set; }

        [StoredProcAttributes.Name("CheckAttendance")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? CheckAttendance { get; set; }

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

        [StoredProcAttributes.Name("ReturnGUID")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(100)]
        public string ReturnGUID { get; set; }

    }
}
