using ExpressiveAnnotations.Attributes;
using PPN.Entities.StoredProcedures.Models.Reservation;
using PPN.Entities.StoredProcedures.Models.Scheduler;
using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Web;

namespace PPN.API.ViewModel.Reservation
{
    public class ReservationPayOnlyViewModel
    {
        public Int64 ReservationId { get; set; }
        //public int? ReservationPaymentId { get; set; }
        //public int? PaidBy { get; set; }
        public string Remarks { get; set; }

        public int? CardId { get; set; }

        [RequiredIf(@" CardId == null || CardId == 0", ErrorMessage = "Billing Address is required.")]
        public int? BillingAddressId { get; set; }
        public string CardType { get; set; }

        [RequiredIf(@"CardId == null || CardId == 0", ErrorMessage = "Card holder's name is required.")]
        public string CardHolderName { get; set; }

        [RequiredIf(@"CardId == null || CardId == 0", ErrorMessage = "Card number is required.")]
        public string CardNumber { get; set; }

        [RequiredIf(@"CardId == null || CardId == 0", ErrorMessage = "CardCvv2 is required.")]
        public string CardCvv2 { get; set; }

         [RequiredIf(@"CardId == null || CardId == 0", ErrorMessage = "Card expiration month is required.")]
        public string CardExpirationMonth { get; set; }

        [RequiredIf(@"CardId == null || CardId == 0", ErrorMessage = "Card expiration year is required.")]
        public string CardExpirationYear { get; set; }
        public decimal TotalAmount { get; set; }

        public string CouponCode { get; set; }

        //for bulk payment 
        public string ReservationIdCsv { get; set; }
    }
    public class ReservationParamViewModel
    {
        public int OrganizationId { get; set; }
        public int LocationId { get; set; }
        public DateTime? StartDate { get; set; }
        public DateTime? EndDate { get; set; }
        public string ReservationStatus { get; set; }
        public string UserTimeZoneOffset { get; set; }
        public string StationIds { get; set; }
        public int? StationTypeId { get; set; }
    }
    public class ListViewModel {
        public ListViewModel()
        {
            RecurringDates = new List<RecurringEventDates>();
        }
        public Int64 StationId { get; set; }
        public Int64 ReservationId { get; set; }
        
        [AssertThat("StartDate < EndDate", ErrorMessage = "Reservation end time must be greater than reservation start time.")]
        [AssertThat("StartDate.Day == EndDate.Day", ErrorMessage = "Reservation must be done with in the same day.")]
        public DateTime StartDate { get; set; }
        public DateTime EndDate { get; set; }
        public string RecurrenceRule { get; set; }
        public List<RecurringEventDates> RecurringDates { get; set; }
    }
    public class LocationAvailabilityViewModel
    {
        public LocationAvailabilityViewModel()
        {
            ReservationDatesForLocation = new List<ListViewModel>();
        }
        public Int64? LocationId { get; set; }
        public bool? WholeDay { get; set; }
        public bool? IsEntireLocation { get; set; }
        public List<ListViewModel> ReservationDatesForLocation { get; set; }
    }
    // Given the parameters will validate dates for availablility
    public class ReservationAvailabilityViewModel : IValidatableObject
    {
        public Int64? ReservationId { get; set; }
        public int StationId { get; set; }
        public string RecurrenceRule { get; set; }
        public DateTime StartDate { get; set; }
        public DateTime EndDate { get; set; }
        public bool? IsRequest { get; set; }

        public IEnumerable<ValidationResult> Validate(ValidationContext validationContext)
        {
            if (EndDate < StartDate)
            {
                yield return new ValidationResult("Reservation end time must be greater than reservation start time.", new[] { "TimeMismatch!" });
            }

            if (EndDate.Day > StartDate.Day)
            {
                yield return new ValidationResult("Reservation must be done with in the same day.", new[] { "Invalid!" });
            }
        }
    }
    public class MyReservationViewModel
    {
        public DateTime? StartDate { get; set; }
        public DateTime? EndDate { get; set; }
        public int OrganizationId { get; set; }
        public int? LocationId { get; set; }
    }
    public class ReservationViewModel
    {
        public Int64? ReservationId { get; set; }
        public int OrganizationId { get; set; }
        public int? RequestId { get; set; }

        [Required(ErrorMessage = "Title is required.")]
        public string Title { get; set; }
        [Required(ErrorMessage = "Timezone is required.")]
        public string TimeZone { get; set; }

        [Required(ErrorMessage = "Reservation Type is required.")]
        public int ReservationTypeId { get; set; }
        public string Description { get; set; }
        public List<ReservationDateListViewModel> ReservationDateList { get; set; }
    }
    public class ReservationBookAndPayViewModelV2
    {
        public Int64? ReservationId { get; set; }
        public int OrganizationId { get; set; }

