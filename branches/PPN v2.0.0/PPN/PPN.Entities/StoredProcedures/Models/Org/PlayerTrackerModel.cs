using System;
using System.Collections.Generic;
using System.Data;
using System.Text;
using CodeFirstStoredProcs;
using Newtonsoft.Json;
using PPN.Entities.StoredProcedures.Models.Lookup;

namespace PPN.Entities.StoredProcedures.Models.Org
{

    public class PlayerTrackerV2Model
    {
        private object _hitterType;
        private object _preferredPosition;
        private object _eligibleTeams;
        private object _seasonTeams; 
        public int UserId { get; set; }
        public int PlayerId { get; set; }
        public string PlayerName { get; set; }
        public int? PlayerRank { get; set; }
        public bool? HasProfileImage { get; set; }
        public bool? HasProfileVideo { get; set; }
       // public string SeasonTeamName { get; set; }

        public object SeasonTeams
        {
            get { return JsonConvert.DeserializeObject(_seasonTeams.ToString()); }
            set { _seasonTeams = value; }
        }
        public string UserProfileImage { get; set; }
       // public int? JerseyNumber { get; set; }
        public object EligibleTeams
        {
            get { return JsonConvert.DeserializeObject(_eligibleTeams.ToString()); }
            set { _eligibleTeams = value; }
        }
        public int? UserStatusId { get; set; }
        public string UserStatus { get; set; }

        public int? MaxAgeGroupId { get; set; }
        public string MaxAgeGroupName { get; set; }
        public int? ContractStatusId { get; set; }
        public string ContractStatusLookUp { get; set; }
        public string ContractStatus { get; set; }
        public decimal? Evaluation { get; set; }
        public string Gender { get; set; }
        public DateTime? BirthDate { get; set; }
        public Int16? GraduationYear { get; set; }
        public object PreferredPosition
        {
            get { return JsonConvert.DeserializeObject(_preferredPosition.ToString()); }
            set { _preferredPosition = value; }
        }
        public object HitterType
        {
            get { return JsonConvert.DeserializeObject(_hitterType.ToString()); ; }
            set { _hitterType = value; }
        }
        public int? LicenseTypeId { get; set; }
        public string LicenseType { get; set; }
        public int? PPNStatusId { get; set; }
        public string PPNStatus { get; set; }
      //  public int SeasonTeamId { get; set; }
       // public string Notes { get; set; }
        public int? NotesCount { get; set; }
        public int? NumberofDocShared { get; set; }

        public int? OrgMembershipFeeCategoryId { get; set; }
        public string MembershipFeeCategoryName { get; set; }
        public string MembershipFeeCategoryShortName { get; set; }
        public decimal? MembershipFeeAmount { get; set; }
        public int? OrgMembershipRegistrationId { get; set; }
    }

    public class PlayerTrackerPaginationModel
    {
        public IList<PlayerTrackerV2Model> PlayerTracker { get; set; }
        public Pagination Pagination { get; set; }
    }
    public class PlayerTrackerModel
    {
        private object _hitterType;
        private object _preferredPosition;
        private object _eligibleTeams;
        public int UserId { get; set; }
        public int PlayerId { get; set; }
        public string PlayerName { get; set; }
        public string SeasonTeamName { get; set; }
        public string UserProfileImage { get; set; }
        public string JerseyNumber { get; set; }
        public int? AvailableId { get; set; }
        public string AvailStateName { get; set; }
        public object EligibleTeams
        {
            get { return JsonConvert.DeserializeObject(_eligibleTeams.ToString()); }
            set { _eligibleTeams = value; }
        }
        public int? ContractStatusId { get; set; }
        public string ContractStatus { get; set; }
        public decimal? Evaluation { get; set; }
        public string Gender { get; set; }
        public DateTime? BirthDate { get; set; }
        public Int16? GraduationYear { get; set; }
        public object PreferredPosition
        {
            get { return JsonConvert.DeserializeObject(_preferredPosition.ToString()); }
            set { _preferredPosition = value; }
        }
        public object HitterType
        {
            get { return JsonConvert.DeserializeObject(_hitterType.ToString()); ; }
            set { _hitterType = value; }
        }
        public int? LicenseTypeId { get; set; }
        public string LicenseType { get; set; }
        public int? PPNStatusId { get; set; }
        public string PPNStatus { get; set; }
        public int SeasonTeamId { get; set; }
    }

    public class PlayerTrackerModel_Pagination
    {
        public IList<PlayerTrackerModel> PlayerTracker { get; set; }
        public Pagination Pagination { get; set; }
    }

    public class PlayerTrackerInputModel
    {

