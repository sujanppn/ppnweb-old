using System;
using CodeFirstStoredProcs;
using PPN.Entities.StoredProcedures.Models.Lookup;
using System.Collections.Generic;
using System.Data;
using Newtonsoft.Json;

namespace PPN.Entities.StoredProcedures.Models.Reservation
{
    public enum ReservationStatusEnum
    {
        Booked = 1,
        Reserved = 2,
        Cancelled = 3
    }
    public class ReservationStatusLookup
    {
        public int Id { get; set; }
        public string ReservationStatusName { get; set; }
        public string ColorCode { get; set; }
    }
    public class ReservationBookAndPayModel
    {
        [StoredProcAttributes.Name("ReservationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public Int64? ReservationId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("ReservedBy")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int ReservedBy { get; set; }

        [StoredProcAttributes.Name("ReservationTypeId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? ReservationTypeId { get; set; }

        [StoredProcAttributes.Name("Title")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Title { get; set; }

        [StoredProcAttributes.Name("Description")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Description { get; set; }

        [StoredProcAttributes.Name("TimeZone")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string TimeZone { get; set; }

        // IsPaid null refers to booking only.
        // IsPaid false Book without pay
        // Ispaid true Book and Pay
        [StoredProcAttributes.Name("IsPaid")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsPaid { get; set; }

        [StoredProcAttributes.Name("ReservationPaymentId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public int ReservationPaymentId { get; set; }

        [StoredProcAttributes.Name("GroupId")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string GroupId { get; set; }

        [StoredProcAttributes.Name("PaidBy")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PaidBy { get; set; }

        [StoredProcAttributes.Name("Remarks")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Remarks { get; set; }

        [StoredProcAttributes.Name("BillingAddressId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? BillingAddresssId { get; set; }

        [StoredProcAttributes.Name("VatNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string VatNumber { get; set; }

        [StoredProcAttributes.Name("VatBillNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string VatBillNumber { get; set; }

        [StoredProcAttributes.Name("VatAmount")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal VatAmount { get; set; }

        [StoredProcAttributes.Name("CardType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardType { get; set; }

        [StoredProcAttributes.Name("CardName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardHolderName { get; set; }

        [StoredProcAttributes.Name("CardNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardNumber { get; set; }

        [StoredProcAttributes.Name("MaskedCreditCardNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string MaskedCreditCardNumber { get; set; }

        [StoredProcAttributes.Name("CardCvv2")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardCvv2 { get; set; }

        [StoredProcAttributes.Name("CardExpirationMonth")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardExpirationMonth { get; set; }

        [StoredProcAttributes.Name("CardExpirationYear")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardExpirationYear { get; set; }

        [StoredProcAttributes.Name("AuthorizationTransactionId")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string AuthorizationTransactionId { get; set; }

        [StoredProcAttributes.Name("AuthorizationTransactionCode")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string AuthorizationTransactionCode { get; set; }

        [StoredProcAttributes.Name("AuthorizationTransactionResult")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string AuthorizationTransactionResult { get; set; }

        [StoredProcAttributes.Name("CaptureTransactionId")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CaptureTransactionId { get; set; }

        [StoredProcAttributes.Name("CaptureTransactionResult")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CaptureTransactionResult { get; set; }

        [StoredProcAttributes.Name("TransactionFee")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal TransactionFee { get; set; }

        [StoredProcAttributes.Name("CreditCardFee")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal CreditCardFee { get; set; }

        [StoredProcAttributes.Name("CheckoutPrice")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal CheckoutPrice { get; set; }

        [StoredProcAttributes.Name("CouponCode")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Size(10)]
        public string CouponCode { get; set; }

        //[StoredProcAttributes.Name("NetPayAmount")]
        //[StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        //public decimal NetPayAmount { get; set; }

        //[StoredProcAttributes.Name("OrgCommission")]
        //[StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        //public decimal OrgCommission { get; set; }

        [StoredProcAttributes.Name("DiscountAmount")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal DiscountAmount { get; set; }

        [StoredProcAttributes.Name("IsGroupPayment")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool IsGroupPayment { get; set; }

        [StoredProcAttributes.Name("IsSettled")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool IsSettled { get; set; }

        [StoredProcAttributes.Name("PaymentStatusId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PaymentStatusId { get; set; }

        [StoredProcAttributes.Name("PaymentMethodSystemName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string PaymentMethodSystemName { get; set; }

        [StoredProcAttributes.Name("PaymentGuid")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string PaymentGuid { get; set; }

        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("ReservationDatesXml")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ReservationDatesXml { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryId")]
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
    public class ReservationPayOnlyModel
    {
        [StoredProcAttributes.Name("ReservationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public Int64 ReservationId { get; set; }

        [StoredProcAttributes.Name("ReservationIdCsv")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ReservationIdCsv { get; set; }

        [StoredProcAttributes.Name("ReservationPaymentId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public int ReservationPaymentId { get; set; }

        [StoredProcAttributes.Name("PaidBy")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PaidBy { get; set; }

        [StoredProcAttributes.Name("Remarks")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Remarks { get; set; }

        [StoredProcAttributes.Name("BillingAddressId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? BillingAddressId { get; set; }

        [StoredProcAttributes.Name("CardType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardType { get; set; }

        [StoredProcAttributes.Name("CardName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardHolderName { get; set; }

        [StoredProcAttributes.Name("CardNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardNumber { get; set; }

        [StoredProcAttributes.Name("MaskedCreditCardNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string MaskedCreditCardNumber { get; set; }

        [StoredProcAttributes.Name("CardCvv2")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardCvv2 { get; set; }

        [StoredProcAttributes.Name("CardExpirationMonth")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardExpirationMonth { get; set; }

        [StoredProcAttributes.Name("CardExpirationYear")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardExpirationYear { get; set; }

        [StoredProcAttributes.Name("AuthorizationTransactionId")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string AuthorizationTransactionId { get; set; }

        [StoredProcAttributes.Name("AuthorizationTransactionCode")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string AuthorizationTransactionCode { get; set; }

        [StoredProcAttributes.Name("AuthorizationTransactionResult")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string AuthorizationTransactionResult { get; set; }

        [StoredProcAttributes.Name("CaptureTransactionId")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CaptureTransactionId { get; set; }

        [StoredProcAttributes.Name("CaptureTransactionResult")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CaptureTransactionResult { get; set; }

        [StoredProcAttributes.Name("PaymentGuid")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string PaymentGuid { get; set; }

        [StoredProcAttributes.Name("CheckoutPrice")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal CheckoutPrice { get; set; }

        [StoredProcAttributes.Name("CouponCode")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Size(200)]
        public string CouponCode { get; set; }

        [StoredProcAttributes.Name("DiscountAmount")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal DiscountAmount { get; set; }

        [StoredProcAttributes.Name("IsGroupPayment")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool IsGroupPayment { get; set; }

        [StoredProcAttributes.Name("IsSettled")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool IsSettled { get; set; }

        [StoredProcAttributes.Name("PaymentStatusId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PaymentStatusId { get; set; }

        [StoredProcAttributes.Name("PaymentMethodSystemName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string PaymentMethodSystemName { get; set; }

        [StoredProcAttributes.Name("IsAutoPay")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool IsAutoPay { get; set; }

        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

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

    /// <summary>
    /// As per the new requirement
    /// </summary>
    public class ReservationUpdateV2Model
    {
        [StoredProcAttributes.Name("ReservationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public Int64? ReservationId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("ReservedBy")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int ReservedBy { get; set; }

        [StoredProcAttributes.Name("ReservationTypeId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? ReservationTypeId { get; set; }

        [StoredProcAttributes.Name("Title")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Title { get; set; }

        [StoredProcAttributes.Name("Description")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Description { get; set; }

        [StoredProcAttributes.Name("TimeZone")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string TimeZone { get; set; }

        // IsPaid null refers to booking only.
        // IsPaid false Book without pay
        // Ispaid true Book and Pay
        [StoredProcAttributes.Name("IsPaid")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsPaid { get; set; }

        [StoredProcAttributes.Name("GroupId")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string GroupId { get; set; }

        [StoredProcAttributes.Name("BillingAddressId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? BillingAddresssId { get; set; }

        [StoredProcAttributes.Name("Id")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? CardId { get; set; }

        [StoredProcAttributes.Name("CardType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardType { get; set; }

        [StoredProcAttributes.Name("CardName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardHolderName { get; set; }

        [StoredProcAttributes.Name("CardNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardNumber { get; set; }

        [StoredProcAttributes.Name("MaskedCreditCardNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string MaskedCreditCardNumber { get; set; }

        [StoredProcAttributes.Name("CardCvv2")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardCvv2 { get; set; }

        [StoredProcAttributes.Name("CardExpirationMonth")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardExpirationMonth { get; set; }

        [StoredProcAttributes.Name("CardExpirationYear")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardExpirationYear { get; set; }

        [StoredProcAttributes.Name("ReservationDatesXml")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ReservationDatesXml { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("SaveCreditCard")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool SaveCreditCard { get; set; }

        [StoredProcAttributes.Name("CouponCode")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Size(10)]
        public string CouponCode { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryId")]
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
    public class ReservationDetailModel
    {
        public Int64 ReservationId { get; set; }
        public int? ReservationTypeId { get; set; }
        public string ReservationTypeName { get; set; }
        public string Title { get; set; }
        public DateTime StartDate { get; set; }
        public DateTime EndDate { get; set; }
        public string Description { get; set; }
        public Int64 StationId { get; set; }
        public string StationName { get; set; }
        public string TimeZone { get; set; }
        public string TimezoneShortName { get; set; }
        public int OrganizationId { get; set; }
        public string OrganizationName { get; set; }
        public Int64 LocationId { get; set; }
        public string Location { get; set; }
        public int ReservedById { get; set; }
        public string ReservedByName { get; set; }
        public string PaidByName { get; set; }
        public DateTime? PaidDate { get; set; }
        public string PaymentGuid { get; set; }
        public decimal ReservationCharge { get; set; }
        public decimal CreditCardFee { get; set; }
        public decimal TransactionFee { get; set; }
        public int DurationInMinutes { get; set; }
        public decimal TotalAmount { get; set; }
        public decimal TotalAmountBeforeDiscount { get; set; }
        public string Remarks { get; set; }
        public string GroupId { get; set; }
        public bool IsPaid { get; set; }
        public bool AllowEdit { get; set; }
        public int PaymentStatusId { get; set; }
        public string PaymentStatusName { get; set; }
        public string ReservationGroup { get; set; }
        public object ReservationGroupJson { get; set; }
        public int? RequestId { get; set; }
        public decimal DiscountAmount { get; set; }
        public bool? IsEntireLocation { get; set; }
        public bool? IsBulkPayment { get; set; }
        public bool? IsWholeDay { get; set; }
    }
    public class ReservationCalendarListModel
    {
        public Int64 ReservationId { get; set; }
        public string Title { get; set; }
        public string OrganizationName { get; set; }
        public int ReservedById { get; set; }
        public string ReservedByName { get; set; }
        public string Status { get; set; }
        public string ColorCode { get; set; }
        public string Location { get; set; }
        public DateTime StartDate { get; set; }
        public DateTime EndDate { get; set; }
        public string TimeZone { get; set; }
        public bool AllowEdit { get; set; }
        public Int64 StationId { get; set; }
        public int StationTypeId { get; set; }
        public string StationTypeName { get; set; }
    }
    public class ReservationParamModel
    {
        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("LocationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int LocationId { get; set; }

        [StoredProcAttributes.Name("StartDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime StartDate { get; set; }

        [StoredProcAttributes.Name("EndDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime EndDate { get; set; }

        [StoredProcAttributes.Name("ReservationStatus")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ReservationStatus { get; set; }

        [StoredProcAttributes.Name("ReservedBy")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int ReservedById { get; set; }

        [StoredProcAttributes.Name("UserTimeZoneOffset")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string UserTimeZoneOffset { get; set; }

        [StoredProcAttributes.Name("StationIds")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string StationIds { get; set; }

        [StoredProcAttributes.Name("StationTypeId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? StationTypeId { get; set; }
    }
    public class ReservationAvailabilityModel
    {
        [StoredProcAttributes.Name("ReservationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public Int64? ReservationId { get; set; }

        [StoredProcAttributes.Name("StationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int StationId { get; set; }

        [StoredProcAttributes.Name("StartDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime StartDate { get; set; }

        [StoredProcAttributes.Name("EndDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime EndDate { get; set; }

        [StoredProcAttributes.Name("ReservationDatesXml")]
        [StoredProcAttributes.ParameterType(SqlDbType.Xml)]
        public string ReservationDatesXml { get; set; }

        [StoredProcAttributes.Name("IsRequest")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool IsRequest { get; set; }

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
    public class ReservationFeeDetailModel
    {
        public DateTime StartDate { get; set; }
        public DateTime EndDate { get; set; }
        public bool IsValid { get; set; }
        public string StationName { get; set; }
        public string Timezone { get; set; }
        public Int64 StationId { get; set; }
        public Int64? ReservationId { get; set; }
        public decimal FeePerThirtyMinutes { get; set; }
        public decimal ReservationCharge { get; set; }
        public decimal TransactionFee { get; set; }
        public decimal CreditCardFee { get; set; }
        public decimal TotalAmount { get; set; }
        public int? PaymentStatuId { get; set; }
        public string PaymentStatusName { get; set; }
        // flag for reservation is done with in 24 hour
        public bool UserMustPay24Hour { get; set; }
        public bool IsDiscountAvailable { get; set; }
    }
    public class LocationFee
    {
        public Int64 LocationId { get; set; }
        public decimal FeePerThirtyMinutes { get; set; }
        public decimal FeePerDay { get; set; }
        public decimal ReservationCharge { get; set; }
        public decimal TransactionFee { get; set; }
        public decimal CreditCardFee { get; set; }
        public decimal TotalAmount { get; set; }
        public Decimal DiscountAmount { get; set; }
    }
    public class ReservationLocationGetModel
    {
        public LocationFee LocationFee { get; set; }
        public List<ReservationFeeDetailModel> ReservationFeeDetail { get; set; }
    }

    public class LocationHavingStation
    {
        private string _openingHour;
        private string _closingHour;
        private object _stationType;

        public Int64 LocationId { get; set; }
        public string LocationName { get; set; }
        public string TimeZone { get; set; }
        public int Offset { get; set; }
        public string OpeningHour
        {
            get
            {
                return !string.IsNullOrEmpty(_openingHour) ? DateTime.Parse(_openingHour).ToString("hh:mm tt") : "";
                //return DateTime.Parse(_openingHour).ToString("hh:mm tt");
            }
            set { _openingHour = value; }
        }
        public string ClosingHour
        {
            get
            {
                return !string.IsNullOrEmpty(_closingHour) ? DateTime.Parse(_closingHour).ToString("hh:mm tt") : "";
            }
            set { _closingHour = value; }
        }
        public string StationType { get; set; }
        public object StationTypeJson
        {
            get
            {
                var returnValue = JsonConvert.DeserializeObject(StationType);
                return returnValue;
            }
            set { _stationType = value; }
        }

        public decimal? FeePerThirtyMinutes { get; set; }
        public decimal? FeePerDay { get; set; }

        public string StationIds { get; set; }
    }
    public class ReservationPaymentCheckModel
    {
        [StoredProcAttributes.Name("ReservationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public Int64 ReservationId { get; set; }

        [StoredProcAttributes.Name("IsPaid")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public bool IsPaid { get; set; }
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
    public class MyReservationModel
    {
        [StoredProcAttributes.Name("StartDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime StartDate { get; set; }

        [StoredProcAttributes.Name("EndDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime EndDate { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("LocationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? LocationId { get; set; }

        [StoredProcAttributes.Name("ReservedBy")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int ReservedBy { get; set; }
    }
    public class ReservationDetailResponse
    {
        public string Title { get; set; }
        public string StationName { get; set; }
        public string Timezone { get; set; }
        public string TimezoneShortName { get; set; }
        public DateTime StartDate { get; set; }
        public DateTime EndDate { get; set; }
        public decimal ReservationCharge { get; set; }

        public DateTime ChargedOn { get; set; }
        public decimal ChargingAmount { get; set; }
    }
    public class ReservationPaymentTotalResponse
    {
        public decimal? TransactionFee { get; set; }
        public decimal? CreditCardFee { get; set; }
        public decimal? TotalAmountBeforDiscount { get; set; }
        public decimal? TotalAmount { get; set; }
        public decimal? Discount { get; set; }
        public string ConfirmationCode { get; set; }
        public string MaskedCreditCardNumber { get; set; }
        public DateTime? PaidDate { get; set; }
        public string CardType { get; set; }
    }
    public class ReservationSuccessResponseModel
    {
        public List<ReservationDetailResponse> ReservationDetailResponse { get; set; }
        public ReservationPaymentTotalResponse ReservationPaymentTotalResponse { get; set; }
    }
    public class ReservedByLookupModel
    {
        public int UserId { get; set; }
        public string Username { get; set; }
    }

    public class ReservationModel
    {

        [StoredProcAttributes.Name("ReservationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public Int64? ReservationId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("RequestId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? RequestId { get; set; }

        [StoredProcAttributes.Name("Title")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Title { get; set; }

        [StoredProcAttributes.Name("TimeZone")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string TimeZone { get; set; }

        [StoredProcAttributes.Name("ReservationTypeId")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public int? ReservationTypeId { get; set; }

        [StoredProcAttributes.Name("Description")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Description { get; set; }

        [StoredProcAttributes.Name("ReservedBy")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int ReservedBy { get; set; }

        [StoredProcAttributes.Name("GroupId")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string GroupId { get; set; }

        [StoredProcAttributes.Name("ReservationDatesXML")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ReservationDatesXML { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryId")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
        public string ReturnPrimaryId { get; set; }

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
    //public class ReservationBookAndPayModelV2
    //{

    //    [StoredProcAttributes.Name("ReservationId")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
    //    public Int64? ReservationId { get; set; }

    //    [StoredProcAttributes.Name("StationId")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
    //    public Int64 StationId { get; set; }

    //    [StoredProcAttributes.Name("OrganizationId")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.Int)]
    //    public int OrganizationId { get; set; }

    //    [StoredProcAttributes.Name("ReservedBy")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.Int)]
    //    public int ReservedBy { get; set; }

    //    [StoredProcAttributes.Name("ReservationTypeId")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.Int)]
    //    public int? ReservationTypeId { get; set; }

    //    [StoredProcAttributes.Name("Title")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
    //    public string Title { get; set; }

    //    [StoredProcAttributes.Name("Description")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
    //    public string Description { get; set; }

    //    [StoredProcAttributes.Name("StartDate")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
    //    public DateTime StartDate { get; set; }

    //    [StoredProcAttributes.Name("EndDate")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
    //    public DateTime EndDate { get; set; }

    //    [StoredProcAttributes.Name("TimeZone")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
    //    public string TimeZone { get; set; }

    //    [StoredProcAttributes.Name("IsPaid")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
    //    public bool? IsPaid { get; set; }

    //    [StoredProcAttributes.Name("ReservationPaymentId")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
    //    public int ReservationPaymentId { get; set; }

    //    [StoredProcAttributes.Name("PaidBy")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.Int)]
    //    public int PaidBy { get; set; }

    //    [StoredProcAttributes.Name("Remarks")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
    //    public string Remarks { get; set; }


    //    [StoredProcAttributes.Name("BillingAddressId")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.Int)]
    //    public int BillingAddresssId { get; set; }

    //    [StoredProcAttributes.Name("CardType")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
    //    public string CardType { get; set; }

    //    [StoredProcAttributes.Name("CardName")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
    //    public string CardHolderName { get; set; }

    //    [StoredProcAttributes.Name("CardNumber")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
    //    public string CardNumber { get; set; }

    //    [StoredProcAttributes.Name("MaskedCreditCardNumber")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
    //    public string MaskedCreditCardNumber { get; set; }

    //    [StoredProcAttributes.Name("CardCvv2")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
    //    public string CardCvv2 { get; set; }

    //    [StoredProcAttributes.Name("CardExpirationMonth")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
    //    public string CardExpirationMonth { get; set; }

    //    [StoredProcAttributes.Name("CardExpirationYear")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
    //    public string CardExpirationYear { get; set; }

    //    [StoredProcAttributes.Name("AuthorizationTransactionId")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
    //    public string AuthorizationTransactionId { get; set; }

    //    [StoredProcAttributes.Name("AuthorizationTransactionCode")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
    //    public string AuthorizationTransactionCode { get; set; }

    //    [StoredProcAttributes.Name("AuthorizationTransactionResult")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
    //    public string AuthorizationTransactionResult { get; set; }

    //    [StoredProcAttributes.Name("CaptureTransactionId")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
    //    public string CaptureTransactionId { get; set; }

    //    [StoredProcAttributes.Name("CaptureTransactionResult")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
    //    public string CaptureTransactionResult { get; set; }

    //    [StoredProcAttributes.Name("TransactionFee")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
    //    public decimal TransactionFee { get; set; }

    //    [StoredProcAttributes.Name("CreditCardFee")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
    //    public decimal CreditCardFee { get; set; }

    //    [StoredProcAttributes.Name("CheckoutPrice")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
    //    public decimal CheckoutPrice { get; set; }

    //    [StoredProcAttributes.Name("IsGroupPayment")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
    //    public bool IsGroupPayment { get; set; }

    //    [StoredProcAttributes.Name("IsSettled")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
    //    public bool IsSettled { get; set; }

    //    [StoredProcAttributes.Name("PaymentStatusId")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.Int)]
    //    public int PaymentStatusId { get; set; }

    //    [StoredProcAttributes.Name("PaymentMethodSystemName")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
    //    public string PaymentMethodSystemName { get; set; }

    //    [StoredProcAttributes.Name("PaymentGuid")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
    //    public string PaymentGuid { get; set; }

    //    [StoredProcAttributes.Name("ActionType")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
    //    public string ActionType { get; set; }

    //    [StoredProcAttributes.Name("ReservationDatesXml")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
    //    public string ReservationDatesXml { get; set; }

    //    [StoredProcAttributes.Name("RequestingUserId")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.Int)]
    //    public int RequestingUserId { get; set; }

    //    [StoredProcAttributes.Name("ReturnPrimaryID")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
    //    [StoredProcAttributes.Direction(ParameterDirection.Output)]
    //    [StoredProcAttributes.Size(25)]
    //    public string ReturnPrimaryID { get; set; }

    //    [StoredProcAttributes.Name("MsgType")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
    //    [StoredProcAttributes.Direction(ParameterDirection.Output)]
    //    [StoredProcAttributes.Size(10)]
    //    public string MsgType { get; set; }

    //    [StoredProcAttributes.Name("MsgText")]
    //    [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
    //    [StoredProcAttributes.Direction(ParameterDirection.Output)]
    //    [StoredProcAttributes.Size(200)]
    //    public string MsgText { get; set; }
    //}
    public class ReservationBookAndPayModelV3
    {

        [StoredProcAttributes.Name("ReservationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public Int64? ReservationId { get; set; }

        [StoredProcAttributes.Name("StationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public Int64 StationId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("ReservedBy")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int ReservedBy { get; set; }

        [StoredProcAttributes.Name("ReservationTypeId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? ReservationTypeId { get; set; }

        [StoredProcAttributes.Name("Title")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Title { get; set; }

        [StoredProcAttributes.Name("Description")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Description { get; set; }

        [StoredProcAttributes.Name("TimeZone")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string TimeZone { get; set; }

        [StoredProcAttributes.Name("IsPaid")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsPaid { get; set; }

        [StoredProcAttributes.Name("ReservationPaymentId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public int ReservationPaymentId { get; set; }

        [StoredProcAttributes.Name("Remarks")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Remarks { get; set; }


        [StoredProcAttributes.Name("BillingAddressId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? BillingAddressId { get; set; }

        [StoredProcAttributes.Name("CardId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int CardId { get; set; }

        [StoredProcAttributes.Name("CardType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardType { get; set; }

        [StoredProcAttributes.Name("CardName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardHolderName { get; set; }

        [StoredProcAttributes.Name("CardNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardNumber { get; set; }

        [StoredProcAttributes.Name("MaskedCreditCardNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string MaskedCreditCardNumber { get; set; }

        [StoredProcAttributes.Name("CardCvv2")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardCvv2 { get; set; }

        [StoredProcAttributes.Name("CardExpirationMonth")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardExpirationMonth { get; set; }

        [StoredProcAttributes.Name("CardExpirationYear")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardExpirationYear { get; set; }

        [StoredProcAttributes.Name("AuthorizationTransactionId")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string AuthorizationTransactionId { get; set; }

        [StoredProcAttributes.Name("AuthorizationTransactionCode")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string AuthorizationTransactionCode { get; set; }

        [StoredProcAttributes.Name("AuthorizationTransactionResult")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string AuthorizationTransactionResult { get; set; }

        [StoredProcAttributes.Name("CaptureTransactionId")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CaptureTransactionId { get; set; }

        [StoredProcAttributes.Name("CaptureTransactionResult")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CaptureTransactionResult { get; set; }

        [StoredProcAttributes.Name("CheckoutPrice")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal CheckoutPrice { get; set; }

        [StoredProcAttributes.Name("IsGroupPayment")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool IsGroupPayment { get; set; }

        [StoredProcAttributes.Name("PaymentStatusId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PaymentStatusId { get; set; }

        [StoredProcAttributes.Name("PaymentMethodSystemName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string PaymentMethodSystemName { get; set; }

        [StoredProcAttributes.Name("PaymentGuid")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string PaymentGuid { get; set; }

        [StoredProcAttributes.Name("IsBulkPayment")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool IsBulkPayment { get; set; }
        [StoredProcAttributes.Name("IsEntireLocation")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool IsEntireLocation { get; set; }
        [StoredProcAttributes.Name("IsWholeDay")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool IsWholeDay { get; set; }

        [StoredProcAttributes.Name("CouponCode")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Size(10)]
        public string CouponCode { get; set; }

        [StoredProcAttributes.Name("GroupId")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string GroupId { get; set; }

        [StoredProcAttributes.Name("StationDetailXml")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string StationDetailXml { get; set; }

        [StoredProcAttributes.Name("RequestId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? RequestId { get; set; }

        [StoredProcAttributes.Name("SaveCreditCard")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool SaveCreditCard { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryId")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
        public string ReturnPrimaryId { get; set; }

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
    public class ReservationCancelModel
    {

        [StoredProcAttributes.Name("ReservationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public Int64 ReservationId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("PaymentStatusId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PaymentStatusId { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(200)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(200)]
        public string MsgText { get; set; }
    }
    public class AvailableStationParamModel
    {
        public int OrganizationId { get; set; }
        public DateTime StartDate { get; set; }
        public DateTime EndDate { get; set; }
        public Int64? LocationId { get; set; }
        public string RootUrl { get; set; }
    }
    public class AvailableStations
    {
        public Int64 StationId { get; set; }
        public string StationName { get; set; }
        public string StationTypeName { get; set; }
        public decimal FeePerThirtyMinutes { get; set; }
        public decimal ReservationCharge { get; set; }
        public string Thumbnail { get; set; }
    }

    public class ReservationModificationModel
    {
        [StoredProcAttributes.Name("ReservationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public Int64 ReservationId { get; set; }

        [StoredProcAttributes.Name("StationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public Int64? StationId { get; set; }

        [StoredProcAttributes.Name("Title")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Title { get; set; }

        [StoredProcAttributes.Name("Description")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Description { get; set; }

        [StoredProcAttributes.Name("StartDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime StartDate { get; set; }

        [StoredProcAttributes.Name("EndDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime EndDate { get; set; }

        [StoredProcAttributes.Name("ReservationTypeId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? ReservationTypeId { get; set; }

        [StoredProcAttributes.Name("IsBulkUpdate")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool IsBulkUpdate { get; set; }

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
        [StoredProcAttributes.Size(200)]
        public string MsgText { get; set; }
    }

    #region Reservation Report
    public class ReservationReportFilterModel
    {
        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrganizationId { get; set; }
        [StoredProcAttributes.Name("StartDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime StartDate { get; set; }
        [StoredProcAttributes.Name("EndDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime EndDate { get; set; }
        [StoredProcAttributes.Name("StationTypeId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? StationTypeId { get; set; }
        [StoredProcAttributes.Name("LocationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public Int64? LocationId { get; set; }
        [StoredProcAttributes.Name("StationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public Int64? StationId { get; set; }
        [StoredProcAttributes.Name("Title")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Title { get; set; }
        [StoredProcAttributes.Name("ReservedBy")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? BookedBy { get; set; }

        [StoredProcAttributes.Name("IsSettled")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsSettled { get; set; }
        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("Field")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Field { get; set; }
        [StoredProcAttributes.Name("Dir")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Dir { get; set; }
        [StoredProcAttributes.Name("Pagenumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PageNumber { get; set; }
        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PageSize { get; set; }
        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool ShowAll { get; set; }
    }

    public class ReservationPaymentReport_InputModel
    {
        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("StartDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime StartDate { get; set; }

        [StoredProcAttributes.Name("EndDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime EndDate { get; set; }

        [StoredProcAttributes.Name("IsSettled")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsSettled { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("Title")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Title { get; set; }

        [StoredProcAttributes.Name("PaidByName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string PaidByName { get; set; }

        [StoredProcAttributes.Name("IsSystemRequest")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool IsSystemRequest { get; set; }
    }
    public class ReservationPaymentReportModel
    {
        [StoredProcAttributes.Name("ReservationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public Int64 ReservationId { get; set; }

        [StoredProcAttributes.Name("ReservationPaymentId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public Int64 ReservationPaymentId { get; set; }

        [StoredProcAttributes.Name("ReservationTitle")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ReservationTitle { get; set; }

        [StoredProcAttributes.Name("StartDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime StartDate { get; set; }

        [StoredProcAttributes.Name("EndDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime EndDate { get; set; }

        [StoredProcAttributes.Name("ReservationFee")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal? ReservationFee { get; set; }

        [StoredProcAttributes.Name("TransactionFee")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal? TransactionFee { get; set; }

        [StoredProcAttributes.Name("CreditCardFee")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal? CreditCardFee { get; set; }

        [StoredProcAttributes.Name("DiscountAmount")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal? DiscountAmount { get; set; }

        [StoredProcAttributes.Name("RefundedAmount")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal? RefundedAmount { get; set; }

        [StoredProcAttributes.Name("OrgCommission")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal? OrgCommission { get; set; }

        [StoredProcAttributes.Name("TotalAmount")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal? TotalAmount { get; set; }

        [StoredProcAttributes.Name("PaymentStatusName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string PaymentStatusName { get; set; }

        [StoredProcAttributes.Name("PaymentMethod")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string PaymentMethod { get; set; }

        [StoredProcAttributes.Name("PaidDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? PaidDate { get; set; }

        [StoredProcAttributes.Name("PaidBy")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string PaidBy { get; set; }

        [StoredProcAttributes.Name("PaymentGUID")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string PaymentGUID { get; set; }

        [StoredProcAttributes.Name("IsBulkPayment")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool IsBulkPayment { get; set; }

        [StoredProcAttributes.Name("IsGroupPayment")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool IsGroupPayment { get; set; }

        [StoredProcAttributes.Name("IsEntireLocation")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool IsEntireLocation { get; set; }

        [StoredProcAttributes.Name("IsWholeDay")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool IsWholeDay { get; set; }

        [StoredProcAttributes.Name("GroupId")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string GroupId { get; set; }

        [StoredProcAttributes.Name("BalanceAmt")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal? BalanceAmt { get; set; }

        [StoredProcAttributes.Name("IsSettled")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool IsSettled { get; set; }

    }

    public class ReservationReportResponseModel
    {
        public List<ReservationReportList> ReservationReportList { get; set; }
        public ReservationReportSummary ReservationReportSummary { get; set; }
        public Pagination Pagination { get; set; }
    }
    public class ReservationReportSummary
    {
        public int NoOfReservations { get; set; }
        public double Hours { get; set; }
        public int NoOfCancelledReservation { get; set; }
        public decimal Revenue { get; set; }
    }
    public class ReservationReportList
    {
        public DateTime Date { get; set; }
        public DateTime StartDate { get; set; }
        public DateTime EndDate { get; set; }
        public string Title { get; set; }
        public string StationTypeName { get; set; }
        public string LocationName { get; set; }
        public string StationName { get; set; }
        public string ReservedBy { get; set; }
        public double Hours { get; set; }
        public decimal FeePerThirtyMinutes { get; set; }
        public decimal TotalAmount { get; set; }
        public bool IsSettled { get; set; }
        public bool IsPaid { get; set; }
        public bool Cancelled { get; set; }
    }
    #endregion Reservation Report

    #region Reservation notification message

    public class NotificationUserDetailModel
    {
        public List<OrgAdminUserId> AdminUserIds { get; set; }
        public int ReservedById { get; set; }
        public string ReservedByEmail { get; set; }
        public string ReservedByName { get; set; }
    }
    public class NotificationReservationDetailModel
    {
        public string Location { get; set; }
        public string Title { get; set; }
        public string ActivityArea { get; set; }
        public DateTime StartDate { get; set; }
        public DateTime EndDate { get; set; }
        public string Timezone { get; set; }
    }
    public class NotificationPaymentDetailModel
    {
        public decimal TransactionFee { get; set; }
        public decimal CreditCardFee { get; set; }
        public decimal DiscountAmount { get; set; }
        public decimal ReservationFee { get; set; }
        public DateTime PaymentDate { get; set; }
        public decimal TotalAmount { get; set; }
    }
    public class ReservationNotificationResponseModel
    {
        public ReservationNotificationResponseModel()
        {
            NotificationUserDetailModel = new NotificationUserDetailModel();
            NotificationReservationDetailModel = new List<NotificationReservationDetailModel>();
            NotificationPaymentDetailModel = new NotificationPaymentDetailModel();
        }
        public NotificationUserDetailModel NotificationUserDetailModel { get; set; }
        public List<NotificationReservationDetailModel> NotificationReservationDetailModel { get; set; }
        public NotificationPaymentDetailModel NotificationPaymentDetailModel { get; set; }
    }
    public class ReservationBookedNotification
    {
        public List<OrgAdminUserId> AdminUserIds { get; set; }
        public string Action { get; set; }
        public int UserId { get; set; }
        public string Username { get; set; }
        public string Title { get; set; }
        public string StationName { get; set; }
        public DateTime StartDate { get; set; }
        public DateTime EndDate { get; set; }
    }
    public class ReservationCancelNotification
    {
        public List<OrgAdminUserId> AdminUserIds { get; set; }
        public int UserId { get; set; }
        public string Username { get; set; }
        public string UserEmail { get; set; }
        public string Action { get; set; }
        public string Title { get; set; }
        public string StationName { get; set; }
        public DateTime StartDate { get; set; }
        public DateTime EndDate { get; set; }
    }
    public class ReservationChangeNotification
    {
        public ReservationChangeNotification()
        {
            ChangedValues = new List<ReservationChangedValues>();
        }
        public List<OrgAdminUserId> AdminUserIds { get; set; }
        public int UserId { get; set; }
        public string Username { get; set; }
        public string Action { get; set; }
        public List<ReservationChangedValues> ChangedValues { get; set; }
        public string Title { get; set; }
        public string StationName { get; set; }
    }
    public class ReservationChangedValues
    {
        public string Field { get; set; }
        public string OldValue { get; set; }
        public string NewValue { get; set; }
    }
    public class ReservationPaidNotification
    {
        public List<OrgAdminUserId> AdminUserIds { get; set; }
        public int UserId { get; set; }
        public string Username { get; set; }
        public string StationName { get; set; }
        public string Title { get; set; }
        public DateTime StartDate { get; set; }
        public DateTime EndDate { get; set; }
        public decimal Amount { get; set; }
    }
    public class ReservationConfirmationNotification
    {
        public Int64 ReservationId { get; set; }
        public DateTime ChargedDate { get; set; }
        public int UserId { get; set; }
        public string UserEmail { get; set; }
        public string Username { get; set; }
        public decimal Amount { get; set; }
        public decimal TransactionFee { get; set; }
        public decimal CreditCardFee { get; set; }
        public string Title { get; set; }
        public string StationName { get; set; }
        public DateTime StartDate { get; set; }
        public DateTime EndDate { get; set; }

        public decimal GetTotalAmount()
        {
            return Amount + TransactionFee + CreditCardFee;
        }
    }
    public class ReservationPaymentNotification
    {
        public int CardId { get; set; }
        public string CardType { get; set; }
        public string CardNumber { get; set; }
        public string CardCvv2 { get; set; }
        public string CardHolderName { get; set; }
        public string CardExpirationMonth { get; set; }
        public string CardExpirationYear { get; set; }
        public int BillingAddressId { get; set; }

        public Int64 ReservationId { get; set; }

        public List<OrgAdminUserId> AdminUserIds { get; set; }
        public int UserId { get; set; }
        public string Username { get; set; }
        public string StationName { get; set; }
        public string Title { get; set; }
        public DateTime StartDate { get; set; }
        public DateTime EndDate { get; set; }

        public DateTime BookedDate { get; set; }
        public decimal Amount { get; set; }
        public decimal Discount { get; set; }
        public int OrganizationId { get; set; }
        public decimal TransactionFee { get; set; }
        public decimal CreditCardFee { get; set; }
        public decimal GetTotalAmount()
        {
            return Amount + TransactionFee + CreditCardFee - Discount;
        }
    }

    public class ReservationConfirmation26HrGetModel
    {
        public Int64 ReservationId { get; set; }
        public string GroupId { get; set; }
        public int OrganizationId { get; set; }
        public Int64 LocationId { get; set; }
    }
    public class ReservationAutoPaymentGet
    {
        public Int64 ReservationId { get; set; }
        public DateTime StartDate { get; set; }
        public DateTime EndDate { get; set; }
        public decimal TotalAmount { get; set; }
        public decimal DiscountAmount { get; set; }
        public int BillingAddressId { get; set; }
        public string CardNumber { get; set; }
        public string CardType { get; set; }
        public string CardExpirationMonth { get; set; }
        public string CardExpirationYear { get; set; }
        public string MaskedCreditCardNumber { get; set; }
        public string CardCvv2 { get; set; }
        public string CardHolderName { get; set; }
        public int UserId { get; set; }
        public string Username { get; set; }
        public string UserEmail { get; set; }
        public int OrganizationId { get; set; }
    }
    public class ReservationRequestNotification
    {
        public List<OrgAdminUserId> AdminUserIds { get; set; }
        public string Action { get; set; }
        public string Title { get; set; }
        public int UserId { get; set; }
        public string Username { get; set; }
        public string UserEmail { get; set; }
        public DateTime StartDate { get; set; }
        public DateTime EndDate { get; set; }
        public string StationName { get; set; }
    }
    public class ReservationApproveRejectNotification
    {
        public string Title { get; set; }
        public string StationName { get; set; }
        public DateTime StartDate { get; set; }
        public DateTime EndDate { get; set; }
        public string Action { get; set; }
        public int UserId { get; set; }
        public string Username { get; set; }
        public string UserEmail { get; set; }
    }
    public class ReservationDetailForNotification
    {
        public string StationName { get; set; }
        public DateTime StartDate { get; set; }
        public DateTime EndDate { get; set; }
        public string Title { get; set; }
        public string TimeZone { get; set; }
        public string LocationName { get; set; }
    }
    #endregion Reservation notification message

    #region Request
    public class ReservationRequestModel
    {
        [StoredProcAttributes.Name("RequestId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? RequestId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("Title")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Title { get; set; }

        [StoredProcAttributes.Name("TimeZone")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string TimeZone { get; set; }

        [StoredProcAttributes.Name("ReservationTypeId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int ReservationTypeId { get; set; }

        [StoredProcAttributes.Name("Description")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Description { get; set; }

        [StoredProcAttributes.Name("ReservedBy")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int ReservedBy { get; set; }

        [StoredProcAttributes.Name("RequestStatus")]
        [StoredProcAttributes.ParameterType(SqlDbType.TinyInt)]
        public Int16 RequestStatus { get; set; }

        [StoredProcAttributes.Name("GroupId")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string GroupId { get; set; }

        [StoredProcAttributes.Name("ReservationDatesXML")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ReservationDatesXML { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryId")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
        public string ReturnPrimaryId { get; set; }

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
    public class ReservationRequestDetailModel
    {
        private string _requestStatusName;
        public int RequestId { get; set; }
        public int OrganizationId { get; set; }
        public RequestStatus RequestStatus { get; set; }
        public string StationName { get; set; }
        public int ReservedBy { get; set; }
        public string RequestedByName { get; set; }
        public string Timezone { get; set; }
        public string ReservationTypeName { get; set; }
        public string Title { get; set; }
        public string Description { get; set; }
        public DateTime StartDate { get; set; }
        public DateTime EndDate { get; set; }
        public string UserEmail { get; set; }
        public decimal ReservationFee { get; set; }
        public string RequestStatusName
        {
            get { return RequestStatus.ToString(); }
            set { _requestStatusName = value; }
        }
    }
    public class ReservationApproveRejectModel
    {
        [StoredProcAttributes.Name("RequestId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestId { get; set; }

        [StoredProcAttributes.Name("RequestStatus")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestStatus { get; set; }

        [StoredProcAttributes.Name("ApprovedBy")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int ApprovedBy { get; set; }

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
    public class ReservationApprovalListGet
    {
        private string _openingHour;
        private string _closingHour;
        private string _requestStatusName;

        //Station Related
        public string StationName { get; set; }
        public string Thumbnail { get; set; }
        public decimal FeePerThirtyMinutes { get; set; }
        public string OpeningHour
        {
            get
            {
                return !string.IsNullOrEmpty(_openingHour) ? DateTime.Parse(_openingHour).ToString("hh:mm tt") : "";
            }
            set { _openingHour = value; }
        }
        public string ClosingHour
        {
            get
            {
                return !string.IsNullOrEmpty(_closingHour) ? DateTime.Parse(_closingHour).ToString("hh:mm tt") : "";
            }
            set { _closingHour = value; }
        }
        public string Timezone { get; set; }
        public string TimezoneShortName { get; set; }

        public string LocationName { get; set; }
        public string OrganizationName { get; set; }

        public int RequestId { get; set; }
        public RequestStatus RequestStatus { get; set; }
        public DateTime RequestDate { get; set; }
        public string RequestedByName { get; set; }

        public string GroupId { get; set; }
        public string ReservationTypeName { get; set; }
        public string Title { get; set; }
        public string Description { get; set; }
        public DateTime StartDate { get; set; }
        public DateTime EndDate { get; set; }
        public decimal ReservationFee { get; set; }
        public string RequestStatusName
        {
            get { return RequestStatus.ToString(); }
            set { _requestStatusName = value; }
        }
    }
    public enum RequestStatus
    {
        Pending = 1,
        Approved = 2,
        Rejected = 3
    }
    #endregion Request

    #region Settings
    public class ReservationSettingDisplayModel
    {
        public int SettingId { get; set; }
        public string SettingName { get; set; }
        public bool? Value { get; set; }
        public bool? ShowFacilityInPulbicProfile { get; set; }

    }
    public class OrgPaymentSettingByPPN
    {
        public int OrgPaymentSettingByPPNId { get; set; }
        public int OrganizationId { get; set; }
        public bool? EnableLicenseFee { get; set; }
        public bool? EnableOrgMembershipFee { get; set; }
        public bool? EnableEventFee { get; set; }
        public bool? EnableStationReservation { get; set; }
        public bool? EnableCashNCheque { get; set; }

    }
    public class ReservationSettingModel
    {

        [StoredProcAttributes.Name("SettingId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? SettingId { get; set; }

        [StoredProcAttributes.Name("SettingName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string SettingName { get; set; }

        [StoredProcAttributes.Name("DisplayName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string DisplayName { get; set; }

        [StoredProcAttributes.Name("Value")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public bool Value { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("ShowFacilityInPulbicProfile ")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool ShowFacilityInPulbicProfile { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryId")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
        public string ReturnPrimaryId { get; set; }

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
    #endregion Settings

    #region Discount
    public class ReservationDiscountModel
    {
        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("CouponCode")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CouponCode { get; set; }

        [StoredProcAttributes.Name("Amount")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal Amount { get; set; }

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
    public class ReservationDiscountResponseModel
    {
        public decimal DiscountAmount { get; set; }
        public decimal ReservationChargeBeforeDiscount { get; set; }
        public decimal ReservationCharge { get; set; }
        public decimal TransactionFee { get; set; }
        public decimal CreditCardFee { get; set; }
        public decimal TotalAmount { get; set; }
    }
    #endregion Discount

    #region Reservation Failure Log
    public class ReservationFailureLog
    {
        [StoredProcAttributes.Name("LogId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? LogId { get; set; }

        [StoredProcAttributes.Name("ReservationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public Int64 ReservationId { get; set; }

        [StoredProcAttributes.Name("Reason")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Reason { get; set; }

        [StoredProcAttributes.Name("ProcessedBy")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int ProcessedBy { get; set; }

        [StoredProcAttributes.Name("CardNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardNumber { get; set; }
    }
    #endregion Reservation failure log

    #region Reservation Email
    public class ReservationEmailResponseModel
    {
        public ReservationEmailResponseModel()
        {
            ReservationEmailModel = new ReservationEmailModel();
            ReservationDetailForEmail = new List<ReservationDetailEmailModel>();
            ReservationPaymentEmailModel = new ReservationPaymentEmailModel();
        }
        public ReservationEmailModel ReservationEmailModel { get; set; }
        public List<ReservationDetailEmailModel> ReservationDetailForEmail { get; set; }
        public ReservationPaymentEmailModel ReservationPaymentEmailModel { get; set; }
        public bool? IsRefundCase { get; set; }
    }
    public class ReservationEmailModel
    {
        public ReservationEmailModel()
        {
            this.AdminUserIds = new List<OrgAdminUserId>();
        }
        public int OrganizationId { get; set; }
        public string Title { get; set; }
        public string LocationName { get; set; }
        public int ReservedById { get; set; }
        public string ReservedByName { get; set; }
        public string ReservedByEmail { get; set; }
        public List<OrgAdminUserId> AdminUserIds { get; set; }
        public string RequestStatus { get; set; }
        public string Reason { get; set; }
        public bool? AdminNotification { get; set; }
        public bool? UserNotification { get; set; }
    }
    public class ReservationDetailEmailModel
    {
        public string StationName { get; set; }
        public string Title { get; set; }
        public string LocationName { get; set; }
        public string Timezone { get; set; }
        public DateTime StartDate { get; set; }
        public DateTime EndDate { get; set; }
        public Nullable<DateTime> OldStartDate { get; set; }
        public Nullable<DateTime> OldEndDate { get; set; }
    }
    public class ReservationPaymentEmailModel
    {
        public decimal? TransactionFee { get; set; }
        public decimal? CreditCardFee { get; set; }
        public decimal? TotalAmount { get; set; }
        public decimal? Discount { get; set; }
        public string ConfirmationCode { get; set; }
        public string MaskedCreditCardNumber { get; set; }
        public string CardType { get; set; }
        public bool IsPaid { get; set; }
        public DateTime? PaymentDate { get; set; }
        public decimal? CurrentRefundedAmount { get; set; }
    }
    #endregion Reservation Email

    public class ReservePublicStationModel
    {
        [StoredProcAttributes.Name("StationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public Int64 StationId { get; set; }
        
        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int UserId { get; set; }

        [StoredProcAttributes.Name("RootUrl")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string RootUrl { get; set; }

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

        [StoredProcAttributes.Name("LookupJSON")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(20000)]
        public string LookupJSON { get; set; }

        [StoredProcAttributes.Name("IsSuperUser")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(1)]
        public bool IsSuperUser { get; set; }
    }
    public class ReservationPayableAmountGetModel {
        public Int64 ReservationId { get; set; }
        public string GroupId { get; set; }
        public decimal ReservationFee { get; set; }
        public decimal TransactionFee { get; set; }
        public decimal CreditCardFee { get; set; }
        public decimal DiscountAmount { get; set; }
        public decimal TotalAmount { get; set; }
    }

    public class ReservationModelV4
    {
        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("ReservationDateXML")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ReservationDateXML { get; set; }

        [StoredProcAttributes.Name("TimeZone")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string TimeZone { get; set; }

        [StoredProcAttributes.Name("ReservationTypeId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? ReservationTypeId { get; set; }

        [StoredProcAttributes.Name("ReservationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public Int64? ReservationId { get; set; }

        [StoredProcAttributes.Name("GroupId")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string GroupId { get; set; }

        [StoredProcAttributes.Name("RequestId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? RequestId { get; set; }

        [StoredProcAttributes.Name("Title")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Title { get; set; }

        [StoredProcAttributes.Name("Description")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Description { get; set; }

        [StoredProcAttributes.Name("IsPaid")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsPaid { get; set; }

        [StoredProcAttributes.Name("IsBulkPayment")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool IsBulkPayment { get; set; }
        [StoredProcAttributes.Name("IsEntireLocation")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool IsEntireLocation { get; set; }
        [StoredProcAttributes.Name("IsWholeDay")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool IsWholeDay { get; set; }

        [StoredProcAttributes.Name("ReservedBy")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int ReservedBy { get; set; }

        [StoredProcAttributes.Name("CouponCode")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Size(10)]
        public string CouponCode { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryId")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
        public string ReturnPrimaryId { get; set; }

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
    public class ReservationPaymentModelV4 {
        [StoredProcAttributes.Name("ReservationPaymentId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int ReservationPaymentId { get; set; }

        [StoredProcAttributes.Name("ReservationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public Int64? ReservationId { get; set; }

        [StoredProcAttributes.Name("GroupId")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string GroupId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("PaymentStatusId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PaymentStatusId { get; set; }

        [StoredProcAttributes.Name("PaymentMethodSystemName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string PaymentMethodSystemName { get; set; }

        [StoredProcAttributes.Name("BillingAddressId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? BillingAddressId { get; set; }

        [StoredProcAttributes.Name("CardId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int CardId { get; set; }

        [StoredProcAttributes.Name("CardType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardType { get; set; }

        [StoredProcAttributes.Name("CardName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardHolderName { get; set; }

        [StoredProcAttributes.Name("CardNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardNumber { get; set; }

        [StoredProcAttributes.Name("MaskedCreditCardNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string MaskedCreditCardNumber { get; set; }

        [StoredProcAttributes.Name("CardCvv2")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardCvv2 { get; set; }

        [StoredProcAttributes.Name("CardExpirationMonth")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardExpirationMonth { get; set; }

        [StoredProcAttributes.Name("CardExpirationYear")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardExpirationYear { get; set; }

        [StoredProcAttributes.Name("AuthorizationTransactionId")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string AuthorizationTransactionId { get; set; }

        [StoredProcAttributes.Name("AuthorizationTransactionCode")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string AuthorizationTransactionCode { get; set; }

        [StoredProcAttributes.Name("AuthorizationTransactionResult")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string AuthorizationTransactionResult { get; set; }

        [StoredProcAttributes.Name("CaptureTransactionId")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CaptureTransactionId { get; set; }

        [StoredProcAttributes.Name("CaptureTransactionResult")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CaptureTransactionResult { get; set; }

        [StoredProcAttributes.Name("PaymentGuid")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string PaymentGuid { get; set; }

        [StoredProcAttributes.Name("ReservationFee")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal ReservationFee { get; set; }
        [StoredProcAttributes.Name("TransactionFee")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal TransactionFee { get; set; }
        [StoredProcAttributes.Name("CreditCardFee")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal CreditCardFee { get; set; }
        [StoredProcAttributes.Name("TotalAmount")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal TotalAmount { get; set; }
        [StoredProcAttributes.Name("DiscountAmount")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal DiscountAmount { get; set; }

        [StoredProcAttributes.Name("Remarks")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Remarks { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryId")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
        public string ReturnPrimaryId { get; set; }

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

    public class PaymentSettlementModel
    {
        [StoredProcAttributes.Name("PaymentIds")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string PaymentIds { get; set; }

        [StoredProcAttributes.Name("ModuleName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ModuleName { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("Amount")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal Amount { get; set; }

        [StoredProcAttributes.Name("ReferenceFile")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ReferenceFile { get; set; }

        [StoredProcAttributes.Name("ReferenceFileCode")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ReferenceFileCode { get; set; }


        [StoredProcAttributes.Name("PaidDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime PaidDate { get; set; }

        [StoredProcAttributes.Name("PaidBy")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PaidBy { get; set; }

        [StoredProcAttributes.Name("PaymentType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string PaymentType { get; set; }

        [StoredProcAttributes.Name("TransactionNo")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string TransactionNo { get; set; }

        [StoredProcAttributes.Name("BankName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string BankName { get; set; }

        [StoredProcAttributes.Name("AccountName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string AccountName { get; set; }

        [StoredProcAttributes.Name("BankBranchAddress")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string BankBranchAddress { get; set; }

        [StoredProcAttributes.Name("AccountNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string AccountNumber { get; set; }

        [StoredProcAttributes.Name("PaymentStatusId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PaymentStatusId { get; set; }

        [StoredProcAttributes.Name("RefundedAmount")]
        [StoredProcAttributes.ParameterType(SqlDbType.Money)]
        public decimal RefundedAmount { get; set; }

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
        [StoredProcAttributes.Size(200)]
        public string MsgText { get; set; }
    }

    public class ReservationRefundModel {
        [StoredProcAttributes.Name("ReservationPaymentGuid")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ReservationPaymentGuid { get; set; }

        [StoredProcAttributes.Name("ReservationIds")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ReservationIds { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public Int64 OrganizationId { get; set; }

        [StoredProcAttributes.Name("Amount")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal Amount { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(200)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(200)]
        public string MsgText { get; set; }
    }

    public class ReservationRefundPayment_SpInputModel
    {
        [StoredProcAttributes.Name("PaymentGuid")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string PaymentGuid { get; set; }

        [StoredProcAttributes.Name("ReservationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public Int64 ReservationId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public Int64 OrganizationId { get; set; }

        [StoredProcAttributes.Name("RefundAmount")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal RefundAmount { get; set; }

        [StoredProcAttributes.Name("IsSeriesRefund")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool IsSeriesRefund { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(200)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(200)]
        public string MsgText { get; set; }
    }

    public class ReservationRefundCheck_SpInputModel
    {
        [StoredProcAttributes.Name("PaymentGUID")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string PaymentGUID { get; set; }

        [StoredProcAttributes.Name("ReservationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public Int64 ReservationId { get; set; }

        [StoredProcAttributes.Name("IsGroupRefund")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool IsGroupRefund { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(20)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(200)]
        public string MsgText { get; set; }
    }

    public class ReservationRefundDetailCheck_SpOutputModel
    {
        public ReservationSummaryCheckModel ReservationSummaryCheckModel { get; set; }
        public List<ReservationDetailCheckModel> ReservationDetailCheckModel { get; set; }

    }

    public class ReservationDetailCheckModel
    {
        public Int64 ReservationId { get; set; }
        public string StationName { get; set; }
        public decimal? ReservationFee { get; set; }
        public DateTime? StartDate { get; set; }
        public DateTime? EndDate { get; set; }
    }

    public class ReservationSummaryCheckModel
    {
        public decimal? MaxRefundAmount { get; set; }
        //public Int64 ReservationId { get; set; }
        //public string PaymentGuid { get; set; }
    }

    public class ReservationNotification_SpInputModel
    {
        [StoredProcAttributes.Name("NotificationCode")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string NotificationCode { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("ReservationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public Int64? ReservationId { get; set; }

        [StoredProcAttributes.Name("ForAdmin")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool ForAdmin { get; set; }

    }
}