        [Required(ErrorMessage = "Title is required.")]
        public string Title { get; set; }
        public string TimeZone { get; set; }
        public int? ReservationTypeId { get; set; }
        public string Description { get; set; }
        public string Remarks { get; set; }

        public int? CardId { get; set; }
        [RequiredIf(@" CardId == null || CardId == 0", ErrorMessage = "Billing Address is required.")]
        public int? BillingAddressId { get; set; }
        public string CardType { get; set; }
        [RequiredIf(@"CardId == null || CardId == 0", ErrorMessage = "Card holder's name is required.")]
        public string CardHolderName { get; set; }
        [RequiredIf(@"CardId == null || CardId == 0", ErrorMessage = "Card number is required.")]
        public string CardNumber { get; set; }
        [RequiredIf(@"CardId == null || CardId == 0", ErrorMessage = "CardCvv2 is required.")]
        public string CardCvv2 { get; set; }
        [RequiredIf(@"CardId == null || CardId == 0", ErrorMessage = "Card expiration month is required.")]
        public string CardExpirationMonth { get; set; }
        [RequiredIf(@"CardId == null || CardId == 0", ErrorMessage = "Card expiration year is required.")]
        public string CardExpirationYear { get; set; }
        public decimal TotalAmount { get; set; }
        public bool? SaveCreditCard { get; set; }
        public string CouponCode { get; set; }
        public List<ReservationDateListViewModel> ReservationDateList { get; set; }
    }
    public class ReservationBookAndPayViewModelV3
    {
        public Int64? ReservationId { get; set; }
        public int OrganizationId { get; set; }

        [Required(ErrorMessage = "Title is required.")]
        public string Title { get; set; }
        public string TimeZone { get; set; }
        public int? ReservationTypeId { get; set; }
        public string Description { get; set; }
        public string Remarks { get; set; }

        public int? CardId { get; set; }
        [RequiredIf(@"(CardId == null || CardId == 0) && TotalAmount > 0", ErrorMessage = "Billing Address is required.")]
        public int? BillingAddressId { get; set; }
        public string CardType { get; set; }
        [RequiredIf(@"(CardId == null || CardId == 0) && TotalAmount > 0", ErrorMessage = "Card holder name is required.")]
        public string CardHolderName { get; set; }
        [RequiredIf(@"(CardId == null || CardId == 0) && TotalAmount > 0", ErrorMessage = "Card number is required.")]
        public string CardNumber { get; set; }
        [RequiredIf(@"(CardId == null || CardId == 0) && TotalAmount > 0", ErrorMessage = "CardCvv2 is required.")]
        public string CardCvv2 { get; set; }
        [RequiredIf(@"(CardId == null || CardId == 0) && TotalAmount > 0", ErrorMessage = "Card expiration month is required.")]
        public string CardExpirationMonth { get; set; }
        [RequiredIf(@"(CardId == null || CardId == 0) && TotalAmount > 0", ErrorMessage = "Card expiration year is required.")]
        public string CardExpirationYear { get; set; }
        public decimal TotalAmount { get; set; }
        public bool? SaveCreditCard { get; set; }

        public bool IsEntireLocation { get; set; }
        public bool IsBulkPayment { get; set; }
        public bool IsWholeDay { get; set; }
        public string CouponCode { get; set; }
        public int? RequestID { get; set; }
        public List<ReservationDateListViewModel> ReservationDateList { get; set; }
    }

    public class ReservationDateListViewModel
    {
        public Int64 StationId { get; set; }

        [Required(ErrorMessage = "Start date is required.")]
        [AssertThat("StartDate < EndDate", ErrorMessage = "The End date must be greater than the Start date.")]
        [AssertThat("StartDate.Day == EndDate.Day", ErrorMessage = "Reservation must be done with in the same day.")]
        public DateTime StartDate { get; set; }

        [Required(ErrorMessage = "End date is required")]
        public DateTime EndDate { get; set; }
        public decimal ReservationCharge { get; set; }
    }

    /// <summary>
    /// When Checking availability of a station
    /// If the station is not available for that 
    /// specific time check for alternate station
    /// for reservation.
    /// </summary>
    public class AvailableStationParamViewModel : IValidatableObject
    {
        public int OrganizationId { get; set; }
        [Required(ErrorMessage = "Start Date is required.")]
        public DateTime StartDate { get; set; }
        [Required(ErrorMessage = "End Date is required")]
        public DateTime EndDate { get; set; }
        public Int64? LocationId { get; set; }

        public IEnumerable<ValidationResult> Validate(ValidationContext validationContext)
        {
            if (EndDate < StartDate)
            {
                yield return new ValidationResult("Reservation end time must be greater than reservation start time.", new[] { "TimeMismatch!" });
            }

            if (EndDate.Day > StartDate.Day)
            {
                yield return new ValidationResult("Reservation must be done with in the same day.", new[] { "Invalid!" });
            }
        }
    }

