using System;
using System.Collections.Generic;
using System.Data;
using CodeFirstStoredProcs;
using PPN.Entities.StoredProcedures.Models.Lookup;

namespace PPN.Entities.StoredProcedures.Models.Sports
{

    public class AvailabilityReportGetInputModel
    {
        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("IsInjuredOnly")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsInjuredOnly { get; set; }

        [StoredProcAttributes.Name("FromDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? FromDate { get; set; }

        [StoredProcAttributes.Name("ToDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? ToDate { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? RequestingUserId { get; set; }

        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PageNumber { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PageSize { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? ShowAll { get; set; }

        [StoredProcAttributes.Name("RootURL")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string RootUrl { get; set; }

        [StoredProcAttributes.Name("TimeZoneIdentifier")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string TimeZoneIdentifier { get; set; }

        [StoredProcAttributes.Name("OrgSeasonTeamId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrgSeasonTeamId { get; set; }

        [StoredProcAttributes.Name("SortBy")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string SortBy { get; set; }

        [StoredProcAttributes.Name("SortOrder")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string SortOrder { get; set; }

        [StoredProcAttributes.Name("OrgGroupId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrgGroupId { get; set; }

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? UserId { get; set; }

    }

    public class UserInjuredHistoryInputGetModel
    {
        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int UserId { get; set; }

        [StoredProcAttributes.Name("SportsId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? SportsId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("FromDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? FromDate { get; set; }

        [StoredProcAttributes.Name("ToDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? ToDate { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? RequestingUserId { get; set; }

        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PageNumber { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PageSize { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? ShowAll { get; set; }


        [StoredProcAttributes.Name("TimeZoneIdentifier")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string TimeZoneIdentifier { get; set; }
    }

    public class UserAvailabilityReportModel
    {
        public int? UserUnavailableId { get; set; }
        public string AvailState { get; set; }
        public DateTime? UnavailableFrom { get; set; }
        public DateTime? UnavailableTo { get; set; }
        public string Remarks { get; set; }
        public string CreatedByName { get; set; }
        public string InjuredStatusName { get; set; }
        public string InjuredTypeName { get; set; }
        public string ColorCode { get; set; }
    }

    public class AvailabilityReportModel : UserAvailabilityReportModel
    {
        public int UserId { get; set; }
        public string UserFullName { get; set; }
        public string ProfileImage { get; set; }
        public int? Age { get; set; }
        public string TeamName { get; set; }
        public int? JerseyNumber { get; set; }
        public string PlayerPosition { get; set; }

    }

    public class AvailabilityReportPagination : PaginationModel
    {
        public List<AvailabilityReportModel> AvailabilityReport { get; set; }
    }

    public class ChangeUserAvailabilityAvailableInputModel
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

        [StoredProcAttributes.Name("UserUnavailableId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? UserUnavailableId { get; set; }

        [StoredProcAttributes.Name("AvailableDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? AvailableDate { get; set; }


        [StoredProcAttributes.Name("TimeZoneIdentifier")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string TimeZoneIdentifier { get; set; }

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

    }

    public class UserUnavailableNoteUpdateInputModel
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

        [StoredProcAttributes.Name("SportsId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? SportsId { get; set; }

        [StoredProcAttributes.Name("InjuryStatusId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? InjuryStatusId { get; set; }

        [StoredProcAttributes.Name("InjuryTypeId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? InjuryTypeId { get; set; }

        [StoredProcAttributes.Name("AvailableId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? AvailableId { get; set; }

        [StoredProcAttributes.Name("FromDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? FromDate { get; set; }

        [StoredProcAttributes.Name("ToDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? ToDate { get; set; }

        [StoredProcAttributes.Name("Remarks")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Remarks { get; set; }

        [StoredProcAttributes.Name("CreatedBy")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? CreatedBy { get; set; }

        [StoredProcAttributes.Name("CreatedDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? CreatedDate { get; set; }

        [StoredProcAttributes.Name("TimeZoneIdentifier")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string TimeZoneIdentifier { get; set; }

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

    }
    public class InjuryStatusModel
    {
        public int InjuryStatusId { get; set; }
        public string InjuryStatusName { get; set; }
        public int? SportsId { get; set; }
        public string Color { get; set; }
        public string LookUpName { get; set; }

    }

    public class InjuryTypeModel
    {
        public int InjuryTypeId { get; set; }
        public string InjuryTypeName { get; set; }
        public int? SportsId { get; set; }
        public string LookUpName { get; set; }
    }

}
