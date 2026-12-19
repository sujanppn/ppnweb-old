using CodeFirstStoredProcs;
using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Xml.Serialization;

namespace PPN.Entities.StoredProcedures.Models.Org
{
    public class OrgBioSettings
    {
        public int OrgBioSettingId { get; set; }
        public int OrganizationId { get; set; }
        public int SportsId { get; set; }
        public int PlayingCategoryId { get; set; }
        public string PlayingCategoryName { get; set; }
        public int SubBioCategoryId { get; set; }
        public string SubCategoryName { get; set; }
        public int? ParentCategoryId { get; set; }
        public string ParentCategoryName { get; set; }
        public decimal TargetMeasure { get; set; }
        public int MeasurementUnitId { get; set; }
        public string MeasurementUnitName { get; set; }
        public bool IsActive { get; set; }
    }

    public class OrgTeamSettingsModel_Update
    {
        public bool ApplyTeamSettings { get; set; }
        public List<OrgBioSettings_Update> BioSettings { get; set; }
        public List<OrgStatTypes_Update> TeamStatistics { get; set; }
    }

    public class OrgBioSettings_Update
    {
        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Size(10)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("OrgBioSettingId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int OrgBioSettingId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("SportsId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int SportsId { get; set; }

        [StoredProcAttributes.Name("PlayingCategoryId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        [Required]
        public int? PlayingCategoryId { get; set; }

        [StoredProcAttributes.Name("BioCategoryId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        [Required]
        public int? BioCategoryId { get; set; }

        [StoredProcAttributes.Name("TargetMeasure")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Decimal)]
        [StoredProcAttributes.Precision(10)]
        [StoredProcAttributes.Scale(4)]
        public decimal TargetMeasure { get; set; }

        [StoredProcAttributes.Name("MeasurementUnitId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? MeasurementUnitId { get; set; }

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

    public class OrgStatTypes_Update
    {
        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Size(10)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("OrgStatTypeId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int OrgStatTypeId { get; set; }

        [Required]
        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [Required]
        [StoredProcAttributes.Name("SportsId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int SportsId { get; set; }

        [Required]
        [StoredProcAttributes.Name("PlayingCategoryId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int PlayingCategoryId { get; set; }

        [Required]
        [StoredProcAttributes.Name("StatTypeId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int StatTypeId { get; set; }

        [StoredProcAttributes.Name("AllowToUse")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool AllowToUse { get; set; }
        [NotMapped]
        public int[] StatisticsIds { get; set; }

        [StoredProcAttributes.Name("GameStatistics")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string GameStatistics { 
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

    public class OrgTeamBioSettingsAPIModel
    {
        public int OrgBioSettingId { get; set; }
        public int OrganizationId { get; set; }
        public int SportsId { get; set; }
        public int PlayingCategoryId { get; set; }
        public string PlayingCategoryName { get; set; }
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

    public class OrgBioSettingsModel
    {
        public List<OrgBioSettings> OrgBioSettings { get; set; }
        public List<BioMeasurementModel> BioMeasurementModel { get; set; }
    }

    public class BioMeasurementModel
    {
        public int BioCategoryId { get; set; }
        public List<MySelectModel> MeasurementUnits { get; set; }
    }

    public class BioMeasurementMapDBModel
    {
        public int BioCategoryId { get; set; }
        public int MeasurementUnitId { get; set; }
        public string UnitName { get; set; }
        public string ShortName { get; set; }
    }
    public class OrgBioSettings_GetInput
    {
        [StoredProcAttributes.Name("OrgBioSettingId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int OrgBioSettingId { get; set; }

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int UserId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("SportsId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int SportsId { get; set; }

        [StoredProcAttributes.Name("PlayingCategoryId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int PlayingCategoryId { get; set; }

        [StoredProcAttributes.Name("IsActive")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool IsActive { get; set; }
    }

    public class OrgEligibilityEntModel
    {
        public int OrgPlayerEligibilitySettingsId { get; set; }
        public int EligibilityCriteriaId { get; set; }
        public string EligibleCriteriaName { get; set; }
        public bool IsActive { get; set; }
    }
    
    public class TrackerViewEntModel
    {
        public int OrgPlayerTrackerViewSettingsId { get; set; }
        public int PlayerTrackerViewId { get; set; }
        public string ViewName { get; set; }
        public bool IsActive { get; set; }
    }

    public class OrgEligibilityEntModel_Update
    {
        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("EligibleXml")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string EligibleXml { get; set; }

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? UserId { get; set; }

        [StoredProcAttributes.Name("CreatedDate")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.DateTime)]
        public DateTime? CreatedDate { get; set; }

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

    public class OrgTrackerViewEntModel_Update
    {
        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("TrackerViewXml ")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string TrackerViewXml { get; set; }

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? UserId { get; set; }

        [StoredProcAttributes.Name("CreatedDate")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.DateTime)]
        public DateTime? CreatedDate { get; set; }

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

    public class TournamentSettingsEntModel
    {
        public int TournamentSettingsId { get; set; }
        public int PlayingCategoryId { get; set; }
        public string PlayingCategoryName { get; set; }
        public string TournamentName { get; set; }
        public int MaxRosterSize { get; set; }
        public int MinRosterSize { get; set; }
        public int MaxGameNumber { get; set; }
        public int FinalDayGameNumber { get; set; }
        public bool IsActive { get; set; }
    }

    public class TournamentPlayerSettingsEntModel
    {
        public int TournamentSettingsId { get; set; }
        public int PositionId { get; set; }
        public string PositionName { get; set; }
        public string ShortName { get; set; }
        public string PositionColor { get; set; }
        public int PlayerNumber { get; set; }
        public bool IsActive { get; set; }
    }

    public class TournamentComboSettingsEntModel
    {
        public IEnumerable<TournamentSettingsEntModel> TournamentSettingsEntModels { get; set; }
        public IEnumerable<TournamentPlayerSettingsEntModel> TournamentPlayerSettingsEntModels { get; set; }
    }

    public class TournamentComboSettingsEntModel_Update
    {
        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("TournamentSettingsId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int TournamentSettingsId { get; set; }

        [StoredProcAttributes.Name("PlayingCategoryId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int PlayingCategoryId { get; set; }

        [StoredProcAttributes.Name("TournamentName")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string TournamentName { get; set; }

        [StoredProcAttributes.Name("MaxRosterSize")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int MaxRosterSize { get; set; }

        [StoredProcAttributes.Name("MinRosterSize")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int MinRosterSize { get; set; }

        [StoredProcAttributes.Name("MaxGameNumber")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int MaxGameNumber { get; set; }

        [StoredProcAttributes.Name("FinalDayGameNumber")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int FinalDayGameNumber { get; set; }

        [StoredProcAttributes.Name("IsActive")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool IsActive { get; set; }
        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("PositionXML")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string PositionXML { get; set; }

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? UserId { get; set; }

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
    

    public class GameRosterApprovalEntModel_Update
    {
        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int UserId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("ApprovalXml")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ApprovalXml { get; set; }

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

    public class GameRosterApproval
    {
        public int ApprovalId { get; set; }
        public int UserRoleId { get; set; }
        [XmlIgnore]
        public string DisplayName { get; set; }
        public bool CanApproveFlag { get; set; }
    }

    public class NotifSettings
    {
        public int NotificationSettingsId { get; set; }
        public int OrgNotificationSettingsId { get; set; }
        [XmlIgnore]
        public string NotificationSettingsName { get; set; }
        public bool IsActive { get; set; }
    }

    public class NotifSettingsEntModel_Update
    {
        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int UserId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("SettingXml")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string SettingXml { get; set; }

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

    public class OrgSponsorEntModel
    {
        public int OrgSponsorId { get; set; }
        public int OrganizationId { get; set; }
        public int SeasonTeamId { get; set; }
        public string SeasonTeamName { get; set; }
        public string SponsorName { get; set; }
        public string PhoneNumber { get; set; }
        public string Email { get; set; }
        public string Address { get; set; }
        public string ContactPerson { get; set; }
        public decimal FundAmount { get; set; }
        public bool IsActive { get; set; }
    }

    public class OrgManagementSettingsEntModel
    {
        public int? MaxTeamCoaching { get; set; }
    }

    public class OrgManagementSettingsEntModel_Update
    {
        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int UserId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("MaxTeamCoaching")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? MaxTeamCoaching { get; set; }

        [StoredProcAttributes.Name("UpdatedDate")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.DateTime)]
        public DateTime? UpdatedDate { get; set; }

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
}
