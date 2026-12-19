using System;
using System.Collections.Generic;
using System.Linq;
using CodeFirstStoredProcs;
using System.ComponentModel.DataAnnotations.Schema;
using System.Data;
using PPN.Entities.StoredProcedures.Models.Lookup;

namespace PPN.Entities.StoredProcedures.Models.Scheduler
{
    public partial class TeamAndPlayerModel
    {
        public string ID { get; set; }
        public string Name { get; set; }
        public string NameWithTeam { get; set; }

        public string InviteeType { get; set; }
        public string BirthDate { get; set; }

        public Int16? GraduationYear { get; set; }
        public int? UserId { get; set; }
        public string PlayerPosition { get; set; }
        public string ProfileImage { get; set; }

    }


    public partial class PlayersForEventModel : TeamAndPlayerModel
    {
        public int PlayerId { get; set; }
        public string NameWithTeam { get; set; }
        public string EventSignupPaymentStatus { get; set; }
        public string EventSignupPaymentStatusShortName { get; set; }
        public bool SignupStatus { get; set; }
        public string EventPaymentStatusLookUp { get; set; }
        public string EventPaymentStatusName { get; set; }
    }

    public partial class PlayersForEventPaginationModel
    {
        public List<PlayersForEventModel> PlayersForEventLst { get; set; }
        public Pagination Pagination { get; set; }
    }

    public partial class TeamAndPlayerPaginationModel
    {
        public List<TeamAndPlayerModel> TeamAndPlayers { get; set; }
        public Pagination Pagination { get; set; }
    }


    public class TeamAndPlayerPaginationInputModel
    {
        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int UserId { get; set; }

        [StoredProcAttributes.Name("SeasonId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int SeasonId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("AgeGroupIdArray")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string AgeGroupIdArray { get; set; }

        [StoredProcAttributes.Name("GraduationYearArray")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string GraduationYearArray { get; set; }


        [StoredProcAttributes.Name("BirthDateFrom")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime2)]
        public DateTime? BirthDateFrom { get; set; }


        [StoredProcAttributes.Name("BirthDateTo")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime2)]
        public DateTime? BirthDateTo { get; set; }

        [StoredProcAttributes.Name("Type")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Type { get; set; }

        [StoredProcAttributes.Name("IncludeAllOrgPlayers")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool IncludeAllOrgPlayers { get; set; }


        [StoredProcAttributes.Name("SearchText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string SearchText { get; set; }

        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PageNumber { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PageSize { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool ShowAll { get; set; }

        [StoredProcAttributes.Name("TryoutNonMembers")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public bool? TryoutNonMembers { get; set; }

        [StoredProcAttributes.Name("MonthBefore ")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? MonthBefore { get; set; }

        [StoredProcAttributes.Name("Field")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Field { get; set; }
        [StoredProcAttributes.Name("Dir")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Dir { get; set; }
        [StoredProcAttributes.Name("RootURL")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string RootURL { get; set; }

        [StoredProcAttributes.Name("PositionArray")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string PositionArray { get; set; }

    }


    public class PlayersForEventGetInputModel
    {


        [StoredProcAttributes.Name("EventMetaId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? EventMetaId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("SearchText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string SearchText { get; set; }

        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PageNumber { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PageSize { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool ShowAll { get; set; }


        [StoredProcAttributes.Name("Field")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Field { get; set; }
        [StoredProcAttributes.Name("Dir")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Dir { get; set; }
        [StoredProcAttributes.Name("RootURL")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string RootURL { get; set; }

    }

    public partial class InviteesIdModel
    {
        public string Id { get; set; }
    }

    public class EventInviteesDetailModel
    {
        public int Id { get; set; }
        public int UserId { get; set; }
        public string FirstName { get; set; }
        public string LastName { get; set; }
        public string UserEmail { get; set; }
        public string InviteeType { get; set; }
        public bool AssignedCoach { get; set; }

        public bool IsTeam { get; set; }
        public bool IsOrganization { get; set; }
        public string GameRosterStatus { get; set; }

    }

    public class EventInviteesDetailModelV2
    {
        public int Id { get; set; }
        public int UserId { get; set; }
        public string FirstName { get; set; }
        public string LastName { get; set; }
        public string UserEmail { get; set; }
        public string InviteeType { get; set; }
        public bool AssignedCoach { get; set; }
        public bool IsTeam { get; set; }
        public bool IsOrganization { get; set; }
        public string GameRosterStatus { get; set; }
        public bool? BlockNotification { get; set; }
        public bool? BlockEmail { get; set; }
    }

    public partial class EventCoachModel
    {
        public int Id { get; set; }
    }

    public partial class EventCoachAttendanceGetModel
    {
        public int CoachId { get; set; }
        public string FirstName { get; set; }
        public string LastName { get; set; }
        public bool HasAttended { get; set; }
    }

    public partial class EventInvitationModel
    {
        public string EmailList { get; set; }
    }

    public partial class TeamAndPlayerUpdateModel
    {
        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ActionType { get; set; }
        [StoredProcAttributes.Name("EventInviteesId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int EventInviteesId { get; set; }
        [StoredProcAttributes.Name("EventMetaId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int EventMetaId { get; set; }
        [StoredProcAttributes.Name("InviteeCode")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int InviteeCode { get; set; }
        [StoredProcAttributes.Name("InviteeType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string InviteeType { get; set; }
        [StoredProcAttributes.Name("IsActive")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool IsActive { get; set; }

        [StoredProcAttributes.Name("CreatedBy")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int CreatedBy { get; set; }

        [StoredProcAttributes.Name("CreatedDate")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.DateTime)]
        public DateTime CreatedDate { get; set; }

        [StoredProcAttributes.Name("UpdatedBy")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int UpdatedBy { get; set; }

        [StoredProcAttributes.Name("UpdatedDate")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.DateTime)]
        public DateTime UpdatedDate { get; set; }

        [StoredProcAttributes.Name("DeletedBy")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int DeletedBy { get; set; }

        [StoredProcAttributes.Name("DeletedDate")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.DateTime)]
        public DateTime DeletedDate { get; set; }
    }
}
