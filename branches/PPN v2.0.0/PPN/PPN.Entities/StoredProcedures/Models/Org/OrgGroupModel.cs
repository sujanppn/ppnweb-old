using System;
using System.Collections.Generic;
using System.Data;
using CodeFirstStoredProcs;
using PPN.Entities.StoredProcedures.Models.Lookup;

namespace PPN.Entities.StoredProcedures.Models.Org
{
    public class OrgGroupModel
    {
        public int OrgGroupId { get; set; }
        public int OrganizationId { get; set; }
        public int OrgSportsId { get; set; }
        public string OrganizationName { get; set; }
        public string Name { get; set; }
        public string ShortName { get; set; }
        public int? MemberCount { get; set; }
        public DateTime? URLActiveFrom { get; set; }
        public DateTime? URLActiveTo { get; set; }
        public Guid? GroupGUID { get; set; }

    }
    public class OrgGroupMemberModel
    {
        public int OrgGroupMemberId { get; set; }
        public int OrgGroupId { get; set; }
        public string UserImage { get; set; }
        public int UserId { get; set; }
        public string UserName { get; set; }
        public string UserType { get; set; }

        public string UserEmail { get; set; }
        public string Gender { get; set; }
        public string UserStatusName { get; set; }
        public DateTime? BirthDate { get; set; }
        public string PhoneNumber { get; set; }
        public string UserStatusLookUpName { get; set; }
        public int GraduationYear { get; set; }
    }

    public class OrgGroupMemberPaginationModel : PaginationModel
    {
        public List<OrgGroupMemberModel> GroupMember { get; set; }
    }

    public class OrgGroupPaginationModel : PaginationModel
    {
        public List<OrgGroupModel> Groups { get; set; }
    }

    public class OrgGroupMemberShortModel
    {
        public int OrgGroupMemberId { get; set; }
        public int UserId { get; set; }
        public string FullName { get; set; }
    }

    public class OrgGroup_GetInput
    {
        [StoredProcAttributes.Name("GroupGUID")]
        [StoredProcAttributes.ParameterType(SqlDbType.UniqueIdentifier)]
        public Guid? GroupGUID { get; set; }

        [StoredProcAttributes.Name("OrgGroupId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrgGroupId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PageNumber { get; set; }
        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PageSize { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int ShowAll { get; set; }

        [StoredProcAttributes.Name("SearchText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string SearchText { get; set; }

        [StoredProcAttributes.Name("Field")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Field { get; set; }

        [StoredProcAttributes.Name("Dir")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Dir { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? RequestingUserId { get; set; }


    }
    public class OrgGroup_UpdateInput
    {
        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("OrgGroupId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrgGroupId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("Name")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Name { get; set; }

        [StoredProcAttributes.Name("ShortName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ShortName { get; set; }

        [StoredProcAttributes.Name("UserIds")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string UserIds { get; set; }

        [StoredProcAttributes.Name("CreatedBy")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? CreatedBy { get; set; }

        [StoredProcAttributes.Name("CreatedDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? CreatedDate { get; set; }

        [StoredProcAttributes.Name("DeletedBy")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? DeletedBy { get; set; }

        [StoredProcAttributes.Name("DeletedDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? DeletedDate { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? RequestingUserId { get; set; }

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
        [StoredProcAttributes.Size(100)]
        public string MsgText { get; set; }


        [StoredProcAttributes.Name("URLActiveFrom")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? URLActiveFrom { get; set; }

        [StoredProcAttributes.Name("URLActiveTo")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? URLActiveTo { get; set; }

        [StoredProcAttributes.Name("GroupGUID ")]
        [StoredProcAttributes.ParameterType(SqlDbType.UniqueIdentifier)]
        public Guid? GroupGUID { get; set; }

    }


    public class PlayerToGroupUpdateModel
    {

        [StoredProcAttributes.Name("GroupGUID")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.UniqueIdentifier)]
        public Guid? GroupGUID { get; set; }

        [StoredProcAttributes.Name("OrgGroupId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? OrgGroupId { get; set; }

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
    #region OrgGroupMember




    public class OrgGroupMember_GetInput
    {
        [StoredProcAttributes.Name("OrgGroupId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrgGroupId { get; set; }

        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PageNumber { get; set; }
        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PageSize { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int ShowAll { get; set; }
        [StoredProcAttributes.Name("RootURL")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string RootURL { get; set; }
        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? RequestingUserId { get; set; }


    }
    public class OrgGroupMember_UpdateInput
    {
        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("OrgGroupMemberId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrgGroupMemberId { get; set; }

        [StoredProcAttributes.Name("OrgGroupId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrgGroupId { get; set; }

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int UserId { get; set; }

        [StoredProcAttributes.Name("CreatedBy")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? CreatedBy { get; set; }

        [StoredProcAttributes.Name("CreatedDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? CreatedDate { get; set; }

        [StoredProcAttributes.Name("DeletedBy")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? DeletedBy { get; set; }

        [StoredProcAttributes.Name("DeletedDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? DeletedDate { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryID")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        public string ReturnPrimaryID { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        public string MsgText { get; set; }

    }

    #endregion

    #region OrgGroup Email & Notification
    public class OrgGroupInfoModel
    {
        public string GroupName { get; set; }
        public int OrganizationId { get; set; }
        public string OrganizationName { get; set; }
    }

    public class OrgGroupMembers
    {
        public int  UserId { get; set; }
        public string FullName { get; set; }
        public string UserEmail { get; set; }
    }

    public class OrgGroupEmailNotif_GetModel
    {
        public List<NotificationCoachGetListModel> OrgAdminList { get; set; }
        public OrgGroupInfoModel OrgGroupDetail { get; set; }
        public List<OrgGroupMembers> OrgGroupMemberList { get; set; }
    }
    #endregion
}

