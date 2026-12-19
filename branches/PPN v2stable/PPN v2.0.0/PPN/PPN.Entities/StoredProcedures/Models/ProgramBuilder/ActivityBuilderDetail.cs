using System;
using PPN.Entities.StoredProcedures.Models.Lookup;
using System.Collections.Generic;
using System.Data;
using CodeFirstStoredProcs;
using Newtonsoft.Json;

namespace PPN.Entities.StoredProcedures.Models.ProgramBuilder
{


    //Activity Search in pb
    #region Activity Search in pb
    public class ActivitySearchPbModel : ActivityBuilderMediaModel
    {
        public int PBActivityId { get; set; }
        public string ActivityName { get; set; }
        public int SuggestedDuration { get; set; }
        public string SecurityType { get; set; }
        public string SecurityTypeFullName { get; set; }
        public decimal? Price { get; set; }
        public int? MeasurementTypeId { get; set; }
        public int? MeasurementUnitId { get; set; }
        public int? MeasurementTypeId2 { get; set; }
        public int? MeasurementUnitId2 { get; set; }
        public int? MeasurementTypeId3 { get; set; }
        public int? MeasurementUnitId3 { get; set; }
        public int? TotalSets { get; set; }
        public int? TotalReps { get; set; }
        public string Tempo { get; set; }
        public bool UseSet { get; set; }

    }

    public class ActivitySearchPbPagination : PaginationModel
    {
        public List<ActivitySearchPbModel> Activity { get; set; }
    }

