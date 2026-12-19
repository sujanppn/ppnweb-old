using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using System.Data;
using System.Security.AccessControl;
using System.Text;
using CodeFirstStoredProcs;
using Newtonsoft.Json;
using PPN.Entities.StoredProcedures.Models.Lookup;

namespace PPN.Entities.StoredProcedures.Models.Org
{

    /// <summary>
    /// Get input param
    /// </summary>
    public partial class OrgSeasonTeamGetInput
    {
        [StoredProcAttributes.Name("SeasonTeamId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int SeasonTeamId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        //[StoredProcAttributes.Name("SeasonYear")]
        //[StoredProcAttributes.ParameterType(SqlDbType.SmallInt)]
        //public Int16 SeasonYear { get; set; }

        [StoredProcAttributes.Name("SeasonId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int SeasonId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PageNumber { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PageSize { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int ShowAll { get; set; }

        [StoredProcAttributes.Name("RootUrl")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string RootUrl { get; set; }


        [StoredProcAttributes.Name("Field")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Field { get; set; }

        [StoredProcAttributes.Name("Direction")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Direction { get; set; }



    }


    public class OrgLeagueStandingsGetInput
    {
        [StoredProcAttributes.Name("SeasonTeamId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int SeasonTeamId { get; set; }

        //[StoredProcAttributes.Name("RequestingUserId")]
        //[StoredProcAttributes.ParameterType(SqlDbType.Int)]
        //public int RequestingUserId { get; set; }

        //[StoredProcAttributes.Name("SeasonYear")]
        //[StoredProcAttributes.ParameterType(SqlDbType.SmallInt)]
        //public Int16 SeasonYear { get; set; }

        [StoredProcAttributes.Name("SeasonId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int SeasonId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PageNumber { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PageSize { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int ShowAll { get; set; }

        [StoredProcAttributes.Name("RootUrl")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string RootUrl { get; set; }


        [StoredProcAttributes.Name("Field")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Field { get; set; }

        [StoredProcAttributes.Name("Direction")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Direction { get; set; }
    }

    public class LeagueSeasonTeamsGameScoresGetInput
    {
        [StoredProcAttributes.Name("SeasonTeamId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int SeasonTeamId { get; set; }

        //[StoredProcAttributes.Name("RequestingUserId")]
        //[StoredProcAttributes.ParameterType(SqlDbType.Int)]
        //public int RequestingUserId { get; set; }

        //[StoredProcAttributes.Name("SeasonYear")]
        //[StoredProcAttributes.ParameterType(SqlDbType.SmallInt)]
        //public Int16 SeasonYear { get; set; }

        [StoredProcAttributes.Name("SeasonId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int SeasonId { get; set; }

        //[StoredProcAttributes.Name("OrganizationId")]
        //[StoredProcAttributes.ParameterType(SqlDbType.Int)]
        //public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PageNumber { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PageSize { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int ShowAll { get; set; }

        //[StoredProcAttributes.Name("RootUrl")]
        //[StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        //public string RootUrl { get; set; }

        [StoredProcAttributes.Name("FromDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? FromDate { get; set; }

        [StoredProcAttributes.Name("ToDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? ToDate { get; set; }

        [StoredProcAttributes.Name("Field")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Field { get; set; }

        [StoredProcAttributes.Name("TimeZoneIdentifier")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string TimeZoneIdentifier { get; set; }

        //[StoredProcAttributes.Name("Direction")]
        //[StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        //public string Direction { get; set; }
    }

    /// <summary>
    /// update input param
    /// </summary>
    public partial class OrgSeasonTeamUpdateInput
    {
        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("SeasonTeamId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int SeasonTeamId { get; set; }

        //[StoredProcAttributes.Name("SeasonYear")]
        //[StoredProcAttributes.ParameterType(SqlDbType.Int)]
        //public int SeasonYear { get; set; }


        [StoredProcAttributes.Name("SeasonTeamName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string SeasonTeamName { get; set; }


        [StoredProcAttributes.Name("SeasonId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int SeasonId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrganizationId { get; set; }


        [StoredProcAttributes.Name("SportsId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int SportsId { get; set; }

        [StoredProcAttributes.Name("PlayingCategoryId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PlayingCategoryId { get; set; }

        [StoredProcAttributes.Name("TeamTypeId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int TeamTypeId { get; set; }


        [StoredProcAttributes.Name("DivisionId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int DivisionId { get; set; }

        [StoredProcAttributes.Name("GoverningId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? GoverningId { get; set; }


        [StoredProcAttributes.Name("Gender")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Gender { get; set; }

        [StoredProcAttributes.Name("SponsorListXML")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string SponsorListXML { get; set; }


        [StoredProcAttributes.Name("CoachId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? CoachId { get; set; }

        [StoredProcAttributes.Name("League")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string League { get; set; }


        [StoredProcAttributes.Name("TeamColor")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string TeamColor { get; set; }

        [StoredProcAttributes.Name("AllowCreateRoster")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool AllowCreateRoster { get; set; }

        [StoredProcAttributes.Name("RosterCreateDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.Date)]
        public DateTime? RosterCreateDate { get; set; }

        [StoredProcAttributes.Name("RosterPhoto")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string RosterPhoto { get; set; }

        [StoredProcAttributes.Name("AllowToUseStat")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? AllowToUseStat { get; set; }

        [StoredProcAttributes.Name("IsActive")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsActive { get; set; }

        //[StoredProcAttributes.Name("DefaultFormation")]
        //[StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        //public string DefaultFormation { get; set; }


        [StoredProcAttributes.Name("CreatedBy")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? CreatedBy { get; set; }

        [StoredProcAttributes.Name("CreatedDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? CreatedDate { get; set; }

        [StoredProcAttributes.Name("UpdatedBy")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? UpdatedBy { get; set; }

        [StoredProcAttributes.Name("UpdatedDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? UpdatedDate { get; set; }

        [StoredProcAttributes.Name("DeletedBy")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? DeletedBy { get; set; }

        [StoredProcAttributes.Name("DeletedDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? DeletedDate { get; set; }

        [StoredProcAttributes.Name("ReplicateNo")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int ReplicateNo { get; set; }


        //[StoredProcAttributes.Name("CutoffMonth")]
        //[StoredProcAttributes.ParameterType(SqlDbType.Int)]
        //public int? CutoffMonth { get; set; }

        //[StoredProcAttributes.Name("CutoffDay")]
        //[StoredProcAttributes.ParameterType(SqlDbType.Int)]
        //public int? CutoffDay { get; set; }


        [StoredProcAttributes.Name("CutoffDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? CutoffDate { get; set; }
        

        [StoredProcAttributes.Name("ReturnPrimaryList")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(200)]
        public string ReturnPrimaryList { get; set; }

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
    public partial class OrgSeasonTeamUpdateInputOld
    {
        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("SeasonTeamId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int SeasonTeamId { get; set; }

        [StoredProcAttributes.Name("SeasonYear")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int SeasonYear { get; set; }

        [StoredProcAttributes.Name("SeasonId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int SeasonId { get; set; }

        //[StoredProcAttributes.Name("OrgTeamId")]
        //[StoredProcAttributes.ParameterType(SqlDbType.Int)]
        //public int OrgTeamId { get; set; }

        //[StoredProcAttributes.Name("TeamName")]
        //[StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        //public string TeamName { get; set; }

        //[StoredProcAttributes.Name("SeasonTeamName")]
        //[StoredProcAttributes.ParameterType(SqlDbType.VarChar)]

        public string SeasonTeamName { get; set; }

        [StoredProcAttributes.Name("TeamMail")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string TeamMail { get; set; }

        [StoredProcAttributes.Name("TeamPhone")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string TeamPhone { get; set; }

        [StoredProcAttributes.Name("TeamColor")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string TeamColor { get; set; }

        [StoredProcAttributes.Name("AllowCreateRoster")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool AllowCreateRoster { get; set; }

        [StoredProcAttributes.Name("RosterCreateDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.Date)]
        public DateTime? RosterCreateDate { get; set; }

        [StoredProcAttributes.Name("RosterPhoto")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string RosterPhoto { get; set; }

        [StoredProcAttributes.Name("IsActive")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool IsActive { get; set; }

        [StoredProcAttributes.Name("CreatedBy")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int CreatedBy { get; set; }

        [StoredProcAttributes.Name("CreatedDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? CreatedDate { get; set; }

        [StoredProcAttributes.Name("UpdatedBy")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int UpdatedBy { get; set; }

        [StoredProcAttributes.Name("UpdatedDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? UpdatedDate { get; set; }

        [StoredProcAttributes.Name("DeletedBy")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int DeletedBy { get; set; }

        [StoredProcAttributes.Name("DeletedDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? DeletedDate { get; set; }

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
    public class OrgSeasonTeamModelPagination
    {
        public IList<OrgSeasonTeamModel> SeasonTeamList { get; set; }
        public Pagination Pagination { get; set; }
        public TeamLicenseTeamDetails TeamLicenseTeamDetails { get; set; }
    }

    public class OrgLeagueStandingsTeamModelPagination
    {
        public IList<OrgLeagueStandingsTeamModel> SeasonTeamStandingsList { get; set; }
        public Pagination Pagination { get; set; }
    }

    public class LeagueSeasonTeamGameScoresPagination
    {
        public IList<SeasonTeamGameScoresDetailsModel> SeasonTeamGameScoresDetails { get; set; }
        public Pagination Pagination { get; set; }
    }

    public class SeasonTeamGameScoresDetailsModel
    {
        public string EventTitle { get; set; }
        public DateTime EventDate { get; set; }

        public int HomeTeamScore { get; set; }
        public int AwayTeamScore { get; set; }

        public int HomeTeamId { get; set; }
        public int AwayTeamId { get; set; }

        public string HomeTeamName{ get; set; }
        public string AwayTeamName { get; set; }

        public DateTime StartDate { get; set; }
        public DateTime EndDate { get; set; }
        public string Location { get; set; }
    }


    public class SeasonTeamInfo
    {
        public int OrganizationId { get; set; }
        public string OrganizationName { get; set; }
        public string SeasonTeamName { get; set; }
        public string PlayingCategoryName { get; set; }
        public int UpdatedBy { get; set; }
    }

    public class SeasonTeamUniformInfo
    {
        public List<SeasonTeamUniformDetails> seasonTeamUniformDetails;
        public List<UniformNameInfo> uniformNameInfo;
        public TotalUniform totalUniform;
    }

    public class SeasonTeamUniformDetails
    {
        public int ID { get; set; }
        
        public int UserId { get; set; }
        public string FullName { get; set; }
        public string PreferredJerseyNumber { get; set; }
        private object _uniformInfo;
        public object UniformInfo
        {
            get { return _uniformInfo == null ? null : JsonConvert.DeserializeObject(_uniformInfo.ToString()); }
            set { _uniformInfo = value; }
        }

    }

    public class UniformNameInfo
    {
        public string UniformName { get; set; }
    }

    public class TotalUniform
    {
        public int TotalUniformTypes { get; set; }
    }

    /// <summary>
    /// get return param
    /// </summary>
    public partial class OrgSeasonTeamModel
    {
        public int SeasonTeamId { get; set; }
        // public Int16 SeasonYear { get; set; }
        public DateTime SeasonStart { get; set; }
        public DateTime SeasonEnd { get; set; }
        public int SeasonId { get; set; }
        public string SeasonName { get; set; }
        public string TeamColor { get; set; }
        public int OrganizationId { get; set; }
        public int SportsId { get; set; }
        public int PlayingCategoryId { get; set; }
        public string PlayingCategoryName { get; set; }
        public int? CoachId { get; set; }
        public int? UserId { get; set; }
        public string TeamPhone { get; set; }
        public string TeamMail { get; set; }
        public int TeamTypeId { get; set; }
        public string TeamTypeName { get; set; }
        public string Gender { get; set; }
        public string TeamCode { get; set; }
        public bool? AllowCreateRoster { get; set; }
        public DateTime? RosterCreateDate { get; set; }
        public string RosterPhoto { get; set; }
        public bool AllowToUseStat { get; set; }
        public bool IsActive { get; set; }
        public string SeasonTeamName { get; set; }
        public int PlayerCount { get; set; }
        public string RosterStatus { get; set; }
        public string RosterStatusShortName { get; set; }
        public List<int> SponsorList { get; set; }
        public string League { get; set; }
        public string CoachName { get; set; }
        public string CoachEmail { get; set; }
        public string GoverningOrganization { get; set; }
        public string UpdatedBy { get; set; }
        public DateTime? UpdatedDate { get; set; }
        public int? MinRosterSize { get; set; }
        public int? MaxRosterSize { get; set; }
        public int CanEdit { get; set; }
        public int UptoAge { get; set; }
        public string RoleName { get; set; }
        public string CategoryType { get; set; }

        public string DefaultFormation { get; set; }

      //  public int? CutoffDay { get; set; }
      //  public int? CutoffMonth { get; set; }

        public DateTime? CutoffDate { get; set; }

        [NotMapped]
        public string SponsorListXML
        {
            get
            {
                var sb = new StringBuilder();
                sb.Append("<Sponsors>");

                if (SponsorList != null && SponsorList.Count > 0)
                {
                    foreach (var item in this.SponsorList)
                    {
                        sb.Append("<Sponsor>" + item + "</Sponsor>");
                    }
                }
                sb.Append("</Sponsors>");
                return sb.ToString();
            }
        }
        private object _seasonSponsorJSON;
        public object SeasonSponsorJSON
        {
            get
            {
                if (_seasonSponsorJSON == null)
                    return null;
                return JsonConvert.DeserializeObject(this._seasonSponsorJSON.ToString());
            }
            set
            {
                this._seasonSponsorJSON = value;
            }
        }
    }

    public partial class OrgLeagueStandingsTeamModel
    {
        public int SeasonTeamId { get; set; }
        // public Int16 SeasonYear { get; set; }
        public DateTime SeasonStart { get; set; }
        public DateTime SeasonEnd { get; set; }
        public int SeasonId { get; set; }
        public string SeasonName { get; set; }
        public string TeamColor { get; set; }
        public int OrganizationId { get; set; }
        public int SportsId { get; set; }
        public int PlayingCategoryId { get; set; }
        public string PlayingCategoryName { get; set; }
        public int? CoachId { get; set; }
        public int? UserId { get; set; }
        public string TeamPhone { get; set; }
        public string TeamMail { get; set; }
        public int TeamTypeId { get; set; }
        public string TeamTypeName { get; set; }
        public string Gender { get; set; }
        public string TeamCode { get; set; }
        public bool? AllowCreateRoster { get; set; }
        public DateTime? RosterCreateDate { get; set; }
        public string RosterPhoto { get; set; }
        public bool AllowToUseStat { get; set; }
        public bool IsActive { get; set; }
        public string SeasonTeamName { get; set; }
        public int PlayerCount { get; set; }
        public string RosterStatus { get; set; }
        public string RosterStatusShortName { get; set; }
        public List<int> SponsorList { get; set; }
        public string League { get; set; }
        public string CoachName { get; set; }
        public string CoachEmail { get; set; }
        public string GoverningOrganization { get; set; }
        public string UpdatedBy { get; set; }
        public DateTime? UpdatedDate { get; set; }
        public int? MinRosterSize { get; set; }
        public int? MaxRosterSize { get; set; }
        public int CanEdit { get; set; }
        public int UptoAge { get; set; }
        public string RoleName { get; set; }
        public string CategoryType { get; set; }
        public int Win { get; set; }
        public int Lose { get; set; }
        public int Tie { get; set; }
        public int RunsFor { get; set; }
        public int RunsAgainst { get; set; }
        public int GamesPlayed { get; set; }
        public int GamesBack { get; set; }
        public decimal WinPercentage { get; set; }

        public string DefaultFormation { get; set; }

        //  public int? CutoffDay { get; set; }
        //  public int? CutoffMonth { get; set; }

        public DateTime? CutoffDate { get; set; }

        [NotMapped]
        public string SponsorListXML
        {
            get
            {
                var sb = new StringBuilder();
                sb.Append("<Sponsors>");

                if (SponsorList != null && SponsorList.Count > 0)
                {
                    foreach (var item in this.SponsorList)
                    {
                        sb.Append("<Sponsor>" + item + "</Sponsor>");
                    }
                }
                sb.Append("</Sponsors>");
                return sb.ToString();
            }
        }
        private object _seasonSponsorJSON;
        public object SeasonSponsorJSON
        {
            get
            {
                if (_seasonSponsorJSON == null)
                    return null;
                return JsonConvert.DeserializeObject(this._seasonSponsorJSON.ToString());
            }
            set
            {
                this._seasonSponsorJSON = value;
            }
        }
    }

    public class TeamLicenseTeamDetails
    {
        public int? TotalTeamsLimit { get; set; }
        public int? RemainingTeamsQuota { get; set; }
    }

    public class OrgSeasonTeamCopyInputModel
    {
        [StoredProcAttributes.Name("SeasonTeamXML")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string SeasonTeamXML { get; set; }

        [StoredProcAttributes.Name("SeasonId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int SeasonId { get; set; }

        [StoredProcAttributes.Name("CopyTeamMembers")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? CopyTeamMembers { get; set; }

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int UserId { get; set; }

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

        [StoredProcAttributes.Name("SeasonTeamList")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(8000)]
        public string SeasonTeamList { get; set; }
    }



    /// <summary>
    /// input param for bulk update
    /// </summary>
    public partial class OrgSeasonTeamBulkAdd
    {

        [StoredProcAttributes.Name("SeasonTeamXml")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string SeasonTeamXml
        {
            get
            {
                var sb = new StringBuilder();
                sb.Append("<teams>");
                foreach (var item in this.Teams)
                {
                    sb.Append("<team>" + item + "</team>");
                }
                sb.Append("</teams>");
                return sb.ToString();
            }
        }

        [Required]
        [Display(Name = "Season Team Name")]
        [StoredProcAttributes.Name("SeasonTeamName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string SeasonTeamName { get; set; }
        [NotMapped]
        //  [StoredProcAttributes]
        public List<int> Teams { get; set; }

        [StoredProcAttributes.Name("SeasonYear")]
        [StoredProcAttributes.ParameterType(SqlDbType.SmallInt)]
        public Int16 SeasonYear { get; set; }

        [StoredProcAttributes.Name("SeasonId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int SeasonId { get; set; }

        [StoredProcAttributes.Name("AllowCreateRoster")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? AllowCreateRoster { get; set; }

        [StoredProcAttributes.Name("IsActive")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsActive { get; set; }
        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? UserId { get; set; }

        [StoredProcAttributes.Name("CreatedBy")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? CreatedBy { get; set; }

        [StoredProcAttributes.Name("CreatedDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? CreatedDate { get; set; }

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


    #region "Season Team Configuration"

    /// <summary>
    /// Season Team Configuration Input params
    /// </summary>
    public partial class OrgSeasonTeamConfiguration_Input
    {

        [StoredProcAttributes.Name("SeasonTeamId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int SeasonTeamId { get; set; }
    }

    /// <summary>
    /// Organization Season Team Configuration Model
    /// </summary>
    public partial class OrgSeasonTeamConfigurationModel
    {
        public ReturnMessageModel MessageModel { get; set; }
        public OrgSeasonTeamModel OrgSeasonTeam { get; set; }
        public IList<OrgCoachConfigurationModel> OrgCoachConfigList { get; set; }
        public IList<OrgRosterPositionModel> OrgRosterPositionList { get; set; }    //GET SEASON ROSTER POSITION DETAILS
        public IList<OrgSeasonRosterPlayerModel> OrgSeasonRosterPlayerList { get; set; }  //SEASON ROSTER DETAILS
        public IList<OrgPlayerConfigurationModel> OrgPlayerConfigList { get; set; }
        public IList<SportWisePositionModel> OrgSportWisePositionList { get; set; }  //  GET SPORTS WISE POSITION
        public IList<LineUpCardModel> LineUpCardList { get; set; } // GET Line Up Cart List By Season Team 
    }

    public partial class LineUpCardModel
    {
        public int LineUpCardId { get; set; }
        public int PlayerId { get; set; }
        public int LineUpNumber { get; set; }
        public string UserFullName { get; set; }
        public string UserProfileImage { get; set; }
        public int DesignatedHitterId { get; set; }
        public bool IsDesignatedHitter { get; set; }
        public bool IsSubstitute { get; set; }
        public string JerseyNumber { get; set; }
        public string DisplayName { get; set; }
        public string GraduationYear { get; set; }
        public string PositionNumber { get; set; }
        public int PositionId { get; set; }
        public string PositionName { get; set; }
        public string PlayerPosition { get; set; }
        public string PlayerHitterType { get; set; }
        public int? PositionSerialNo { get; set; }
        public int UserId { get; set; }

        private object dominantJSON;
        public object DominantJSON
        {
            get
            {
                if (dominantJSON == null)
                    return null;
                return JsonConvert.DeserializeObject(this.dominantJSON.ToString());
            }
            set
            {
                this.dominantJSON = value;
            }
        }

    }

    public partial class SportWisePositionModel
    {
        public int RowNumber { get; set; }
        //PositionId, PositionName,PositionColor,PositionIcon,ShortName
        public int PositionId { get; set; }
        public string PositionName { get; set; }
        public string PositionColor { get; set; }
        public string PositionIcon { get; set; }
        public string ShortName { get; set; }
        public string PositionNumber { get; set; }
    }

    public class OrgRosterPositionModel
    {
        public int RowNumber { get; set; }
        public int TeamPlayerPositionId { get; set; }
        public int PlayerId { get; set; }
        public int UserId { get; set; }
        public string UserFullName { get; set; }
        public string DisplayName { get; set; }
        public string GraduationYear { get; set; }
        public string JerseyNumber { get; set; }
        public string UserProfileImage { get; set; }
        public int PositionId { get; set; }
        public string PositionName { get; set; }
        public int PositionPriority { get; set; }
        public string PositionColor { get; set; }
        public string ShortName { get; set; }
        public string PlayerPosition { get; set; }
        //   public int? PositionSerialNo { get; set; }
        public string PlayerHitterType { get; set; }
        public int? PlayerAge { get; set; }
        public string Dob { get; set; }


        //private object rosterPosition;
        //public object RosterPosition
        //{
        //    get
        //    {
        //        if (rosterPosition == null)
        //            return null;
        //        return JsonConvert.DeserializeObject(this.rosterPosition.ToString());
        //    }
        //    set
        //    {
        //        this.rosterPosition = value;
        //    }
        //}

        private object dominantJSON;
        public object DominantJSON
        {
            get
            {
                if (dominantJSON == null)
                    return null;
                return JsonConvert.DeserializeObject(this.dominantJSON.ToString());
            }
            set
            {
                this.dominantJSON = value;
            }
        }
    }


    public class BaseGameRosterPlayers
    {
        public int PlayerId { get; set; }
        public int UserId { get; set; }
        public string UserFullName { get; set; }
        public string DisplayName { get; set; }
        public string JerseyNumber { get; set; }
        public string UserProfileImage { get; set; }

        private object dominantJSON;
        public object DominantJSON
        {
            get
            {
                if (dominantJSON == null)
                    return null;
                return JsonConvert.DeserializeObject(this.dominantJSON.ToString());
            }
            set
            {
                this.dominantJSON = value;
            }
        }
    }

    public class OrgGameRosterPlayersWithMultiPositions : BaseGameRosterPlayers
    {
        public string ShortNames { get; set; }
        public string PositionNames { get; set; }
    }

    public class OrgGameRosterPositionModel : BaseGameRosterPlayers
    {
        public int RowNumber { get; set; }
        public int GamePlayerPositionId { get; set; }
        public int PlayerId { get; set; }
        public int UserId { get; set; }
        public string UserFullName { get; set; }
        public string DisplayName { get; set; }
        public string GraduationYear { get; set; }
        public string JerseyNumber { get; set; }
        public string UserProfileImage { get; set; }
        public int PositionId { get; set; }
        public string PositionName { get; set; }
        public int PositionPriority { get; set; }
        public string PositionColor { get; set; }
        public string ShortName { get; set; }
        public string PlayerPosition { get; set; }
        public int? PositionSerialNo { get; set; }
        public string PlayerHitterType { get; set; }


        private object rosterPosition;
        public object RosterPosition
        {
            get
            {
                if (rosterPosition == null)
                    return null;
                return JsonConvert.DeserializeObject(this.rosterPosition.ToString());
            }
            set
            {
                this.rosterPosition = value;
            }
        }
    }

    public class OrgSeasonRosterPlayerModel
    {
        public int RowNumber { get; set; }
        public int TeamRosterId { get; set; }
        public int PlayerId { get; set; }
        public string UserFullName { get; set; }
        public string UserProfileImage { get; set; }
        public string PlayerPosition { get; set; }
        public string PlayerHitterType { get; set; }
        public string DisplayName { get; set; }
        public string GraduationYear { get; set; }
        public string JerseyNumber { get; set; }
        public string Height { get; set; }
        public string Weight { get; set; }
        public string PlayerPhone { get; set; }
        public string PlayerEmail { get; set; }
        public decimal? GPA { get; set; }
        public decimal? SATScore { get; set; }
        public decimal? ACTScore { get; set; }
        public string School { get; set; }
        public int? PlayerAge { get; set; }
        public string Dob { get; set; }

        private object _dominantJson;
        public object DominantJSON
        {
            get
            {
                if (_dominantJson == null)
                    return null;
                return JsonConvert.DeserializeObject(this._dominantJson.ToString());
            }
            set
            {
                this._dominantJson = value;
            }
        }
    }

    public class OrgGameRosterPlayerModel
    {
        public int RowNumber { get; set; }
        public int GameRosterPlayerId { get; set; }
        public int PlayerId { get; set; }
        public string UserFullName { get; set; }
        public string UserProfileImage { get; set; }
        public string PlayerPosition { get; set; }
        public string PlayerHitterType { get; set; }
        public string DisplayName { get; set; }
        public string GraduationYear { get; set; }
        public string JerseyNumber { get; set; }
        public string Height { get; set; }
        public string Weight { get; set; }
        public string PlayerPhone { get; set; }
        public string PlayerEmail { get; set; }
        public decimal? GPA { get; set; }
        public decimal? SATScore { get; set; }
        public decimal? ACTScore { get; set; }
        public string School { get; set; }

        private object dominantJSON;
        public object DominantJSON
        {
            get
            {
                if (dominantJSON == null)
                    return null;
                return JsonConvert.DeserializeObject(this.dominantJSON.ToString());
            }
            set
            {
                this.dominantJSON = value;
            }
        }
    }

    public partial class OrgPlayerConfigurationModel
    {
        public int RowNumber { get; set; }
        public int PlayerId { get; set; }
        //  public int UserId { get; set; }
        public string UserFullName { get; set; }
        public string DisplayName { get; set; }
        //  public string UserName { get; set; }
        public string UserProfileImage { get; set; }
        public string LastPosition { get; set; }
        public int LastSeasonTeamId { get; set; }
        public string LastSeasonTeamName { get; set; }
        public string PlayerPosition { get; set; }
        public string PlayerHitterType { get; set; }
        public string JerseyNumber { get; set; }
        public int? PlayerAge { get; set; }
        public string Dob { get; set; }
        // public int OrganizationId { get; set; }
        //  public int SportsId { get; set; }
        public string AvailableState { get; set; }

        private object dominantJSON;
        public object DominantJSON
        {
            get
            {
                if (dominantJSON == null)
                    return null;
                return JsonConvert.DeserializeObject(this.dominantJSON.ToString());
            }
            set
            {
                this.dominantJSON = value;
            }
        }
    }

    public class OrgCoachConfigurationModel
    {
        public int TeamCoachId { get; set; }
        public int SeasonTeamId { get; set; }
        public int CoachId { get; set; }
        public string FullName { get; set; }
        public int UserId { get; set; }
        public string CoachTitle { get; set; }
        public string Speciality { get; set; }
        public int ReportTo { get; set; }
        public string ReportTo_FullName { get; set; }
        public string CoachType { get; set; }
        public string UserEmail { get; set; }
        public string PhoneNumber { get; set; }
        public string UserProfileImage { get; set; }
        public string JerseyNumber { get; set; }
        public string CoachTitleFull { get; set; }
        public string AvailState { get; set; }
        public DateTime? ExpectedReturnDate { get; set; }
        public string UnavailableNote { get; set; }

    }

    public partial class SeasonTeamCoachUpdateInput
    {
        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("SeasonTeamId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int SeasonTeamId { get; set; }

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int UserId { get; set; }

        [StoredProcAttributes.Name("TeamCoachId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int TeamCoachId { get; set; }

        [StoredProcAttributes.Name("CoachId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int CoachId { get; set; }

        [StoredProcAttributes.Name("CoachTitle")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CoachTitle { get; set; }

        [StoredProcAttributes.Name("AvailableId")]
        [StoredProcAttributes.ParameterType(SqlDbType.SmallInt)]
        public Int16 AvailableId { get; set; }

        [StoredProcAttributes.Name("JerseyNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]

        public string JerseyNumber { get; set; }

        [StoredProcAttributes.Name("IsActive")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool IsActive { get; set; }

        [StoredProcAttributes.Name("CreatedBy")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int CreatedBy { get; set; }

        [StoredProcAttributes.Name("CreatedDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? CreatedDate { get; set; }

        [StoredProcAttributes.Name("UpdatedBy")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int UpdatedBy { get; set; }

        [StoredProcAttributes.Name("UpdatedDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? UpdatedDate { get; set; }

        [StoredProcAttributes.Name("DeletedBy")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int DeletedBy { get; set; }

        [StoredProcAttributes.Name("DeletedDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? DeletedDate { get; set; }

        [StoredProcAttributes.Name("CoachRoleId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int CoachRoleId { get; set; }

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
    #endregion

    #region Roster Approval Model
    /// <summary>
    /// Organization Season Team Roster Approval Model
    /// </summary>
    public partial class RosterApprovalModel
    {
        public OrgSeasonTeamModel OrgSeasonTeam { get; set; }
        public IList<OrgCoachConfigurationModel> OrgCoachConfigList { get; set; }
        public IList<OrgRosterPositionModel> OrgRosterPositionList { get; set; }    //GET SEASON ROSTER POSITION DETAILS

    }

    public class TeamRosterApprovalUpdateModel
    {
        [Required]
        public int SeasonTeamId { get; set; }
        [Required]
        public string RosterStatus { get; set; }
        public string Notes { get; set; }
        public bool? Notify { get; set; }

        public bool IsRosterApproved { get { return this.RosterStatus == "A"; } }
    }

    public class RosterApprovalNotesModel
    {
        public int SeasonTeamId { get; set; }
        public DateTime ActionDate { get; set; }
        public string Notes { get; set; }
        public string ActionByName { get; set; }
        public string RosterStatus { get; set; }
    }

    public class GameRosterApprovalModel
    {
        public GameEventModel OrgGameEvent { get; set; }
        public IList<OrgGameCoachModel> OrgCoachConfigList { get; set; } //Coaches
        //public IList<OrgRosterPositionModel> OrgRosterPositionList { get; set; }
        public IList<OrgGameRosterPlayersWithMultiPositions> GameRosterPlayerMultiPositions { get; set; }  //GAME ROSTER PLAYERS' MULTI POSITIONS
    }

    public class OrgGameRosterConfigurationModel : GameRosterApprovalModel
    {
        public ReturnMessageModel MessageModel { get; set; }
        public IList<OrgPlayerConfigurationModel> OrgPlayerConfigList { get; set; } //Available Players
        public IList<OrgGameRosterPlayerModel> OrgGameRosterPlayerList { get; set; }  //GAME ROSTER PLAYERS' DETAILS
        public IList<OrgGameRosterPositionModel> OrgRosterPositionList { get; set; }    //GET SEASON ROSTER POSITION DETAILS
        public IList<SportWisePositionModel> OrgSportWisePositionList { get; set; }  //  GET SPORTS WISE POSITION
        public IList<LineUpCardModel> LineUpCardList { get; set; } // Line up card
        public IList<GameEventModel> GameEventModelList { get; set; }
    }

    #endregion

    public partial class GameEventModel
    {
        public Int64 EventMetaId { get; set; }
        public string EventTitle { get; set; }
        public DateTime StartDate { get; set; }
        public DateTime EndDate { get; set; }
        public string EventTimeZone { get; set; }
        public bool AllDayFlag { get; set; }
        public string Location { get; set; }
        public string GameRosterStatus { get; set; }
        public string Opponent { get; set; }
        public string DefaultFormation { get; set; }
        public string RosterFormation { get; set; }
        public int SeasonTeamId { get; set; }
        public string SeasonTeamName { get; set; }
        public int OpponentTeamId { get; set; }
        public string OpponentTeamName { get; set; }
        public string RosterPhoto { get; set; }
        public string TeamColor { get; set; }
        public int MinRosterSize { get; set; }
        public int MaxRosterSize { get; set; }
        public string UpdatedBy { get; set; }
        public DateTime? UpdatedDate { get; set; }
        public DateTime StartDateWithTimeZone { get; set; }
        public DateTime EndDateWithTimeZone { get; set; }
    }

    //Create Class for GameRoster Approval

    public partial class GameRosterUpdateInputModel
    {
        [StoredProcAttributes.Name("GameRosterId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public int GameRosterId { get; set; }

        [StoredProcAttributes.Name("SeasonTeamId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int SeasonTeamId { get; set; }

        [StoredProcAttributes.Name("RosterXml")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string RosterXml { get; set; }

        [StoredProcAttributes.Name("RosterFormation")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string RosterFormation { get; set; }


        [StoredProcAttributes.Name("LineUpCardXML")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string LineUpCardXML { get; set; }

        [StoredProcAttributes.Name("RosterStatusType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string RosterStatusType { get; set; }

        [StoredProcAttributes.Name("GameRosterName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string GameRosterName { get; set; }

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int UserId { get; set; }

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

    public partial class GameRosterCoachInputUpdateModel
    {
        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("GameRosterId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int GameRosterId { get; set; }

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int UserId { get; set; }

        [StoredProcAttributes.Name("GameRosterCoachId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int GameRosterCoachId { get; set; }

        [StoredProcAttributes.Name("CoachId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int CoachId { get; set; }

        [StoredProcAttributes.Name("CoachTitle")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CoachTitle { get; set; }

        [StoredProcAttributes.Name("JerseyNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]

        public string JerseyNumber { get; set; }

        [StoredProcAttributes.Name("CreatedBy")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int CreatedBy { get; set; }

        [StoredProcAttributes.Name("CreatedDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? CreatedDate { get; set; }

        [StoredProcAttributes.Name("UpdatedBy")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int UpdatedBy { get; set; }

        [StoredProcAttributes.Name("UpdatedDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? UpdatedDate { get; set; }

        [StoredProcAttributes.Name("DeletedBy")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int DeletedBy { get; set; }

        [StoredProcAttributes.Name("DeletedDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? DeletedDate { get; set; }

        [StoredProcAttributes.Name("CoachRoleId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int CoachRoleId { get; set; }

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

    public partial class OrgGameCoachModel
    {
        public int GameRosterCoachId { get; set; }
        public Int64 GameRosterId { get; set; }
        public int SeasonTeamId { get; set; }
        public int CoachId { get; set; }
        public string FullName { get; set; }
        public int UserId { get; set; }
        public string CoachTitle { get; set; }
        //  public int CoachSpecialityId { get; set; }
        public string Speciality { get; set; }
        public int ReportTo { get; set; }
        public string ReportTo_FullName { get; set; }
        public string CoachType { get; set; }
        public string UserEmail { get; set; }
        public string PhoneNumber { get; set; }
        public string UserProfileImage { get; set; }
        public string JerseyNumber { get; set; }
        public string CoachTitleFull { get; set; }
    }

    public partial class CoachListFilterModel
    {
        public int RequestingUserId { get; set; }
        public int GameRosterId { get; set; }
        public int FilterGameRoster { get; set; }
        public int OrganizationId { get; set; }
        public string RootURL { get; set; }
    }

    public class SeasonTeamPublicGetInputModel
    {
        [StoredProcAttributes.Name("TeamCode")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string TeamCode { get; set; }

        [StoredProcAttributes.Name("SeasonTeamId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? SeasonTeamId { get; set; }

        [StoredProcAttributes.Name("RootURL")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string RootURL { get; set; }

    }

    public class SeasonTeamPublicModel
    {
        public string SeasonTeamName { get; set; }
        public string SeasonTeamLogo { get; set; }
        public string RosterStatus { get; set; }
        public bool? IsApproved { get; set; }
        public string OrganizationName { get; set; }
        public string OrganizationLogo { get; set; }
        public string PlayingCategoryName { get; set; }
        public int? SportsId { get; set; }
        public bool? IsPositionAvailable { get; set; }

    }
}
