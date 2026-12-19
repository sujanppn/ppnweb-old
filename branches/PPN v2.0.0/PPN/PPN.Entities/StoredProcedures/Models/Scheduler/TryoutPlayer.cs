using System;
using System.Data;
using CodeFirstStoredProcs;
using Newtonsoft.Json;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations.Schema;
using System.Linq;
using System.Text;
using System.Xml.Serialization;

namespace PPN.Entities.StoredProcedures.Models.Scheduler
{
    public class TryoutPlayerModel
    {
        public int TryOutId { get; set; }
        public int UserId { get; set; }
        public string FullName { get; set; }
        public int TryOutNumber { get; set; }
        public int? Age { get; set; }
        public decimal? OverallAverageEvalScore { get; set; }
        public int? GraduationYear { get; set; }
        public int? PositionId { get; set; }
        public string PositionName { get; set; }
        public string SeasonTeamName { get; set; }
        public string PlayingCategoryName { get; set; }
        public decimal? Ratings { get; set; }
        public string ContractStatusName { get; set; }
        public bool HasAttended { get; set; }
        public string UserProfileImage { get; set; }
        public string InviteStatus { get; set; }

        public string JerseyNumber { get; set; }
        public string otherPosition { get; set; }

        public int? LatestPositionId { get; set; }
        public string LatestPositionName { get; set; }

    }

    public class TryoutPlayerDetailModel : TryoutPlayerModel
    {
        public string PhoneNumber { get; set; }
        public string Email { get; set; }
        public int? OfferedPositionId { get; set; }
        public string EventTitle { get; set; }
        public int? OrganizationId { get; set; }
        public string OfferedPositionName { get; set; }
        public bool? Paid { get; set; }
        public decimal? Amount { get; set; }
        public int? ContractStatusId { get; set; }
        public string ContractType { get; set; }
        public DateTime? ContractChangedDate { get; set;}
        private object _otherPositionIds;
        public object OtherPositionIds
        {
            get
            {
                return _otherPositionIds == null ? null : JsonConvert.DeserializeObject(_otherPositionIds.ToString());
            }
            set
            {
                _otherPositionIds = value;
            }
        }
    }


    public class PlayerEvaluationDetailModel
    {
        public int PBTemplateActivityGroupId { get; set; }
        public int ActivityGroupId { get; set; }
        public string ActivityGroupName { get; set; }
        public int? Duration { get; set; }
        public int? DisplayOrder { get; set; }
        public int? ActivityCount { get; set; }
        public int? SituationCount { get; set; }
        public decimal? TotalScore { get; set; }
        public decimal? AverageScore { get; set; }

        private object _evaluationGroupJson;
        public object EvaluationGroupJson
        {
            get
            {
                return _evaluationGroupJson == null ? null : JsonConvert.DeserializeObject(_evaluationGroupJson.ToString());
            }
            set
            {
                _evaluationGroupJson = value;
            }
        }
    }

