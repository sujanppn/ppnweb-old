using System;
using System.Collections.Generic;
using System.Data;
using CodeFirstStoredProcs;
using Newtonsoft.Json;
using PPN.Entities.StoredProcedures.Models.Lookup;

namespace PPN.Entities.StoredProcedures.Models.Survey
{

    public class SurveyReminderEventsModel
    {
        public Int64 EventMetaId { get; set; }
        public string EventTitle { get; set; }
        public DateTime? StartDateUtc { get; set; }
        public DateTime? EndDateUtc { get; set; }
        public int SurveyId { get; set; }
        public string EventDate { get; set; }

    }


    public class SurveyAdminSideModel
    {
        public int SurveyId { get; set; }
        public string SurveyName { get; set; }
        public string OrganizationName { get; set; }
        public string SurveyCode { get; set; }
        public bool? IsActive { get; set; }
        public string SurveyDescription { get; set; }
        public string SurveyInstruction { get; set; }
        public bool IsSurveyUsedInEvent { get; set; }
    }

    public class SurveyReminderUsersModel
    {
        public int UserId { get; set; }
    }
    public class SurveySelectModel
    {
        public int SurveyId { get; set; }
        public string SurveyCode { get; set; }
        public string SurveyName { get; set; }
        public string SurveyDescription { get; set; }
        public int? Usage { get; set; }
    }

    public class SurveyQuestionJsonModel
    {
        private object _surveyQuestionJson;
        public object SurveyQuestionJson
        {
            get
            {
                return _surveyQuestionJson == null ? null : JsonConvert.DeserializeObject(_surveyQuestionJson.ToString());
            }
            set
            {
                _surveyQuestionJson = value;
            }
        }
        public int UserSurveyId { get; set; }
    }

    public class BodyPartInjuryModel
    {
        public int BodyPartId { get; set; }
        public string BodyPartName { get; set; }
        public int? BodyPainTypeId { get; set; }
        public string BodyPainType { get; set; }
        public int? Severity { get; set; } 
    }

    public class SurveyAdminNotificationModel
    {
        public string EventTitle { get; set; }
        public DateTime? EventDate { get; set; }
        public int OrganizationId { get; set; }
        public DateTime? SurveyDate { get; set; }
        public string UserFullName { get; set; }
        public string InjuredPartJson { get; set; }
        public int? UserSurveyId { get; set; }
    }

    public class SurveyAdminNotification_InputModel
    {
        public Int64 EventMetaId { get; set; }
        public int UserSurveyId { get; set; }
        public string BodyPartIds { get; set; }
        public int? RequestingUserId { get; set; }
    }

    public class UserSurveyAnswersInputModel
    {

        [StoredProcAttributes.Name("IsSubmitted")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsSubmitted { get; set; }

        [StoredProcAttributes.Name("UserSurveyId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? SurveyUserId { get; set; }

        [StoredProcAttributes.Name("SurveyId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? SurveyId { get; set; }

        [StoredProcAttributes.Name("EventMetaId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public Int64? EventMetaId { get; set; }

        [StoredProcAttributes.Name("SurveyAnsXML")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string SurveyAnsXml { get; set; }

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

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int UserId { get; set; }

    }

    public class PendingSurveyReminderGetInputModel
    {

        [StoredProcAttributes.Name("EventMetaId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public Int64 EventMetaId { get; set; }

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

        [StoredProcAttributes.Name("SurveyId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        public int SurveyId { get; set; }


        [StoredProcAttributes.Name("EventTitle")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(1024)]
        public string EventTitle { get; set; }

        [StoredProcAttributes.Name("EventDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(1024)]
        public string EventDate { get; set; }

        [StoredProcAttributes.Name("EventStartDateUtc")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        public DateTime? EventStartDateUtc { get; set; }

        [StoredProcAttributes.Name("EventEndDateUtc")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        public DateTime? EventEndDateUtc { get; set; }



    }

    public class SurveySkipUpdateInputModel
    {


        [StoredProcAttributes.Name("SkipFlag")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? SkipFlag { get; set; }

        [StoredProcAttributes.Name("EventMetaId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public Int64? EventMetaId { get; set; }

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

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int UserId { get; set; }

    }

    public class SurveyCopyViewModel
    {
        public int OrganizationId { get; set; }
        public int SurveyId { get; set; }
    }
    public class EventMetaWithSurveyGetInputModel
    {

        [StoredProcAttributes.Name("StartDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? StartDate { get; set; }

        [StoredProcAttributes.Name("EndDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? EndDate { get; set; }

        [StoredProcAttributes.Name("EventTitle")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string EventTitle { get; set; }

        [StoredProcAttributes.Name("TimeZoneIdentifier")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string TimeZoneIdentifier { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("SeasonId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? SeasonId { get; set; }


        [StoredProcAttributes.Name("EventStatusId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? EventStatusId { get; set; }

        [StoredProcAttributes.Name("UserID")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int UserID { get; set; }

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
    public class EventMetaWithSurveyModel
    {
        public Int64 EventMetaId { get; set; }
        public int SurveyId { get; set; }
        public string SurveyCode { get; set; }
        public string SurveyName { get; set; }
        public string SurveyDescription { get; set; }
        public int? EventStatusId { get; set; }
        public string EventTitle { get; set; }
        public DateTime StartDate { get; set; }
        public DateTime EndDate { get; set; }
        public bool? IsActive { get; set; }
        public bool? AllowAddEdit { get; set; }

    }
    public class EventMetaWithSurveyPagination : PaginationModel
    {
        public List<EventMetaWithSurveyModel> EventMetaWithSurveyModel { get; set; }
    }





    public class SurveyUserListGetInputModel
    {

        [StoredProcAttributes.Name("EventMetaId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public Int64? EventMetaId { get; set; }

        [StoredProcAttributes.Name("SurveyId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? SurveyId { get; set; }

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

        [StoredProcAttributes.Name("RootUrl")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]

        public string RootUrl { get; set; }

    }

    public class SurveyComplianceReport_InputSpModel
    {

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("SurveyId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int SurveyId { get; set; }

        [StoredProcAttributes.Name("FromDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime FromDate { get; set; }

        [StoredProcAttributes.Name("ToDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime ToDate { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }
    }


    public class SurveyUserListModel
    {
        public int UserId { get; set; }
        public int UserSurveyId { get; set; }
        public string UserFullName { get; set; }
        public DateTime SubmittedDate { get; set; }
        public string UserProfileImage { get; set; }
        public string SurveyStatus { get; set; }

    }
    public class SurveyUserListPagination : PaginationModel
    {
        public List<SurveyUserListModel> SurveyUserListModel { get; set; }
    }

    public class SurveyComplianceReportGetModel
    {
        public DateTime? EventStartDate { get; set; }
        public decimal? Compliance { get; set; }
        public string ColorCode { get; set; }
        private object _eventList;
        public object EventList
        {
            get
            {
                return _eventList == null ? null : JsonConvert.DeserializeObject(_eventList.ToString());
            }
            set
            {
                _eventList = value;
            }
        }
    }

}
