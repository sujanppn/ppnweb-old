using System;
using Newtonsoft.Json;
using System.Collections.Generic;
using System.Data;
using CodeFirstStoredProcs;
using PPN.Entities.StoredProcedures.Models.Org;
using System.ComponentModel.DataAnnotations.Schema;

namespace PPN.Entities.StoredProcedures.Models.Team
{

    public class PlayerOrganizationAndTeamGetInputModel
    {
        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? UserId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("SportsId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? SportsId { get; set; }


        [StoredProcAttributes.Name("RootUrl")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string RootUrl { get; set; }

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

    public class PlayerOrganizationAndTeamModel
    {
        private object _teamJson;
        public int? OrganizationId { get; set; }
        public string OrganizationName { get; set; }
        public int? PlayerRank { get; set; }
        public bool? UserStatusIsActive { get; set; }
        public string UserStatus { get; set; }
        public string StreetAdderss { get; set; }
        public string StreetNumber { get; set; }
        public string City { get; set; }
        public string StateName { get; set; }
        public string OrganizationLogo { get; set; }
        public object TeamJson
        {
            get { return _teamJson == null ? null : JsonConvert.DeserializeObject(_teamJson.ToString()); }
            set { _teamJson = value; }
        }
    }


    public class MyTeamsModel
    {
        public MyTeamsDetails TeamDetails { get; set; }
        public List<TeamPlayerModel> TeamPlayers { get; set; }
        public IList<OrgCoachConfigurationModel> CoachList { get; set; }
        //public List<CoachNoteModel> 

    }

    public class MyTeamsDetails
    {

        public int SeasonTeamId { get; set; }
        public string SeasonTeamName { get; set; }
        public string RosterPhoto { get; set; }
        public int SportsId { get; set; }
        public string SportsName { get; set; }
        public string Gender { get; set; }
        public int? JerseyNumber { get; set; }
        public string PlayingCategoryName { get; set; }
        public string SeasonName { get; set; }
        public string OrganizationName { get; set; }
        public int OrganizationId { get; set; }
        public string Address1 { get; set; }
        public string Address2 { get; set; }
        public string EmailAddress { get; set; }
        public string PhoneNumber { get; set; }
        public string GoverningOrganization { get; set; }
        public string League { get; set; }
        public string Website { get; set; }
       // public string Availibility { get; set; }
        public string ContractStatus { get; set; }
    }


    public class PlayerTrackerTeamModel
    {
        public List<TeamModel> Teams { get; set; }
        public List<PlayerTrackerEligibleCriteria> EligibleCriteria { get; set; }

    }

    public class TeamGroupBySeasonGetInputModel
    {
        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? UserId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("RootUrl")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string RootUrl { get; set; }

        [StoredProcAttributes.Name("AssignedTeamOnly")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? AssignedTeamOnly { get; set; }

    }

    public class TeamGroupBySeason
    {

        public int? SeasonId { get; set; }
        public string SeasonName { get; set; }

        private object _teams;
        public object Teams
        {
            get
            {
                if (_teams == null)
                    return null;
                return JsonConvert.DeserializeObject(this._teams.ToString());
            }
            set
            {
                this._teams = value;
            }
        }
    }
    public class TeamModel
    {
        public int SeasonTeamId { get; set; }
        public string SeasonTeamName { get; set; }
        public string RosterPhoto { get; set; }
        public int SportsId { get; set; }
        public string SportsName { get; set; }
        public string Gender { get; set; }
        public int OrganizationId { get; set; }
        public string OrganizationName { get; set; }
        public string SeasonName { get; set; }
        public int? PlayerRank { get; set; }
        public string RoleName { get; set; }
        public bool? HasOrganizationLicense { get; set; }
        public bool? IsLicenseActive { get; set; }
        public DateTime? LicenseExpireDate { get; set; }

        public bool? OrganizationStatus { get; set; }
        public string RosterStatus { get; set; }

        [NotMapped]
        public string RosterStatusName
        {
            get
            {
                string status = string.Empty;
                switch (RosterStatus)
                {
                    case "N":
                        status = "New";
                        break;
                    case "P":
                        status = "Pending";
                        break;
                    case "S":
                        status = "Saved";
                        break;
                    case "A":
                        status = "Approved";
                        break;
                    case "R":
                        status = "Rejected";
                        break;
                    default:
                        status = "New";
                        break;
                }
                return status;
            }
            set
            {
                this.RosterStatus = value;
            }
        }

        public Int64? GameRosterId { get; set; }
        public int? TeamScore { get; set; }
        public string OpponentTeamName { get; set; }
        public int? OpponentScore { get; set; }
        public bool? IsHomeGame { get; set; }
        public string GameTimeZone { get; set; }
        public DateTime? GameDateEventTimeZone { get; set; }
        public DateTime? GameDateUTC { get; set; }
        public int? TotalPlayers { get; set; }
    }

    public class TeamPlayerModel
    {

        public int UserId { get; set; }
        public int PlayerId { get; set; }
        public int SeasonTeamId { get; set; }
        public string UserProfileImage { get; set; }
        public string JerseyNumber { get; set; }
        public string PlayerName { get; set; }
        public string AvailState { get; set; }
        public DateTime? ExpectedReturnDate { get; set; }
        public string UnavailableNote { get; set; }
        public string PlayerPositions { get; set; }
        public string Height { get; set; }
        public object Weight { get; set; }
        public object BirthDate { get; set; }
        public int? Age { get; set; }
        public string PhoneNumber { get; set; }
        public string Email { get; set; }
        public string PPNStatus { get; set; }


        public string EditionType { get; set; }
        //public object SportsDominants { get; set; }
        private object _sportsDominants;
        public object SportsDominants
        {
            get
            {
                if (_sportsDominants == null)
                    return null;
                return JsonConvert.DeserializeObject(this._sportsDominants.ToString());
            }
            set
            {
                this._sportsDominants = value;
            }
        }


    }

}