    #region Report
    public class ReservationReportFilterViewModel
    {
        [Required(ErrorMessage = "Organization is required")]
        public int OrganizationId { get; set; }
        public DateTime? StartDate { get; set; }
        public DateTime? EndDate { get; set; }
        public int? StationTypeId { get; set; }
        public Int64? LocationId { get; set; }
        public Int64? StationId { get; set; }
        public string Title { get; set; }
        public int? BookedBy { get; set; }
        public bool? IsSettled { get; set; }
        public string Field { get; set; }
        public string Dir { get; set; }
        public int? PageNumber { get; set; }
        public int? PageSize { get; set; }
        public bool? ShowAll { get; set; }
    }
    #endregion Report

    #region Reservation Request
    public class ReservationRequestViewModel
    {
        //public ReservationRequestViewModel()
        //{
        //    ReservationCreditCardModel = new ReservationCreditCardViewModel();
        //}
        public int? RequestId { get; set; }
        public int OrganizationId { get; set; }

        [Required(ErrorMessage = "Title is required.")]
        public string Title { get; set; }
        [Required(ErrorMessage = "Timezone is required.")]
        public string TimeZone { get; set; }

        [Required(ErrorMessage = "Reservation Type is required.")]
        public int ReservationTypeId { get; set; }
        public string Description { get; set; }
        public List<ReservationDateListViewModel> ReservationDateList { get; set; }
        //public ReservationCreditCardViewModel ReservationCreditCardModel { get; set; }
    }

    public class ReservationApproveRejectViewModel
    {
        public int RequestId { get; set; }
        public int RequestStatus { get; set; }
    }
    #endregion Reservation Request

    #region ReservationSettings
    public class ReservationSettingViewModel
    {
        public int? SettingId { get; set; }
        [Required(ErrorMessage = "Setting name is required.")]
        public string SettingName { get; set; }
        public string DisplayName { get; set; }
        public bool? Value { get; set; }
        [Required(ErrorMessage = "Organization is required.")]
        public int OrganizationId { get; set; }
        public bool ShowFacilityInPulbicProfile { get; set; }
    }
    #endregion ReservationSettings

    #region Discount
    public class ReservationDiscountViewModel
    {
        public int OrganizationId { get; set; }
        public string CouponCode { get; set; }
        public decimal Amount { get; set; }
    }
    #endregion Discount

    public class ReservationCreditCardViewModel
    {
        public int? CardId { get; set; }
        [RequiredIf("CardId == null || CardId == 0", ErrorMessage = "Card holder's name is required.")]
        public string CardHolderName { get; set; }
        [RequiredIf(@"CardId == null || CardId == 0", ErrorMessage = "Card number is required.")]
        public string CardNumber { get; set; }
        [RequiredIf(@"CardId == null || CardId == 0", ErrorMessage = "CardCvv2 is required.")]
        public string CardCvv2 { get; set; }
        public string UserId { get; set; }
        [RequiredIf(@"CardId == null || CardId == 0", ErrorMessage = "Card expiration month is required.")]
        public string CardExpirationMonth { get; set; }
        [RequiredIf(@"CardId == null || CardId == 0", ErrorMessage = "Card expiration year is required.")]
        public string CardExpirationYear { get; set; }
        public string CardType { get; set; }
        [RequiredIf(@" CardId == null || CardId == 0", ErrorMessage = "Billing Address is required.")]
        public int? BillingAddressId { get; set; }
        public int? OrganizationId { get; set; }
    }

    public class ReservationModificationViewModel {
        public Int64 ReservationId { get; set; }
        public string Title { get; set; }
        public string Description { get; set; }
        public DateTime StartDate { get; set; }
        public DateTime EndDate { get; set; }
        public Int64? StationId { get; set; }
        public int? ReservationTypeId { get; set; }
        public bool IsBulkUpdate { get; set; }
    }

    public class ReservationPaymentReport_InputViewModel
    {
        [Required(ErrorMessage = "Organization is required.")]
        public int OrganizationId { get; set; }

        [Required(ErrorMessage = "Start date is required.")]
        public DateTime StartDate { get; set; }

        [Required(ErrorMessage = "End date is required.")]
        public DateTime EndDate { get; set; }

        public bool? IsSettled { get; set; }
    }

    public class ReservePublicStationViewModel
    {
        public Int64 StationId { get; set; }
    }

    public class ReservationRefundViewModel {
        public string ReservationPaymentGuid { get; set; }
        public string ReservationIds { get; set; }
        public decimal Amount  { get; set; }
        public int OrganizationId { get; set; }
    }

    public class ReservationRefundCheckViewModel
    {
        public string PaymentGuid { get; set; }
        public Int64 ReservationId { get; set; }
        public bool IsGroupRefund { get; set; }
    }

    public class ReservationRefundCancelViewModel
    {
        public string PaymentGuid { get; set; }
        public Int64 ReservationId { get; set; }
        public decimal? RefundAmount { get; set; }
        public bool IsGroupRefund { get; set; }
        public int? OrganizationId { get; set; }
    }
}