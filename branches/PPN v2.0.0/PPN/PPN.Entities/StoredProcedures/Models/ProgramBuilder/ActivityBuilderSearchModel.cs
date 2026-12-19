using System.Data;
using CodeFirstStoredProcs;

namespace PPN.Entities.StoredProcedures.Models.ProgramBuilder
{

    public class ActivityBuilderInputModel
    {
        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("PBActivityId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PBActivityId { get; set; }


        [StoredProcAttributes.Name("ActivityName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ActivityName { get; set; }

        [StoredProcAttributes.Name("Description")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Description { get; set; }

        [StoredProcAttributes.Name("PBTemplateCategoryId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PBTemplateCategoryId { get; set; }

        [StoredProcAttributes.Name("PBActivityTypeId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PBActivityTypeId { get; set; }

        [StoredProcAttributes.Name("PBActivityCategoryId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PBActivityCategoryId { get; set; }

        //[StoredProcAttributes.Name("ActivityClassificationId")]
        //[StoredProcAttributes.ParameterType(SqlDbType.Int)]
        //public int ActivityClassificationId { get; set; }

        [StoredProcAttributes.Name("ActivitySubTypeId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int ActivitySubTypeId { get; set; }

        [StoredProcAttributes.Name("IntensityId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int IntensityId { get; set; }

        [StoredProcAttributes.Name("MinimumAge")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int MinimumAge { get; set; }

        [StoredProcAttributes.Name("SuggestedDuration")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int SuggestedDuration { get; set; }

        [StoredProcAttributes.Name("MeasurementTypeId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int MeasurementTypeId { get; set; }

        [StoredProcAttributes.Name("MeasurementUnitId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int MeasurementUnitId { get; set; }

        [StoredProcAttributes.Name("MeasurementTypeId2")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int MeasurementTypeId2 { get; set; }

        [StoredProcAttributes.Name("MeasurementUnitId2")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int MeasurementUnitId2 { get; set; }

        [StoredProcAttributes.Name("MeasurementTypeId3")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int MeasurementTypeId3 { get; set; }

        [StoredProcAttributes.Name("MeasurementUnitId3")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int MeasurementUnitId3 { get; set; }

        [StoredProcAttributes.Name("UseSet")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? UseSet { get; set; }

        [StoredProcAttributes.Name("TotalSets")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? TotalSets { get; set; }
        [
        StoredProcAttributes.Name("TotalReps")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? TotalReps { get; set; }

        [StoredProcAttributes.Name("Tempo")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Tempo { get; set; }

        [StoredProcAttributes.Name("IsAccuracyRequired")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsAccuracyRequired { get; set; }

        [StoredProcAttributes.Name("SecurityType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string SecurityType { get; set; }

        [StoredProcAttributes.Name("Price")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal Price { get; set; }

        [StoredProcAttributes.Name("CanMakeCopy")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? CanMakeCopy { get; set; }

        [StoredProcAttributes.Name("Sports")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Sports { get; set; }


        //[StoredProcAttributes.Name("ActivityGroupId")]
        //[StoredProcAttributes.ParameterType(SqlDbType.Int)]
        //public int ActivityGroupId { get; set; }

        [StoredProcAttributes.Name("BodyParts")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string BodyParts { get; set; }

        [StoredProcAttributes.Name("PBSkillLevelId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PBSkillLevelId { get; set; }

        [StoredProcAttributes.Name("AgeGroups")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string AgeGroups { get; set; }

        [StoredProcAttributes.Name("Equipments")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Equipments { get; set; }

        [StoredProcAttributes.Name("ActivityFiles")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ActivityFiles { get; set; }

        //@Sports = '1,2'
        //,@BodyParts = '3,4'
        //,@SkillLevels	= '5,2'
        //,@AgeGroups	= '7,4'
        //,@Equipments = '2,5'
        //,@ActivityFiles = '<ActivityFiles>
        //                        <ActivityFile>
        //                            <ActivityFileId></ActivityFileId>
        //                            <FileName> </FileName>
        //                            <FileType> </FileType>
        //                            <FileExtension> </FileExtension>
        //                            <MimeType></MimeType>
        //                            <FilePath> </FilePath>
        //                            <FileSizeInBytes> </FileSizeInBytes>
        //                        </ActivityFile>
        //                    </ActivityFiles>'

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("IsPublished")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool IsPublished { get; set; }

        //[StoredProcAttributes.Name("IsActive")]
        //[StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        //public bool IsActive { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryID")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
        public string ReturnPrimaryID { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(100)]
        public string MsgText { get; set; }

        [StoredProcAttributes.Name("UseinKPM")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? UseinKPM { get; set; }

        [StoredProcAttributes.Name("AllowPlayertoUseinKPM")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? AllowPlayertoUseinKPM { get; set; }
        
        [StoredProcAttributes.Name("IsLowestBest1")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsLowestBest1 { get; set; }

        [StoredProcAttributes.Name("IsLowestBest2")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsLowestBest2 { get; set; }

        [StoredProcAttributes.Name("IsLowestBest3")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsLowestBest3 { get; set; }

        [StoredProcAttributes.Name("AllowNegativeMeasurement1")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? AllowNegativeMeasurement1{ get; set; }

        [StoredProcAttributes.Name("AllowNegativeMeasurement2")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? AllowNegativeMeasurement2 { get; set; }

        [StoredProcAttributes.Name("AllowNegativeMeasurement3")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? AllowNegativeMeasurement3 { get; set; }

        [StoredProcAttributes.Name("UseInPlayerActivityLog")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? UseInPlayerActivityLog { get; set; }

        [StoredProcAttributes.Name("DefaultRankingMeasurement")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? DefaultRankingMeasurement { get; set; }
        
    }


    public class KPMActivityInputModel
    {
        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("SportsId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? SportsId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? RequestingUserId { get; set; }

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
        public bool ShowAll { get; set; 	}


        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? UserId { get; set; }

    }

    public class ActivityBuilderSearchInputModel
    {

        [StoredProcAttributes.Name("PBActivityId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PBActivityId { get; set; }

        [StoredProcAttributes.Name("SearchText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string SearchText { get; set; }

        [StoredProcAttributes.Name("IsMyDrill")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsMyDrill { get; set; }

        [StoredProcAttributes.Name("ActivityName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ActivityName { get; set; }

        [StoredProcAttributes.Name("Description")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Description { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("PBTemplateCategoryId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PBTemplateCategoryId { get; set; }

        [StoredProcAttributes.Name("PBActivityTypeId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PBActivityTypeId { get; set; }

        [StoredProcAttributes.Name("PBActivityCategoryId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PBActivityCategoryId { get; set; }

        [StoredProcAttributes.Name("ActivityClassificationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int ActivityClassificationId { get; set; }

        [StoredProcAttributes.Name("ActivitySubTypeId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int ActivitySubTypeId { get; set; }

        [StoredProcAttributes.Name("PBSkillLevelId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PBSkillLevelId { get; set; }
        [StoredProcAttributes.Name("IntensityId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int IntensityId { get; set; }

        [StoredProcAttributes.Name("MinimumAge")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int MinimumAge { get; set; }

        [StoredProcAttributes.Name("SuggestedDuration")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int SuggestedDuration { get; set; }

        [StoredProcAttributes.Name("MeasurementTypeId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int MeasurementTypeId { get; set; }

        [StoredProcAttributes.Name("MeasurementUnitId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int MeasurementUnitId { get; set; }

        [StoredProcAttributes.Name("IsAccuracyRequired")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsAccuracyRequired { get; set; }

        [StoredProcAttributes.Name("SecurityType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string SecurityType { get; set; }

        [StoredProcAttributes.Name("Price")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal Price { get; set; }

        [StoredProcAttributes.Name("CanMakeCopy")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? CanMakeCopy { get; set; }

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

    public class ActivityReportFilterParam_Player
    {
        [StoredProcAttributes.Name("PBActivityId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PBActivityId { get; set; }

        [StoredProcAttributes.Name("PBActivityTypeId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PBActivityTypeId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("FromDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public System.DateTime FromDate { get; set; }

        [StoredProcAttributes.Name("ToDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public System.DateTime ToDate { get; set; }

        [StoredProcAttributes.Name("Field")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string SortField { get; set; }

        [StoredProcAttributes.Name("Dir")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string SortOrder { get; set; }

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

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(100)]
        public string MsgText { get; set; }
    }
}