    public class ActivitySearchPbInputModel
    {
        [StoredProcAttributes.Name("PBActivityId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PBActivityId { get; set; }

        [StoredProcAttributes.Name("PBActivityTypeId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PBActivityTypeId { get; set; }

        [StoredProcAttributes.Name("SearchText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string SearchText { get; set; }

        [StoredProcAttributes.Name("ActivityName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ActivityName { get; set; }

        [StoredProcAttributes.Name("Description")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Description { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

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


    #endregion



    public class ActivityBuilderMediaDetailModel
    {
        public int PBActivityId { get; set; }
        public string FileName { get; set; }
        public string FileType { get; set; }
        public string FileExtension { get; set; }
        public string MimeType { get; set; }
        public string FilePath { get; set; }
        public int FileSizeInBytes { get; set; }
        public string FileTitle { get; set; }
        public string FileUrl { get; set; }
        public bool? IsUrl { get; set; }
    }
    public class ActivityBuilderMediaModel
    {
        private object _videoPath;
        private object _imagePath;
        private object _instructionFilePath;

        public object VideoPath
        {
            get { return _videoPath == null ? null : JsonConvert.DeserializeObject(_videoPath.ToString()); }
            set { _videoPath = value; }
        }

        public object ImagePath
        {
            get { return _imagePath == null ? null : JsonConvert.DeserializeObject(_imagePath.ToString()); }
            set { _imagePath = value; }
        }

        public object InstructionFilePath
        {
            get { return _instructionFilePath == null ? null : JsonConvert.DeserializeObject(_instructionFilePath.ToString()); }
            set { _instructionFilePath = value; }
        }
    }

    public class ActivityBuilderModel : ActivityBuilderMediaModel
    {
        public int PBActivityId { get; set; }
        public string ActivityName { get; set; }
        public string ActivityTypeName { get; set; }
        public string ActivityCategoryName { get; set; }
        public string IntensityName { get; set; }
        public int? MinimumAge { get; set; }
        public int? SuggestedDuration { get; set; }
        public decimal? Price { get; set; }
        public string SecurityType { get; set; }
        public string ActivityAgeGroupsName { get; set; }
        public bool IsPublished { get; set; }
        public int? CreatedBy { get; set; }
    }

    public class ActivityLookupPagination : PaginationModel
    {
        public List<ActivityLookup> Activities { get; set; }
    }

    public class ActivityLookup
    {
        public int PBActivityId { get; set; }
        public string ActivityName { get; set; }
        public string ActivityTypeName { get; set; }
        public string ActivityCategoryName { get; set; }
        public string SecurityTypeFullName { get; set; }
    }

    public class ActivitySelectModel
    {
        public int PBActivityId { get; set; }
        public string ActivityName { get; set; }
        public int? PBActivityTypeId { get; set; }
        public string ActivityTypeLookUp { get; set; }

    }

    public class ActivitySelectPagination : PaginationModel
    {
        public List<ActivitySelectModel> Activity { get; set; }
    }

    public class ActivityBuilderPagination : PaginationModel
    {
        public List<ActivityBuilderModel> ActivityBuilderModel { get; set; }
    }

    public class ActivityBuilderDetail : ActivityBuilderModel
    {
        private object _activitySports;
        private object _activityBodyParts;
        //private object _skillLevel;
        private object _activityAgeGroups;

        public string Description { get; set; }
        public int? PBTemplateCategoryId { get; set; }
        public string PBTemplateCategoryName { get; set; }
        public int? IntensityId { get; set; }
        public int PBActivityCategoryId { get; set; }
        public int PBActivityTypeId { get; set; }
        public int? ActivitySubTypeId { get; set; }
        public int? MeasurementTypeId { get; set; }
        public string MeasurementTypeName { get; set; }
        public int? MeasurementUnitId { get; set; }
        public string MeasurementUnitName { get; set; }


        public int? MeasurementTypeId2 { get; set; }
        public string MeasurementTypeName2 { get; set; }
        public int? MeasurementUnitId2 { get; set; }
        public string MeasurementUnitName2 { get; set; }

        public int? MeasurementTypeId3 { get; set; }
        public string MeasurementTypeName3 { get; set; }
        public int? MeasurementUnitId3 { get; set; }
        public string MeasurementUnitName3 { get; set; }
        public bool UseSet { get; set; }
        public int? TotalSets { get; set; }
        public int? TotalReps { get; set; }
        public string Tempo { get; set; }
        public bool IsAccuracyRequired { get; set; }
        public bool CanMakeCopy { get; set; }
        public int? PBSkillLevelId { get; set; }
        public string PBSkillLevelName { get; set; }
        public int? OrganizationId { get; set; }
        public string SecurityTypeFullName { get; set; }
        public bool IsUsed { get; set; }
        public bool? UseinKPM { get; set; }
        public bool? AllowMultiRepsMeasurement { get; set; }
        public bool? AllowPlayertoUseinKPM { get; set; }
        public bool? IsLowestBest1 { get; set; }
        public bool? IsLowestBest2 { get; set; }
        public bool? IsLowestBest3 { get; set; }
        public bool? AllowNegativeMeasurement1 { get; set; }
        public bool? AllowNegativeMeasurement2 { get; set; }
        public bool? AllowNegativeMeasurement3 { get; set; }
        public string DefaultRankingMeasurement { get; set; }

        public object ActivitySportIds
        {
            get
            {
                if (_activitySports != null)
                {
                    return Array.ConvertAll(_activitySports.ToString().Split(','), int.Parse);
                }
                return _activitySports;
            }
            set
            {
                _activitySports = value;
            }
        }
        public string ActivitySportsName { get; set; }
        public object ActivityBodyPartIds
        {
            get
            {
                if (_activityBodyParts != null)
                {
                    return Array.ConvertAll(_activityBodyParts.ToString().Split(','), int.Parse);
                }
                return _activityBodyParts;
            }
            set
            {
                _activityBodyParts = value;
            }
        }
        public string ActivityBodyPartsName { get; set; }
        public object ActivityAgeGroupIds
        {
            get
            {
                if (_activityAgeGroups != null)
                {
                    return Array.ConvertAll(_activityAgeGroups.ToString().Split(','), int.Parse);
                }
                return _activityAgeGroups;
            }
            set
            {
                _activityAgeGroups = value;
            }
        }
        public string EquipmentName { get; set; }
        public string ActivitySubTypeName { get; set; }

        private object _equipmentId;
        public object EquipmentIds
        {
            get
            {
                if (_equipmentId != null)
                {
                    return Array.ConvertAll(_equipmentId.ToString().Split(','), int.Parse);
                }
                return _equipmentId;
            }
            set
            {
                _equipmentId = value;
            }
        }
        public string ActivityOwner { get; set; }

        public bool? UseInPlayerActivityLog { get; set; }
    }

    public class ActivityReportForPlayer
    {
        public string ActivityName { get; set; }
        public string ActivityTypeName { get; set; }
        public int TimesPerformed { get; set; }
        public int TotalReps { get; set; }
        public int AverageReps { get; set; }
        public decimal AverageMeasurement { get; set; }
        public string UnitShortName { get; set; }
    }

    public class ActivityReportForPlayerPagination : PaginationModel
    {
        public List<ActivityReportForPlayer> ActivityListReport { get; set; }
    }

    public class PlayerActivityLogAllowedModel
    {
        public int PBActivityId { get; set; }
        public string ActivityName { get; set; }
        public string MeasurementName1 { get; set; }
        public int? MeasurementUnitId { get; set; }
        public string MeasurementUnitShortName1 { get; set; }
        public string MeasurementName2 { get; set; }
        public int? MeasurementUnitId2 { get; set; }
        public string MeasurementUnitShortName2 { get; set; }
        public string MeasurementName3 { get; set; }
        public int? MeasurementUnitId3 { get; set; }
        public string MeasurementUnitShortName3 { get; set; }
        public bool? AllowNegativeMeasurement1 { get; set; }
        public bool? AllowNegativeMeasurement2 { get; set; }
        public bool? AllowNegativeMeasurement3 { get; set; }


    }
}