    public class TryoutPlayerNotificationModel
    {
        public int TryOutId { get; set; }
        public int UserId { get; set; }
        public string FullName { get; set; }
        public string PhoneNumber { get; set; }
        public string Email { get; set; }
        public int TryOutNumber { get; set; }
        public int? Age { get; set; }
        public int? ContractStatusId { get; set; }
        public string ContractStatusName { get; set; }
        public DateTime? ContractChangedDate { get; set; }
        public bool HasAttended { get; set; }
        public int? OfferedPositionId { get; set; }
        public string OfferedPositionName { get; set; }
        public Int64 EventMetaId { get; set; }
        public string EventTitle { get; set; }
        public int EventOwnerId { get; set; }
        public string OrganizationName { get; set; }
        public bool? Paid { get; set; }
        public decimal? Amount { get; set; }
        public DateTime StartDate { get; set; }
        public DateTime EndDate { get; set; }
        
    }
    public class PlayerEvaluationByActivityIdInputModel
    {
        [StoredProcAttributes.Name("TryoutId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int TryoutId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? RequestingUserId { get; set; }

        [StoredProcAttributes.Name("ActivityId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? ActivityId { get; set; }

        [StoredProcAttributes.Name("PBTemplateActivityid")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? PBTemplateActivityid { get; set; }

        [StoredProcAttributes.Name("RootUrl")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string RootUrl { get; set; }
        
        [StoredProcAttributes.Name("EvaluationOutput")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(-1)]
        public string EvaluationOutput { get; set; }

    }
    public partial class TryoutPlayerModelGetInput
    {
        [StoredProcAttributes.Name("EventMetaId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.BigInt)]
        public Int64 EventMetaId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("SportsId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? SportsId { get; set; }

        [StoredProcAttributes.Name("SearchText")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string SearchText { get; set; }

        [StoredProcAttributes.Name("PositionIdList")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string PositionIdList { get; set; }


        [StoredProcAttributes.Name("Field")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string Field { get; set; }

        [StoredProcAttributes.Name("Direction")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string Direction { get; set; }

        [StoredProcAttributes.Name("RootUrl")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string RootUrl { get; set; }

        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? PageNumber { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? PageSize { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool ShowAll { get; set; }

        [StoredProcAttributes.Name("AllInvitees")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool AllInvitees { get; set; }


        [StoredProcAttributes.Name("TryoutAttendOnly")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool TryoutAttendOnly { get; set; }


        [StoredProcAttributes.Name("PlayerAgeFrom")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public Int16? PlayerAgeFrom { get; set; }

        [StoredProcAttributes.Name("PlayerAgeTo")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public Int16? PlayerAgeTo { get; set; }

        [StoredProcAttributes.Name("GraduationFrom")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public Int16? GraduationFrom { get; set; }

        [StoredProcAttributes.Name("GraduationTo")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public Int16? GraduationTo { get; set; }


    }

    public class TryoutPlayerModelUpdate
    {

        [StoredProcAttributes.Name("TryoutId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int TryoutId { get; set; }

        [StoredProcAttributes.Name("TryoutNumber")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int TryoutNumber { get; set; }

        [StoredProcAttributes.Name("HasAttended")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool? HasAttended { get; set; }

        [StoredProcAttributes.Name("ContractStatusId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? ContractStatusId { get; set; }

        [StoredProcAttributes.Name("OfferedPositionId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? OfferedPositionId { get; set; }

        [StoredProcAttributes.Name("OtherPositionIds")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string OtherPositionIds { get; set; }

        [StoredProcAttributes.Name("Paid")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool? Paid { get; set; }

        [StoredProcAttributes.Name("Amount")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Decimal)]
        public decimal Amount { get; set; }

        [StoredProcAttributes.Name("ContractTypeId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int ContractTypeId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(200)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(200)]
        public string MsgText { get; set; }

        [StoredProcAttributes.Name("StatusName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(50)]
        public string StatusName { get; set; }
    }

    public class MeasurementActivityInputModel
    {
        public int TryoutId { get; set; }
        public string ActivityNote { get; set; }
        public List<ActivityGroupModel> ActivityGroup { get; set; }
        [NotMapped]
        public string ActivityMeasurementXml
        {
            get
            {
                var sb = new StringBuilder();
                sb.Append("<ActivityGroup>");
                if (ActivityGroup != null && ActivityGroup.Any())
                {
                    foreach (var item in ActivityGroup)
                    {
                        sb.Append("<ActivityEvaluation>");

                        sb.Append("<ProgramTemplateActivityId>" + item.ProgramTemplateActivityId + "</ProgramTemplateActivityId>");
                        sb.Append("<MeasuredValue>" + item.MeasuredValue + "</MeasuredValue>");
                        sb.Append("<MeasuredValue2>" + item.MeasuredValue2 + "</MeasuredValue2>");
                        sb.Append("<MeasuredValue3>" + item.MeasuredValue3 + "</MeasuredValue3>");
                        sb.Append("<HasAccuracy>" + item.HasAccuracy + "</HasAccuracy>");
                        sb.Append("<AccuracyValue>" + item.AccuracyValue + "</AccuracyValue>");
                        sb.Append("<Strikes>" + item.Strikes + "</Strikes>");
                        sb.Append("<Balls>" + item.Balls + "</Balls>");
                        sb.Append("<EvaluationPoint>" + item.EvaluationPoint + "</EvaluationPoint>");
                        sb.Append("<ActivitySets>");
                        if (item.ActivitySets != null)
                        {
                            foreach (var setItems in item.ActivitySets)
                            {
                                sb.Append("<ActivitySet>");
                                sb.Append("<PlayerActivitySetId>" + setItems.ActivitySetId + "</PlayerActivitySetId>");
                                sb.Append("<SetOrder>" + setItems.SetOrder + "</SetOrder>");
                                sb.Append("<Reps>" + setItems.Reps + "</Reps>");
                                sb.Append("<MeasuredValue>" + setItems.MeasuredValue + "</MeasuredValue>");
                                sb.Append("<MeasuredValue2>" + setItems.MeasuredValue2 + "</MeasuredValue2>");
                                sb.Append("<MeasuredValue3>" + setItems.MeasuredValue3 + "</MeasuredValue3>");
                                sb.Append("<Duration>" + setItems.Duration + "</Duration>");
                                sb.Append("</ActivitySet>");
                            }
                        }
                        sb.Append("</ActivitySets>");
                        sb.Append("</ActivityEvaluation>");
                    }

                }
                sb.Append("</ActivityGroup>");
                return sb.ToString();
            }
        }
    }

    public class ActivityGroupModel
    {
        public int ProgramTemplateActivityId { get; set; }
        public decimal? MeasuredValue { get; set; }
        public decimal? MeasuredValue2 { get; set; }
        public decimal? MeasuredValue3 { get; set; }
        public bool HasAccuracy { get; set; }
        public decimal? AccuracyValue { get; set; }
        public int? Strikes { get; set; }
        public int? Balls { get; set; }
        public int? EvaluationPoint { get; set; }
        [XmlArray("ActivitySets")]
        public List<ActivitySet> ActivitySets { get; set; }
    }

    [XmlType("ActivitySet")]
    public class ActivitySet
    {
        public int ActivitySetId { get; set; }
        public int SetOrder { get; set; }
        public decimal? MeasuredValue { get; set; }
        public decimal? MeasuredValue2 { get; set; }
        public decimal? MeasuredValue3 { get; set; }
        public int Reps { get; set; }
        public int Duration { get; set; }
    }

    public class TryoutProfessionalInfo
    {
        public int TryOutId { get; set; }
        public int TryOutNumber { get; set; }
        public int UserId { get; set; }
        public string FullName { get; set; }
        public DateTime BirthDate { get; set; }
        public int? Age { get; set; }
        public string UserProfileImage { get; set; }
        public int? HeightFeet { get; set; }
        public int? HeightInch { get; set; }
        public decimal? Weight { get; set; }
        public Int16? GraduationYear { get; set; }
        private object _sportsDominants;
        public object SportsDominants
        {
            get
            {
                return _sportsDominants == null ? null : JsonConvert.DeserializeObject(_sportsDominants.ToString());
            }
            set
            {
                _sportsDominants = value;
            }
        }
        public string SeasonTeamName { get; set; }
        public string PositionName { get; set; }

        private object _activityGroups;
        public object ActivityGroup
        {
            get
            {
                return _activityGroups == null ? null : JsonConvert.DeserializeObject(_activityGroups.ToString());
            }
            set
            {
                _activityGroups = value;
            }
        }

        public string EventTitle { get; set; }
        public string OrganizationName { get; set; }
        public bool UseScore { get; set; }
        public bool IsEvaluationComplete { get; set; }
        public DateTime? CompletedDate { get; set; }
        public DateTime DueDate { get; set; }
        public int AssignedById { get; set; }
        public string AssignedByName { get; set; }
        private object _evaluationCoaches;
        public object EvaluationCoaches
        {
            get
            {
                return _evaluationCoaches == null ? null : _evaluationCoaches.ToString().Split(',');
            }
            set
            {
                _evaluationCoaches = value;
            }
        }

        private object _otherPositions;
        public object OtherPositions
        {
            get
            {
                return _otherPositions == null ? null : _otherPositions.ToString().Split(',');
            }
            set
            {
                _otherPositions = value;
            }
        }

        public bool IsProgramSkipped { get; set; }
    }

}
