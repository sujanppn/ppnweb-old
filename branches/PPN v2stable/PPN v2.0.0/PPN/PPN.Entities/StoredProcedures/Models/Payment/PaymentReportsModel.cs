using System;
using System.Collections.Generic;
using System.Data;
using CodeFirstStoredProcs;
using PPN.Entities.StoredProcedures.Models.Lookup;

namespace PPN.Entities.StoredProcedures.Models.Payment
{

    public class DailyEventPaymentCashCheckDetailModel
    {
        public DateTime? PaidDate { get; set; }
        public Int64? EventMetaId { get; set; }
        public string EventTitle { get; set; }
        public int? UserId { get; set; }
        public string ProfileImage { get; set; }
        public string PlayerName { get; set; }
        public string CardType { get; set; }
        public decimal? EventFee { get; set; }
        public decimal? DiscountAmount { get; set; }
        public decimal? TotalPaidAmt { get; set; }
        public decimal? TransactionFee { get; set; }
        public decimal? ReceivableAmt { get; set; }
        public decimal? OrgCommission { get; set; }
        public string Category { get; set; }
        public decimal? RefundedAmount { get; set; }
        public string PaymentStatus { get; set; }
    }

    public class DailyEventPaymentCashCheckDetailPagination : PaginationModel
    {
        public List<DailyEventPaymentCashCheckDetailModel> EventPaymentCashCheck { get; set; }
    }

    public class DailyEventPaymentCollectedDetailModel
    {
        public DateTime? PaidDate { get; set; }
        public Int64? EventMetaId { get; set; }
        public string EventTitle { get; set; }
        public int? UserId { get; set; }
        public string ProfileImage { get; set; }
        public string PlayerName { get; set; }
        public string CardType { get; set; }
        public decimal? EventFee { get; set; }
        public decimal? DiscountAmount { get; set; }
        public decimal? TotalPaidAmt { get; set; }
        public decimal? TransactionFee { get; set; }
        public decimal? CreditCardFee { get; set; }
        public decimal? PayableAmt { get; set; }
        public decimal? OrgCommission { get; set; }
        public decimal? RefundedAmount { get; set; }
        public string PaymentStatus { get; set; }
        public string Category { get; set; }

    }

    public class DailyEventPaymentCollectedDetailPagination : PaginationModel
    {
        public List<DailyEventPaymentCollectedDetailModel> EventPayment { get; set; }
    }

    public class PendingEventPaymentDetailModel
    {
        public DateTime? PaidDate { get; set; }
        public Int64? EventMetaId { get; set; }
        public string EventTitle { get; set; }
        public int? UserId { get; set; }
        public string ProfileImage { get; set; }
        public string PlayerName { get; set; }
        public string CardType { get; set; }
        public decimal? EventFee { get; set; }
        public decimal? DiscountAmount { get; set; }
        public decimal? TransactionFee { get; set; }
        public decimal? CreditCardFee { get; set; }
        public decimal? OrgCommission { get; set; }
        public string Category { get; set; }
        public string PaymentMethodSystemName { get; set; }
        public string PaymentMethodDisplayName { get; set; }
        public string PaymentStatusName { get; set; }
        public decimal? TotalPendingAmt { get; set; }
        public Guid PaymentGUID { get; set; }

    }

    public class PendingEventPaymentDetailPagination : PaginationModel
    {
        public List<PendingEventPaymentDetailModel> PendingEventPayment { get; set; }
    }

    public class DailyEventPaymentDetailModel
    {
        public int? EventPaymentId { get; set; }
        public DateTime? PaidDate { get; set; }
        public Int64? EventMetaId { get; set; }
        public string EventTitle { get; set; }
        public int? UserId { get; set; }
        public string ProfileImage { get; set; }
        public string PlayerName { get; set; }
        public string CardType { get; set; }
        public decimal? EventFee { get; set; }
        public decimal? DiscountAmount { get; set; }
        public decimal? TotalPaidAmt { get; set; }
        public decimal? TransactionFee { get; set; }
        public decimal? ReceivableAmt { get; set; }
        public decimal? OrgCommission { get; set; }
        public string Category { get; set; }
        public decimal? RefundedAmount { get; set; }
        public string PaymentStatus { get; set; }
        public string PaymentMethodSystemName { get; set; }
        public string PaymentMethodDisplayName { get; set; }
        public decimal? CreditCardFee { get; set; }
        public decimal? BalanceAmt { get; set; }
        public Guid PaymentGUID { get; set; }
        public decimal? MaxRefundAmount { get; set; }
        public bool? IsSettled { get; set; }
        public string SeasonName { get; set; }
        public string OrganizationName { get; set; }
    }



