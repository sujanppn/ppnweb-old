using System;
using System.Collections.Generic;
using System.Data;
using CodeFirstStoredProcs;
using PPN.Entities.StoredProcedures.Models.Lookup;

namespace PPN.Entities.StoredProcedures.Models.Discount
{

    public class DiscountSelectModel
    {
        public int? DiscountId { get; set; }
        public string DiscountName { get; set; }
        public string CouponCode { get; set; }
    }
    public class DiscountModel
    {
        public int? DiscountId { get; set; }
        public string DiscountName { get; set; }
        public int? OrganizationId { get; set; }
        public int DiscountTypeId { get; set; }
        public string DiscountTypeName { get; set; }
        public bool UsePercentage { get; set; }
        public decimal DiscountPercentage { get; set; }
        public decimal DiscountAmount { get; set; }
        public decimal MaximumDiscountAmount { get; set; }
        public DateTime? EffectiveDate { get; set; }
        public DateTime? EffectiveToDate { get; set; }
        public bool? RequiresCouponCode { get; set; }
        public string CouponCode { get; set; }
        public int? LimitationTimes { get; set; }

    }

    public class DiscountModelPagination : PaginationModel
    {
        public List<DiscountModel> DiscountsList { get; set; }
    }

    public class DiscountUpdateInput
    {
        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("DiscountId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? DiscountId { get; set; }

        [StoredProcAttributes.Name("DiscountName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string DiscountName { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("DiscountTypeId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int DiscountTypeId { get; set; }

        [StoredProcAttributes.Name("UsePercentage")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool UsePercentage { get; set; }

        [StoredProcAttributes.Name("DiscountPercentage")]
        [StoredProcAttributes.ParameterType(SqlDbType.Money)]
        public decimal DiscountPercentage { get; set; }

        [StoredProcAttributes.Name("DiscountAmount")]
        [StoredProcAttributes.ParameterType(SqlDbType.Money)]
        public decimal DiscountAmount { get; set; }

        [StoredProcAttributes.Name("MaximumDiscountAmount")]
        [StoredProcAttributes.ParameterType(SqlDbType.Money)]
        public decimal MaximumDiscountAmount { get; set; }

        [StoredProcAttributes.Name("EffectiveDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? EffectiveDate { get; set; }

        [StoredProcAttributes.Name("EffectiveToDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? EffectiveToDate { get; set; }

        [StoredProcAttributes.Name("RequiresCouponCode")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? RequiresCouponCode { get; set; }

        [StoredProcAttributes.Name("CouponCode")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CouponCode { get; set; }

        [StoredProcAttributes.Name("LimitationTimes")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? LimitationTimes { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? RequestingUserId { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryID")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string ReturnPrimaryID { get; set; }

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

    public class DiscountGetInputModel
    {
        [StoredProcAttributes.Name("DiscountId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? DiscountId { get; set; }

        [StoredProcAttributes.Name("DiscountName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string DiscountName { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }


        [StoredProcAttributes.Name("CouponCode")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CouponCode { get; set; }

        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PageNumber { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PageSize { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? ShowAll { get; set; }


        [StoredProcAttributes.Name("IsSystemRequest")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsSystemRequest { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? RequestingUserId { get; set; }


        [StoredProcAttributes.Name("ActiveDiscountOnly")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? ActiveDiscountOnly { get; set; }

        [StoredProcAttributes.Name("DiscountTypeLookupName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string DiscountTypeLookupName { get; set; }

    }


    public class DiscountAppliedToEventsInput
    {

        [StoredProcAttributes.Name("EventMetaId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? EventMetaId { get; set; }

        [StoredProcAttributes.Name("DiscountIds")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string DiscountIds { get; set; }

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
    public class DiscountAppliedToEventsGet
    {

        [StoredProcAttributes.Name("EventMetaId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public Int64? EventMetaId { get; set; }

        [StoredProcAttributes.Name("DiscountId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? DiscountId { get; set; }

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

        [StoredProcAttributes.Name("IsSystemRequest")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsSystemRequest { get; set; }

    }


    public class DiscountAppliedToEventsModel
    {
        public int? DiscountId { get; set; }
        public string DiscountName { get; set; }
        public string CouponCode { get; set; }
        public int? LimitationTimes { get; set; }
        public Int64? EventMetaId { get; set; }
        public DateTime? StartDateWithTimeZone { get; set; }
        public DateTime? EndDateWithTimeZone { get; set; }
        public string TimeZoneDisplayName { get; set; }
        public string EventTitle { get; set; }
        public string Location { get; set; }
        public decimal? FeeAmount { get; set; }

    }

    public class DiscountAppliedToEventsPagination : PaginationModel
    {
        public List<DiscountAppliedToEventsModel> DiscountEventsList { get; set; }
    }

    public class DiscountUsageHistoryGetInput
    {
        [StoredProcAttributes.Name("EventMetaId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public Int64? EventMetaId { get; set; }

        [StoredProcAttributes.Name("DiscountId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? DiscountId { get; set; }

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

        [StoredProcAttributes.Name("IsSystemRequest")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsSystemRequest { get; set; }

    }

    public class DiscountUsageHistory
    {
        public int? DiscountId { get; set; }
        public string DiscountName { get; set; }
        public string CouponCode { get; set; }
        public Int64? EventMetaId { get; set; }
        public DateTime? StartDateWithTimeZone { get; set; }
        public DateTime? EndDateWithTimeZone { get; set; }
        public string TimeZoneDisplayName { get; set; }
        public string EventTitle { get; set; }
        public string Location { get; set; }
        public decimal? FeeAmount { get; set; }
        public decimal? DiscountAmount { get; set; }
        public int? PaidBy { get; set; }
        public string PaidByName { get; set; }
    }


    public class DiscountUsageHistoryPagination : PaginationModel
    {
        public List<DiscountUsageHistory> DiscountUsageHistory { get; set; }
    }


}
