using System;
using System.Collections.Generic;
using System.Data;
using CodeFirstStoredProcs;
using Newtonsoft.Json;
using PPN.Entities.StoredProcedures.Models.Lookup;

namespace PPN.Entities.StoredProcedures.Models.Org
{
    public class OrgPlayerModel
    {
        private object _hitterType;
        private object _preferredPosition;
        public int UserId { get; set; }
        public int PlayerId { get; set; }
        public string PlayerName { get; set; }
        public string Email { get; set; }
        public string PhoneNumber { get; set; }
        public string AssociateSeasons { get; set; }
        public string UserProfileImage { get; set; }
        public int? UserStatusId { get; set; }
        public string UserStatus { get; set; }
        public string UserStatusLoopUp { get; set; }
        public int? ContractStatusId { get; set; }
        public string ContractStatus { get; set; }
        public string ContractStatusLookUp { get; set; }
        public decimal? Evaluation { get; set; }
        public string Gender { get; set; }
        public DateTime? BirthDate { get; set; }
        public Int16? GraduationYear { get; set; }
        public object PreferredPosition
        {
            get => JsonConvert.DeserializeObject(_preferredPosition.ToString());
            set => _preferredPosition = value;
        }
        public object HitterType
        {
            get => JsonConvert.DeserializeObject(_hitterType.ToString());
            set => _hitterType = value;
        }
        public int? LicenseTypeId { get; set; }
        public string LicenseType { get; set; }
        public int? PPNStatusId { get; set; }
        public string PPNStatus { get; set; }
        public int? NotesCount { get; set; }
        public int? NumberofDocShared { get; set; }
        public int? PlayerRank { get; set; }
        public bool? HasProfileImage { get; set; }
        public bool? HasProfileVideo { get; set; }
        public bool? IsOrgMembershipBillPaid { get; set; }
        public int? PendingOrgMembershipBillId { get; set; }
        public int? OrgMembershipFeeCategoryId { get; set; }
        public string MembershipFeeCategoryName { get; set; }
        public string MembershipFeeCategoryShortName { get; set; }
        public decimal? MembershipFeeAmount { get; set; }
        public int? OrgMembershipRegistrationId { get; set; }
        public string SeasonTeams { get; set; }
        public DateTime? LastLogin { get; set; }

        public int Age { get; set; }
        public DateTime? ProfileUpdateOnUtc { get; set; }
        public string ParentName { get; set; }
        public string ParentEmail { get; set; }
        public string ParentAddress { get; set; }

        public string FirstName { get; set; }
        public string LastName { get; set; }
        public string Height { get; set; }
        public string Weight { get; set; }
        public string JerseyNumber { get; set; }
        public string PlayerCity { get; set; }
        public string PlayerStateName { get; set; }
        public string PlayerZipCode { get; set; }
        public string OrganizationName { get; set; }
        public string PlayerAddress1 { get; set; }
        public string PlayerAddress2 { get; set; }
        public string FormattedPhoneNumber { get; set; }
        public string ParentCity { get; set; }
        public string ParentStateName { get; set; }
        public string ParentZipCode { get; set; }
        public string ParentPhoneNumber { get; set; }
        public string ParentCellNumber { get; set; }

    }
    public class OrgPlayerPaginationModel
    {
        public IList<OrgPlayerModel> Players { get; set; }
        public Pagination Pagination { get; set; }
        public TeamLicenseBasicDetails TeamLicenseBasicDetails { get; set; }
    }

    public class TeamLicenseBasicDetails
    {
        public int TotalPlayersLimit { get; set; }
        public int RemainingPlayersQuota { get; set; }
    }