    public class DailyEventPaymentDetailPagination : PaginationModel
    {
        public List<DailyEventPaymentDetailModel> DailyEventPayment { get; set; }
    }
    public class DailyMembershipPaymentDetailModel
    {
        public int? EventPaymentId { get; set; }
        public DateTime? PaidDate { get; set; }
        public int? OrgMemberShipFeeCategoryId { get; set; }
        public string FeeCategory { get; set; }
        public int? OrgMembershipRegistrationId { get; set; }
        public DateTime OrgMembershipFromDate { get; set; }
        public DateTime OrgMembershipToDate { get; set; }
        public int? OrgMembershipBillId { get; set; }
        public DateTime BillFromDate { get; set; }
        public DateTime BillToDate { get; set; }
        public int? UserId { get; set; }
        public string EditionCategory { get; set; }
        public string ProfileImage { get; set; }
        public string PlayerName { get; set; }
        public string CardType { get; set; }
        public decimal? EventFee { get; set; }
        public decimal? BillAmount { get; set; }
        public decimal? DiscountAmount { get; set; }
        public decimal? TotalPaidAmt { get; set; }
        public decimal? TransactionFee { get; set; }
        public decimal? ReceivableAmt { get; set; }
        public decimal? OrgCommission { get; set; }
        public string Category { get; set; }
        public decimal? RefundedAmount { get; set; }
        public string PaymentStatus { get; set; }
        public string PaymentMethodSystemName { get; set; }
        public string PaymentMethodDisplayName { get; set; }
        public decimal? CreditCardFee { get; set; }
        public decimal? BalanceAmt { get; set; }
        public Guid PaymentGUID { get; set; }
        public decimal? MaxRefundAmount { get; set; }
        public bool? IsSettled { get; set; }
        public int? OrgMembershipPaymentId { get; set; }

    }
    public class DailyMembershipPaymentDetailPagination : PaginationModel
    {
        public List<DailyMembershipPaymentDetailModel> DailyMembershipPayment { get; set; }
    }


    public class PaymentReportCommonInput
    {
        
        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("PaidFromDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? PaidFromDate { get; set; }
        [StoredProcAttributes.Name("PaidToDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? PaidToDate { get; set; }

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

        [StoredProcAttributes.Name("SettledPaymentOnly")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? SettledPaymentOnly { get; set; }

        [StoredProcAttributes.Name("IsSystemUser")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsSystemUser { get; set; }

        [StoredProcAttributes.Name("SearchByPlayerName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string SearchByPlayerName { get; set; }

        [StoredProcAttributes.Name("SearchByEventTitle")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string SearchByEventTitle { get; set; }

    }

    public class EventPaymentReportOfUser_SpInput
    {

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("PaidFromDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? PaidFromDate { get; set; }
        [StoredProcAttributes.Name("PaidToDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? PaidToDate { get; set; }

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int UserId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PageNumber { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PageSize { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? ShowAll { get; set; }

        [StoredProcAttributes.Name("SettledPaymentOnly")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? SettledPaymentOnly { get; set; }

        [StoredProcAttributes.Name("IsSystemUser")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsSystemUser { get; set; }

        [StoredProcAttributes.Name("SearchByPlayerName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string SearchByPlayerName { get; set; }

        [StoredProcAttributes.Name("SearchByEventTitle")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string SearchByEventTitle { get; set; }

    }

    public class OrgMembershipPaymentReportCommonInput
    {

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("PaidFromDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? PaidFromDate { get; set; }
        [StoredProcAttributes.Name("PaidToDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? PaidToDate { get; set; }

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

        [StoredProcAttributes.Name("SettledPaymentOnly")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? SettledPaymentOnly { get; set; }

        [StoredProcAttributes.Name("IsSystemUser")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsSystemUser { get; set; }

        [StoredProcAttributes.Name("SearchByPlayerName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string SearchByPlayerName { get; set; }

        [StoredProcAttributes.Name("SearchByMembershipCategory")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string SearchByMembershipCategory { get; set; }

    }



}