        [StoredProcAttributes.Name("OrgId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrgId { get; set; }

        [StoredProcAttributes.Name("SeasonId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int SeasonId { get; set; }

        [StoredProcAttributes.Name("SeasonTeamId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int SeasonTeamId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }
        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PageNumber { get; set; }
        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PageSize { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int ShowAll { get; set; }

        [StoredProcAttributes.Name("PlayerId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PlayerId { get; set; }

        [StoredProcAttributes.Name("ShowDeleted")]
        [StoredProcAttributes.ParameterType(SqlDbType.SmallInt)]
        public int ShowDeleted { get; set; }

        [StoredProcAttributes.Name("Field")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Field { get; set; }

        [StoredProcAttributes.Name("Dir")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Dir { get; set; }

        [StoredProcAttributes.Name("PlayerName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string PlayerName { get; set; }

        [StoredProcAttributes.Name("RootURL")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string RootURL { get; set; }

        [StoredProcAttributes.Name("IsOrgMemberOnly")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsOrgMemberOnly { get; set; }

    }

    public class PlayerTrackerEligibility
    {
        //Id	UserId	PlayerId	UserName	FullName	Eligibility
        public int PlayerId { get; set; }

        public int UserId { get; set; }
        public string FullName { get; set; }
      //  public string SeasonTeamName { get; set; }
        public string UserProfileImage { get; set; }
        //public string JerseyNumber { get; set; }
        public string Contracts_Status { get; set; }
        private object _seasonTeams;
        public object SeasonTeams
        {
            get { return JsonConvert.DeserializeObject(_seasonTeams.ToString()); }
            set { _seasonTeams = value; }
        }

        private object _eligibility;
        public object Eligibility
        {
            get
            {
                if (_eligibility == null)
                    return null;
                try
                {
                    return JsonConvert.DeserializeObject(_eligibility.ToString());
                }
                catch (Exception ex)
                {
                    //ErrorSignal.FromCurrentContext().Raise(new Exception(orgSeasonTeam.MsgText));
                    return null;
                }

            }
            set { _eligibility = value; }
        }
    }

    public class PlayerTrackerEligibleCriteria
    {
        public string EligibleCriteriaName { get; set; }
        public int DocumentTypeId { get; set; }
    }

    public class OrgEligibleCriteria
    {
        public string EligibleCriteriaName { get; set; }
        public int DocumentTypeId { get; set; }
    }


    public class PlayerTrackerEligibility_Pagination
    {
        public IList<PlayerTrackerEligibility> Player { get; set; }
        public Pagination Pagination { get; set; }
    }

    public class PlayerTrackerEligibilityInputModel
    {
        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrganizationId { get; set; }
        [StoredProcAttributes.Name("SeasonTeamId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int SeasonTeamId { get; set; }

        [StoredProcAttributes.Name("SeasonId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int SeasonId { get; set; }

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]

        public int UserId { get; set; }

        [StoredProcAttributes.Name("Field")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Field { get; set; }

        [StoredProcAttributes.Name("Direction")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Direction { get; set; }

        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PageNumber { get; set; }
        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PageSize { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int ShowAll { get; set; }

        [StoredProcAttributes.Name("PlayerName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string PlayerName { get; set; }

        [StoredProcAttributes.Name("RootURL")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string RootURL { get; set; }

    }

    public class PlayerTrackerUpdateModel
    {
        public int SeasonId { get; set; }
        public int PlayerId { get; set; }
        // public int UserStatusId { get; set; }

        public int? MaxAgeGroupId { get; set; }
        public List<int> EligibleTeams { get; set; }
        public List<int> PreferredPositions { get; set; }
        public List<int> HitterTypes { get; set; }

        public string EligibleTeamsXML
        {
            get
            {

                var sb = new StringBuilder();
                sb.Append("<EligibleTeams>");

                if (EligibleTeams != null && EligibleTeams.Count > 0)
                {
                    foreach (var item in EligibleTeams)
                    {
                        sb.Append("<EligibleTeam><EligibleTeamId>" + item + "</EligibleTeamId></EligibleTeam>");
                    }
                }
                sb.Append("</EligibleTeams>");
                return sb.ToString();
            }
        }
        public string PreferredPositionsXML
        {
            get
            {
                var sb = new StringBuilder();
                sb.Append("<PreferredPositions>");

                if (PreferredPositions != null && PreferredPositions.Count > 0)
                {
                    foreach (var item in PreferredPositions)
                    {
                        sb.Append("<PreferredPosition><PositionId>" + item + "</PositionId></PreferredPosition>");
                    }
                }
                sb.Append("</PreferredPositions>");
                return sb.ToString();
            }
        }
        public string HitterTypesXML
        {
            get
            {
                var sb = new StringBuilder();
                sb.Append("<HitterTypes>");

                if (HitterTypes != null && HitterTypes.Count > 0)
                {
                    foreach (var item in HitterTypes)
                    {
                        sb.Append("<HitterType><HitterTypeId>" + item + "</HitterTypeId></HitterType>");
                    }
                }
                sb.Append("</HitterTypes>");
                return sb.ToString();
            }
        }
    }
}
