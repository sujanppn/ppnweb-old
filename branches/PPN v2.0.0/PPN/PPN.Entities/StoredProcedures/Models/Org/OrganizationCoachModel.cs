using System;
using System.Collections.Generic;
using CodeFirstStoredProcs;
using Newtonsoft.Json;
using PPN.Entities.StoredProcedures.Models.Lookup;

namespace PPN.Entities.StoredProcedures.Models
{

    public partial class OrgCoachGetInput
    {

        [StoredProcAttributes.Name("CoachUserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int CoachUserId { get; set; }

        [StoredProcAttributes.Name("CoachId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int CoachId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("SportsId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int SportsId { get; set; }

        [StoredProcAttributes.Name("SeasonTeamId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int SeasonTeamId { get; set; }

        [StoredProcAttributes.Name("FilterSeasonTeam")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int filterseasonteam { get; set; }

        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int PageNumber { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int PageSize { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int ShowAll { get; set; }

        [StoredProcAttributes.Name("RootURL")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string RootURL { get; set; }

    }

    public partial class OrgCoachDetailsGetInput
    {

        [StoredProcAttributes.Name("CoachUserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int CoachUserId { get; set; }

        [StoredProcAttributes.Name("CoachId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int CoachId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("ShowTerminatedCoaches")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public bool ShowTerminatedCoaches { get; set; }

        [StoredProcAttributes.Name("RootURL")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Size(200)]
        public string RootURL { get; set; }

        [StoredProcAttributes.Name("SportsId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int SportsId { get; set; }

        [StoredProcAttributes.Name("ShowImage")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool ShowImage { get; set; }

        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int PageNumber { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int PageSize { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int ShowAll { get; set; }

        
        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int RequestingUserId { get; set; }

    }

    public partial class OrganizationCoachModel
    {
        public int CoachId { get; set; }
        public int UserId { get; set; }
        public string FullName { get; set; }
        public string PhoneNumber { get; set; }
        public string UserEmail { get; set; }
        public string ReportToFullName { get; set; }
        public string UserProfileImage { get; set; }
    }

    // model for getting player/coach of certain organization
    public partial class OrgUserModel
    {
        public int OrgUserId { get; set; }
        public int UserId { get; set; }
        public string FullName { get; set; }
        public int OrganizationId { get; set; }
    }

    public partial class CoachAssignedTeamModel
    {
        public string TeamName { get; set; }
        public string TeamGender { get; set; }
        public string PlayingCategoryName { get; set; }
        public string TeamPhoto { get; set; }
        public string UserRoleShortName { get; set; }
        public string UserRoleDisplayName { get; set; }
        public string TeamColor { get; set; }			
    }

    public partial class AssignedTeamCoachGeneralInfo
    {
        public int CoachId { get; set; }
        public string FullName { get; set; }
        public string UserEmail { get; set; }
        public string SeasonTeamName { get; set; }
        public string PlayingCategoryName { get; set; }
    }

    public partial class OrganizationCoachDetailsModel
    {
        public int CoachId { get; set; }
        public int UserId { get; set; }
        public DateTime? LastLoginDate { get; set; }
        public bool? DontSendEmail { get; set; }
        public int UserRoleId { get; set; }
        public string UserRoleName { get; set; }
        public string FullName { get; set; }
        public string CoachTitle { get; set; }
        public int? CoachTitleId { get; set; }
        public int? ContractStatusId { get; set; }
        public string ContractStatus { get; set; }
        public string PhoneNumber { get; set; }
        public string UserEmail { get; set; }
        public string ReportToFullName { get; set; }
        public string UserProfileImage { get; set; }
        public int? UserStatusId { get; set; }
        public string UserStatusName { get; set; }
        private object _coachRole;
        public object CoachRole
        {
            get
            {
                if (_coachRole == null)
                    return null;
                return JsonConvert.DeserializeObject(this._coachRole.ToString());
            }
            set
            {
                this._coachRole = value;
            }
        }
        private object _playingCategory;
        public object PlayingCategory
        {
            get
            {
                if (_playingCategory == null)
                    return null;
                return JsonConvert.DeserializeObject(this._playingCategory.ToString());
            }
            set
            {
                this._playingCategory = value;
            }
        }
        public string Gender { get; set; }
        public int AssignedTeamCount { get; set; }
        public int AvailableId { get; set; }
        public string CoachStatus { get; set; }
        private object _speciality;
        public object Speciality
        {
            get
            {
                if (_speciality == null)
                    return null;
                return JsonConvert.DeserializeObject(this._speciality.ToString());
            }
            set
            {
                this._speciality = value;
            }
        }
        public string Notes { get; set; }
    }

    public partial class CoachWiseSpeciality
    {
        public int CoachSpecialityId { get; set; }
        public int SpecialityId { get; set; }
        public string Speciality { get; set; }
    }

    public partial class OrgCoach_Pagination
    {
        public List<OrganizationCoachModel> OrganizationCoaches { get; set; }
        public Pagination pagination { get; set; }
    }
   
    public partial class OrgCoachNotes_Pagination
    {
        public List<CoachNotesModel> Notes { get; set; }
        public Pagination pagination { get; set; }
    }

    public class CoachNotesModel
    {
        public string Note { get; set; }
        public DateTime CreatedDate { get; set; }
    }

    public partial class OrgCoachDetails_Pagination
    {
        public List<OrganizationCoachDetailsModel> OrganizationCoaches { get; set; }
        public Pagination pagination { get; set; }
    }
    public partial class OrgAdminCoachDetailsWithCC
    {
        public int UserId { get; set; }
        public int UserRoleId { get; set; }
        public string UserRoleName { get; set; }
        public string FullName { get; set; }
        public string UserEmail { get; set; }
        public int AvailableId { get; set; }
        public string CoachStatus { get; set; }
        public int UserStatusId { get; set; }
        public string UserStatusName { get; set; }
        public int CurrentNumberOfTeamLicense { get; set; }
    }
    public partial class CoachAssignedTeam_Pagination
    {
        public List<CoachAssignedTeamModel> CoachAssignedTeams { get; set; }
        public Pagination pagination { get; set; }
    }

    public partial class OrgCoach_Speciality
    {
        public OrganizationCoachModel CoachInfo { get; set; }
        public IList<CoachWiseSpeciality> CoachSpeciality { get; set; }

    }

    public partial class OrgGameCoach
    {
        public IList<OrganizationCoachModel> CoachInfo { get; set; }
        public Pagination Pagination { get; set; }
    }

    public class RosterCoach
    {
        public int UserId { get; set; }
        public int CoachId { get; set; }
        public string FullName { get; set; }
        public string Email { get; set; }
    }

    public class SeasonTeamCoach: RosterCoach
    {
        public string SeasonTeamName { get; set; }
        public string PlayingCategoryName { get; set; }
    }

    public class GameRosterCoach: RosterCoach
    {
        public int GameRosterCoachId { get; set; }
    }

    //raj
    public class CoachUserid
    {
        public int UserId { get; set; }
    }

    public class SeasonTeamMember
    {
        public int UserId { get; set; }
        public int CoachPlayerId { get; set; }
        public string FullName { get; set; }
        public string UserTypeShortName { get; set; }
    }

    public class CheckPlayerProfileEditPermissionOutputModel
    {
        public bool FinalPermission { get; set; }
    }

    public class GetCoachListofOrg
    {
        public int CoachId { get; set; }
        public int UserId { get; set; }
        public string CoachFullName { get; set; }
        public bool IsCoachChecked { get; set; }
    }
}
