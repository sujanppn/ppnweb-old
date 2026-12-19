using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations.Schema;
using System.Data;
using System.Text;
using CodeFirstStoredProcs;
using System.ComponentModel.DataAnnotations;

namespace PPN.Entities.StoredProcedures.Models.Org
{

    /// <summary>
    /// Get input param
    /// </summary>
    public partial class UserBasicSettingInput
    {
        

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int UserId { get; set; }

        [StoredProcAttributes.Name("SportsId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int SportsId { get; set; }


    }


    /// <summary>
    /// update input param
    /// </summary>
    public partial class UserSettingUpdateInput
    {
        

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

    }
    /// <summary>
    /// User Setting model is collection of x differenct models listed below
    /// #1 PPN Basic Settings
    /// #2 Biometric Settings
    /// </summary>

    public partial class UserSettingModel
    {

        public PPNBasicSettingsModel PlayerBasicSettings { get; set; }
        public IList<PPNBioMetricSettingsModel> BioMetricSettings { get; set; }

    }

    /// <summary>
    /// PPN Basic Settings 
    /// Daily Calories: [PPNDEV].[dbo].[UserProfile]/Daily Calorie
    /// PlayerStoreage: [PPNDEV].[dbo].[PPNEdition].[PlayerStorage]
    /// UsedSpace is the space from File location: should be later replaced with column inside DB that represent Used Space.
    /// </summary>
    public partial class PPNBasicSettingsModel {
        public int SportsID { get; set; }
        public int DailyCalorie { get; set; }
        public int PlayerStorage { get; set; }
        public int? DataStorageUsed { get; set; }
    }

    public partial class PPNBioMetricSettingsModel {
        public int BioCategoryId { get; set; }
        public string CategoryName { get; set; }
        public string SubCategoryName { get; set; }

        public bool HasTargetFlag { get; set; }
        public int? BioTargetId{ get; set; }
        public decimal? TargetMeasure { get; set; }

        public int MeasurementUnitId { get; set; }
        public string ShortName { get; set; }
    }

    public class PlayerBioSettingsEntModel_Update
    {
        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int UserId { get; set; }

        [StoredProcAttributes.Name("PlayerBioSettingXml")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string PlayerBioSettingXml { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(200)]
        public string MsgText { get; set; }
    }

    public class PlayerBioSettingsAPIModel
    {
        public int PlayerBioSettingId { get; set; }
        public int SportsId { get; set; }
        public int SubBioCategoryId { get; set; }
        public string SubCategoryName { get; set; }
        public int? ParentCategoryId { get; set; }
        public string ParentCategoryName { get; set; }
        public decimal TargetMeasure { get; set; }
        public int MeasurementUnitId { get; set; }
        public string MeasurementUnitName { get; set; }
        public bool IsActive { get; set; }
        public List<MySelectModel> MeasurementUnits { get; set; }
    }

    public class PlayerBioSettingsModel
    {
        public List<PlayerBioSettingsEntModel> PlayerBioSettings { get; set; }
        public List<BioMeasurementModel> BioMeasurementModel { get; set; }
    }

    public partial class PlayerBioSettingsEntModel
    {
        public int PlayerBioSettingId { get; set; }
        public int UserId { get; set; }
        public int SportsId { get; set; }
        public int ParentCategoryId { get; set; }
        public string ParentCategoryName { get; set; }
        public int SubBioCategoryId { get; set; }
        public string SubCategoryName { get; set; }
        public decimal TargetMeasure { get; set; }
        public int MeasurementUnitId { get; set; }
        public string MeasurementUnitName { get; set; }
        public bool IsActive { get; set; }
    }

    public class PlayerStatTypes_Update
    {
        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Size(10)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("PlayerStatTypeId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int PlayerStatTypeId { get; set; }

        [Required]
        [StoredProcAttributes.Name("SportsId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int SportsId { get; set; }

        [Required]
        [StoredProcAttributes.Name("StatTypeId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int StatTypeId { get; set; }

        [NotMapped]
        public int[] StatisticsIds { get; set; }

        [StoredProcAttributes.Name("GameStatistics")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string GameStatistics
        {
            get
            {
                return string.Join(",", this.StatisticsIds);
            }
        }

        [StoredProcAttributes.Name("IsActive")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool IsActive { get; set; }

        [StoredProcAttributes.Name("CreatedBy")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? CreatedBy { get; set; }

        [StoredProcAttributes.Name("CreatedDate")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.DateTime)]
        public DateTime? CreatedDate { get; set; }

        [StoredProcAttributes.Name("UpdatedBy")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? UpdatedBy { get; set; }

        [StoredProcAttributes.Name("UpdatedDate")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.DateTime)]
        public DateTime? UpdatedDate { get; set; }

        [StoredProcAttributes.Name("DeletedBy")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? DeletedBy { get; set; }

        [StoredProcAttributes.Name("DeletedDate")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.DateTime)]
        public DateTime? DeletedDate { get; set; }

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
        [StoredProcAttributes.Size(200)]
        public string MsgText { get; set; }
    }

    public class CheckAllowEditPlayerProfileInputModel
    {
  
        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int UserId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("AllowEditPlayerProfile")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        public bool AllowEditPlayerProfile { get; set; }

        
    }

    public class DailyActiveUsersLogInputModel
    {

        [StoredProcAttributes.Name("ActivePlayers")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int ActivePlayers { get; set; }

        [StoredProcAttributes.Name("ActiveCoaches")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int ActiveCoaches { get; set; }

        [StoredProcAttributes.Name("ActiveParents")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int ActiveParents { get; set; }

        [StoredProcAttributes.Name("ActiveUsersInDay")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int ActiveUsersInDay { get; set; }

        [StoredProcAttributes.Name("LogDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.Date)]
        public DateTime LogDate { get; set; }


    }

}
