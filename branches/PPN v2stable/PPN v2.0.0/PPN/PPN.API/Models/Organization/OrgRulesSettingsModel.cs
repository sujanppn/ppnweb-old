using CodeFirstStoredProcs;
using PPN.Entities.StoredProcedures.Models.Org;
using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using System.Linq;
using System.Text;
using System.Web;
using System.Xml.Serialization;

namespace PPN.API.Models.Organization
{
    public class OrgBioSettingsAPIModel
    {
        public int OrganizationId { get; set; }
        public int BioCategoryId { get; set; }
        public int MeasurementId { get; set; }
        public decimal? TargetMeasure { get; set; }
        public bool? IsActive { get; set; }
    }

    public class OrgEligibilityAPIModel
    {

        [StoredProcAttributes.Name("OrgPlayerEligibilitySettingsId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int OrgPlayerEligibilitySettingsId { get; set; }

        //[StoredProcAttributes.Name("OrganizationId")]
        //[StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        //public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("EligibilityCriteriaId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int EligibilityCriteriaId { get; set; }

        public string EligibleCriteriaName { get; set; }

        [StoredProcAttributes.Name("IsActive")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool IsActive { get; set; }
    }

    public class TrackerViewAPIModel
    {
        public int OrgPlayerTrackerViewSettingsId { get; set; }
        public int PlayerTrackerViewId { get; set; }
        public string ViewName { get; set; }
        public bool IsActive { get; set; }
    }

    public class PlayerEligibilityAPIModel
    {
        public int OrganizationId { get; set; }
        public List<OrgEligibilityAPIModel> OrgEligibilities { get; set; }
        public List<TrackerViewAPIModel> OrgTrackerViews { get; set; }
    }

    public class Eligibles
    {
        [XmlElement("Eligible")]
        public List<Eligible> Eligible { get; set; }
    }

    public class Eligible
    {
        public int EligibleId { get; set; }
        public bool IsActive { get; set; }
    }

    public class Trackers
    {
        [XmlElement("Tracker")]
        public List<Tracker> Tracker { get; set; }
    }

    public class Tracker
    {
        public int PlayerTrackerViewId { get; set; }
        public bool IsActive { get; set; }
    }

    public class TournamentSettingsAPIModel
    {
        public List<TournamentsAPIModel> TournamentsAPIModels { get; set; }
        public List<GameRosterApproval> GameRosterApprovals { get; set; }
    }

    public class TournamentsAPIModel
    {
        public TournamentsAPIModel()
        {
            this.TournamentPlayerSettingsAPIModels = new List<TournamentPlayerSettingsAPIModel>();
        }
        public int TournamentSettingsId { get; set; }
        public int OrganizationId { get; set; }
        public int PlayingCategoryId { get; set; }
        public string PlayingCategoryName { get; set; }
        public string TournamentName { get; set; }
        public int MaxRosterSize { get; set; }
        public int MinRosterSize { get; set; }
        public int MaxGameNumber { get; set; }
        public int FinalDayGameNumber { get; set; }
        public bool IsActive { get; set; }
        public List<TournamentPlayerSettingsAPIModel> TournamentPlayerSettingsAPIModels { get; set; }
    }

    public class TournamentPlayerSettingsAPIModel
    {
        //public int TournamentPlayerSettingsId { get; set; }
        //public int OrganizationId { get; set; }
        //public int SportsId { get; set; }
        public int TournamentSettingsId { get; set; }
        public int PositionId { get; set; }
        public string PositionName { get; set; }
        public string ShortName { get; set; }
        public string PositionColor { get; set; }
        public int PlayerNumber { get; set; }
        public bool IsActive { get; set; }
    }

    public class TournamentSettingsAPIModel_Update
    {
        public int? TournamentSettingsId { get; set; }
        [Required]
        public int OrganizationId { get; set; }
        [Required]
        [Display(Name = "Playing Age Level")]
        public int? PlayingCategoryId { get; set; }
        [Required(ErrorMessage = "Tournament Name Is Required.")]
        public string TournamentName { get; set; }
          
      
        public int MaxRosterSize { get; set; }
        [Required(ErrorMessage = "Minimum Roster Size is required.")]
        public int? MinRosterSize { get; set; }
        public int? MaxGameNumber { get; set; }
        public int? FinalDayGameNumber { get; set; }
        public bool IsActive { get; set; }
        [Required]
        public PlayerSetting TournamentPlayerSettingsAPIModels { get; set; }
    }

    [XmlRoot("Positions")]
    public class PlayerSetting
    {
        [XmlElement("Position")]
        public List<TournamentPlayerSettingsAPIModel_Update> PlayerSettings { get; set; }
    }

    public class TournamentPlayerSettingsAPIModel_Update
    {
        public int PositionId { get; set; }
        public int PlayerNumber { get; set; }
    }

    public class GameRosterApprovalAPIModel_Update
    {
        public int OrganizationId { get; set; }
        public List<GameRosterApproval> GameRosterApprovals { get; set; }
    }

    public class PlayingCategoryAPIModel
    {
        public bool IsApplied { get; set; }
        public List<PlayingCategoryEntModel> PlayingCategories { get; set; }
    }

    public class ApplyPlayingCategoryAPIModel
    {
        [Required]
        public int? OrganizationId { get; set; }
        [Required]
        public int? PlayingCategoryId { get; set; }
        public bool Apply { get; set; }
    }

    public class OrgNotificationSettingsAPIModel_Update
    {
        public int OrganizationId { get; set; }
        public List<NotifSettings> NotificationSettings { get; set; }
    }

    public class OrgManagementSettingsAPIModel_Update
    {
        public int OrganizationId { get; set; }
        public int? MaxTeamCoaching { get; set; }
    }

  


}