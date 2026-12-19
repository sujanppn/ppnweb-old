using System.Collections.Generic;
using System.Data;
using CodeFirstStoredProcs;
using PPN.Entities.StoredProcedures.Models.Lookup;
using System;
using Newtonsoft.Json;

namespace PPN.Entities.StoredProcedures.Models.ProgramBuilder
{
    public class ProgramTemplateUpdateModel
    {
        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("PBTemplateId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PBTemplateId { get; set; }

        [StoredProcAttributes.Name("PBTemplateName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string PBTemplateName { get; set; }

        [StoredProcAttributes.Name("Description")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Description { get; set; }

        [StoredProcAttributes.Name("PBTemplateCategoryId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PBTemplateCategoryId { get; set; }

        [StoredProcAttributes.Name("ProgramTypeId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? ProgramTypeId { get; set; }

        [StoredProcAttributes.Name("PBSkillLevelId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PBSkillLevelId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("MinimumAge")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int MinimumAge { get; set; }

        [StoredProcAttributes.Name("SecurityType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string SecurityType { get; set; }

        [StoredProcAttributes.Name("Price")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal Price { get; set; }

        [StoredProcAttributes.Name("CanMakeCopy")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? CanMakeCopy { get; set; }

        [StoredProcAttributes.Name("SportsIds")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string SportsIds { get; set; }

        [StoredProcAttributes.Name("AgeGroupIds")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string AgeGroupIds { get; set; }

        [StoredProcAttributes.Name("ActivityGroupXML")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ActivityGroupXML { get; set; }

        [StoredProcAttributes.Name("Notes")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Notes { get; set; }

        [StoredProcAttributes.Name("UseScore")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool UseScore { get; set; }

        [StoredProcAttributes.Name("IsPublished")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool IsPublished { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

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
        [StoredProcAttributes.Size(100)]
        public string MsgText { get; set; }
    }
    public class ProgramTemplateSearchInputModel
    {

        [StoredProcAttributes.Name("PBTemplateId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PBTemplateId { get; set; }

        [StoredProcAttributes.Name("SearchText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string SearchText { get; set; }


        [StoredProcAttributes.Name("PBTemplateName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string PBTemplateName { get; set; }

        [StoredProcAttributes.Name("Description")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Description { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("ProgramTypeId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int ProgramTypeId { get; set; }

        [StoredProcAttributes.Name("PBSkillLevelId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PBSkillLevelId { get; set; }

        [StoredProcAttributes.Name("PBTemplateCategoryId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PBTemplateCategoryId { get; set; }


        [StoredProcAttributes.Name("MinimumAge")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int MinimumAge { get; set; }

        [StoredProcAttributes.Name("SecurityType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string SecurityType { get; set; }

        [StoredProcAttributes.Name("Price")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal Price { get; set; }

        [StoredProcAttributes.Name("CanMakeCopy")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? CanMakeCopy { get; set; }


        [StoredProcAttributes.Name("Notes")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Notes { get; set; }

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
        public int PageNumber { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PageSize { get; set; }

        [StoredProcAttributes.Name("ShowDeleted")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool ShowDeleted { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool ShowAll { get; set; }

    }

    public class ProgramTemplateLookupInputModel
    {
        [StoredProcAttributes.Name("PBTemplateId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PBTemplateId { get; set; }

        [StoredProcAttributes.Name("SearchText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string SearchText { get; set; }


        [StoredProcAttributes.Name("PBTemplateName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string PBTemplateName { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("ProgramTypeId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int ProgramTypeId { get; set; }

        [StoredProcAttributes.Name("AgeGroupId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int AgeGroupId { get; set; }

        [StoredProcAttributes.Name("MinimumAge")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int MinimumAge { get; set; }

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
        public int PageNumber { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PageSize { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool ShowAll { get; set; }

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? UserId { get; set; }
    }

    public class ProgramTemplateLookupPagination : PaginationModel
    {
        public List<ProgramTemplateLookupModel> ProgramTemplate { get; set; }
    }
    public class ProgramTemplateLookupModel
    {
        public int PBTemplateId { get; set; }
        public string PBTemplateName { get; set; }
        public string ProgramTypeName { get; set; }
        public string AgeGroupsName { get; set; }
    }
    public class ProgramTemplatePagination : PaginationModel
    {
        public List<ProgramTemplateListModel> ProgramTemplate { get; set; }
    }
    public class ProgramTemplateListModel
    {
        public int PBTemplateId { get; set; }
        public string PBTemplateName { get; set; }
        public string Description { get; set; }
        public string ProgramTypeName { get; set; }
        public string SkillLevelName { get; set; }
        public int MinimumAge { get; set; }
        public string SecurityType { get; set; }
        public string SecurityTypeFullName { get; set; }
        public decimal Price { get; set; }
        public bool? CanMakeCopy { get; set; }
        public string Notes { get; set; }
        public string PBTemplateCategoryName { get; set; }
        public bool IsPublished { get; set; }
        public string AgeGroupsName { get; set; }
        public int? CreatedBy { get; set; }
    }

    public class ProgramTemplateDetail : ProgramTemplateListModel
    {
        private object _pBTemplateSportsId;
        private object _activityGroupId;
        private object _ageGroupIds;
        //for player only
        public bool? IsProgramCompleted { get; set; }
        public DateTime? ProgramCopletedDate { get; set; }
        public bool? IsProgramSkipped { get; set; }
        //end for player only

        public int ProgramTypeId { get; set; }
        public string ProgramTypeCode { get; set; }
        public int PBSkillLevelId { get; set; }
        public int PBTemplateCategoryId { get; set; }
        public string PBTemplateCategoryName { get; set; }
        public int? OrganizationId { get; set; }
        public string PBTemplateSportsName { get; set; }
        public bool IsUsed { get; set; }
        public bool UseScore { get; set; }
        public string PBTemplateCategoryLookupName { get; set; }
        public string ActivityGroupName { get; set; }
        public object ActivityGroupIds
        {
            get
            {
                if (_activityGroupId != null && _activityGroupId != "")
                {
                    return Array.ConvertAll(_activityGroupId.ToString().Split(','), int.Parse);
                }
                return _activityGroupId;
            }
            set
            {
                _activityGroupId = value;
            }
        }

        public object SportsIds
        {
            get
            {
                if (_pBTemplateSportsId != null && _pBTemplateSportsId.ToString() != "")
                {

                    return Array.ConvertAll(_pBTemplateSportsId.ToString().Split(','), int.Parse);
                }
                return _pBTemplateSportsId;
            }
            set
            {
                _pBTemplateSportsId = value;
            }
        }
        public object AgeGroupIds
        {
            get
            {
                if (_ageGroupIds != null)
                {
                    return Array.ConvertAll(_ageGroupIds.ToString().Split(','), int.Parse);
                }
                return _ageGroupIds;
            }
            set
            {
                _ageGroupIds = value;
            }
        }

        private object _activitiesJson;

        public object ActivitiesJson
        {
            get { return _activitiesJson == null ? null : JsonConvert.DeserializeObject(_activitiesJson.ToString()); }
            set { _activitiesJson = value; }
        }

        private object _activityGroupJson;

        public object ActivityGroupJson
        {
            get { return _activityGroupJson == null ? null : JsonConvert.DeserializeObject(_activityGroupJson.ToString()); }
            set { _activityGroupJson = value; }
        }
    }

    public class ActivityReportDetail
    {
        public string ActivityName { get; set; }
        public int PBActivityId { get; set; }
        public string MeasurementType { get; set; }
        public string MeasurementType2 { get; set; }
        public string MeasurementType3 { get; set; }
        public string MeasurementUnit { get; set; }
        public string MeasurementUnit2 { get; set; }
        public string MeasurementUnit3 { get; set; }

    }

    public class PlayerActivityNote
    {
        public int TryoutId { get; set; }
        public int PbActivityTemplateId { get; set; }
        public string Note { get; set; }
        public string LastUpdatedBy { get; set; }
        public DateTime? LastUpdatedDate { get; set; }
    }

    public class PbTemplateCoachSummary
    {
        public int TryoutId { get; set; }
        public string Strength { get; set; }
        public string Weakness { get; set; }
        public string ActionPlan { get; set; }
        public string CoachNotes { get; set; }
    }
}