    public class OrgPlayerInputModel
    {
        [StoredProcAttributes.Name("OrgId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int OrgId { get; set; }

        [StoredProcAttributes.Name("PlayerId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int PlayerId { get; set; }

        [StoredProcAttributes.Name("GetPlayersFromSeasonId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int GetPlayersFromSeasonId { get; set; }

        [StoredProcAttributes.Name("PlayerName")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string PlayerName { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int RequestingUserId { get; set; }
        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int PageNumber { get; set; }
        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int PageSize { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int ShowAll { get; set; }

        [StoredProcAttributes.Name("ShowDeleted")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.SmallInt)]
        public int ShowDeleted { get; set; }

        [StoredProcAttributes.Name("Field")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string Field { get; set; }

        [StoredProcAttributes.Name("Dir")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string Dir { get; set; }

        [StoredProcAttributes.Name("RootURL")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string RootURL { get; set; }

        [StoredProcAttributes.Name("UserStatuses")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string UserStatuses { get; set; }

        [StoredProcAttributes.Name("NonSeasonPlayerOnly")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool? NonSeasonPlayerOnly { get; set; }
        [StoredProcAttributes.Name("IsOrgMemberOnly")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool? IsOrgMemberOnly { get; set; }
    }


    public class OrgPlayerNoteModel
    {
        public string Note { get; set; }
        public int OrgPlayerNoteId { get; set; }
        public int? CreatedBy { get; set; }
        public string CreatedByName { get; set; }
        public DateTime? CreatedDate { get; set; }

    }

    public class DublicateUsersOutPutModel
    {
        public string UserName { get; set; }
    }


    public class OrgPlayerNoteGetInputModel
    {

        [StoredProcAttributes.Name("PlayerId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int PlayerId { get; set; }

        [StoredProcAttributes.Name("UserId ")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? UserId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? OrganizationId { get; set; }


        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int RequestingUserId { get; set; }
        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int PageNumber { get; set; }
        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int PageSize { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int ShowAll { get; set; }


    }



    public class OrgPlayerNoteUpdateModel
    {


        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("PlayerId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? PlayerId { get; set; }

        [StoredProcAttributes.Name("OrgPlayerNoteId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? OrgPlayerNoteId { get; set; }

        [StoredProcAttributes.Name("Note")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string Note { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int RequestingUserId { get; set; }


        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(500)]
        public string MsgText { get; set; }

    }


    public class OrgPlayerStatusUpdateModel
    {

        [StoredProcAttributes.Name("PlayerId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? PlayerId { get; set; }

        [StoredProcAttributes.Name("UserStatusId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? UserStatusId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int RequestingUserId { get; set; }


        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(500)]
        public string MsgText { get; set; }

    }


    public class SeasonPlayerRemoveModel
    {

        [StoredProcAttributes.Name("PlayerId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? PlayerId { get; set; }

        [StoredProcAttributes.Name("SeasonId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? SeasonId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int RequestingUserId { get; set; }


        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(500)]
        public string MsgText { get; set; }

    }

    public class ContractStatusPlayerCountModel
    {
        public string StatusName { get; set; }
        public int Total { get; set; }
        public string StatusLookUpName { get; set; }
    }

    #region InsertPlayerByCoach
    public class InsertPlayerByCoachModel
    {

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("SeasonId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? SeasonId { get; set; }

        [StoredProcAttributes.Name("DontSendEmail")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool? DontSendEmail { get; set; }

        [StoredProcAttributes.Name("OrgGroupId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? OrgGroupId { get; set; }

        [StoredProcAttributes.Name("UserStatusId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? UserStatusId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? RequestingUserId { get; set; }

        [StoredProcAttributes.Name("FirstName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string FirstName { get; set; }

        [StoredProcAttributes.Name("LastName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string LastName { get; set; }

        [StoredProcAttributes.Name("UserName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string UserName { get; set; }

        [StoredProcAttributes.Name("PlayerEmail")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string PlayerEmail { get; set; }

        [StoredProcAttributes.Name("Height")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? Height { get; set; }

        [StoredProcAttributes.Name("Weight")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal? Weight { get; set; }

        [StoredProcAttributes.Name("WeightUnitId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? WeightUnitId { get; set; }

        [StoredProcAttributes.Name("ParentEmail1")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ParentEmail1 { get; set; }

        [StoredProcAttributes.Name("ParentEmail2")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ParentEmail2 { get; set; }

        [StoredProcAttributes.Name("PhoneNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string PhoneNumber { get; set; }

        [StoredProcAttributes.Name("DateofBirth")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? DateofBirth { get; set; }

        [StoredProcAttributes.Name("JoinDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? JoinDate { get; set; }

        [StoredProcAttributes.Name("Gender")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Gender { get; set; }

        [StoredProcAttributes.Name("HighSchoolGraduation")]
        [StoredProcAttributes.ParameterType(SqlDbType.SmallInt)]
        public Int16? HighSchoolGraduation { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(500)]
        public string MsgText { get; set; }

    }
    #endregion

    //sp.OrgPlayer.Update
    public class OrgPlayerUpdateInputModel
    {

        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ActionType { get; set; }


        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? UserId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("IsActive")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsActive { get; set; }

        [StoredProcAttributes.Name("JoinDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? JoinDate { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(500)]
        public string MsgText { get; set; }


        [StoredProcAttributes.Name("ReturnPrimaryID")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(500)]
        public int ReturnPrimaryID { get; set; }
    }


    public class OrgPlayerUpdateUnverifiedPlayuerInputModel
    {

        [StoredProcAttributes.Name("UserName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string UserName { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? RequestingUserId { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(500)]
        public string MsgText { get; set; }

    }

    //sp.OrganizationCoach.Update
    public class OrgCoachUpdateInputModel
    {

        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ActionType { get; set; }


        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? UserId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("IsActive")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsActive { get; set; }

        [StoredProcAttributes.Name("JoinDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? JoinDate { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(500)]
        public string MsgText { get; set; }
    }

    public class OrgPlayerRankUpdateModel
    {

        [StoredProcAttributes.Name("PlayerId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? PlayerId { get; set; }

        [StoredProcAttributes.Name("PlayerRank")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? PlayerRank { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int RequestingUserId { get; set; }


        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(500)]
        public string MsgText { get; set; }

    }

    public class PlayerToSeasonteamUpdateModel
    {


        [StoredProcAttributes.Name("SeasonTeamId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? SeasonTeamId { get; set; }

        [StoredProcAttributes.Name("TeamCode")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string TeamCode { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int RequestingUserId { get; set; }


        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(500)]
        public string MsgText { get; set; }

    }




    #region getPlayerByInvitationId
    public class OrgPlayerInvitedModel
    {
        public int OrgUserId { get; set; }
        public int UserId { get; set; }
        public string FullName { get; set; }
        public int OrganizationId { get; set; }
        public string OrganizationName { get; set; }
    }

    public class PlayerOrganizationsModel
    {
        public int? OrganizationId { get; set; }
        public string OrganizationName { get; set; }
        public bool? AllowEditPlayerProfile { get; set; }
        public int? SportsId { get; set; }
        public string ProfilePhoto { get; set; }
    }
    #endregion




    #region playerBulkInsert
    public class OrgPlayerBulkInserModel
    {

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("SeasonId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int SeasonId { get; set; }

        [StoredProcAttributes.Name("OrgGroupId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrgGroupId { get; set; }

        [StoredProcAttributes.Name("UnverifiedPlayer")]
        [StoredProcAttributes.ParameterType(SqlDbType.Structured)]
        public IEnumerable<UnverifiedPlayerTTModel> UnverifiedPlayer { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(500)]
        public string MsgText { get; set; }
    }

    [StoredProcAttributes.Schema("dbo")]
    [StoredProcAttributes.TableName("UT_UnverifiedPlayer")]
    public class UnverifiedPlayerTTModel
    {
        [StoredProcAttributes.Name("FirstName")]
        [StoredProcAttributes.ParameterType(SqlDbType.NVarChar)]
        public string FirstName { get; set; }

        [StoredProcAttributes.Name("UserName")]
        [StoredProcAttributes.ParameterType(SqlDbType.NVarChar)]
        public string UserName { get; set; }

    }

    #endregion

}
