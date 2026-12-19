using Elmah;
using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Globalization;
using System.Linq;
using System.Web;

namespace PPN.API.ViewModel
{
    public class LocationViewModel : IValidatableObject
    {
        public string ActionType { get; set; }
        public long LocationId { get; set; }
        public long OrganizationId { get; set; }

        [Required]
        public string LocationName { get; set; }
        //public decimal Latitude { get; set; }
        //public decimal Longitude { get; set; }
        public string Notes { get; set; }
        //public string Links { get; set; }

        public string Url { get; set; }
        public string Street1 { get; set; }
        public string Street2 { get; set; }
        public string City { get; set; }
        public int? StateId { get; set; }
        public int? CountryId { get; set; }
        public string ZipCode { get; set; }

        [Required(ErrorMessage = "Timezone is required.")]
        public string TimeZone { get; set; }
        public string OpeningHour { get; set; }
        public string ClosingHour { get; set; }

        public IEnumerable<ValidationResult> Validate(ValidationContext validationContext)
        {
            DateTime _openingHour = new DateTime(), _closingHour = new DateTime();

            try
            {
                if (!string.IsNullOrEmpty(OpeningHour) && !string.IsNullOrEmpty(ClosingHour)) {
                    DateTime.TryParse(OpeningHour, out _openingHour);
                    DateTime.TryParse(ClosingHour, out _closingHour);
                }
            }
            catch (Exception ex){
                ErrorSignal.FromCurrentContext().Raise(ex);
            }
            if (_closingHour < _openingHour)
            {
                yield return new ValidationResult("Reservation end time must be greater than reservation start time.", new[] { "TimeMismatch!" });
            }
            
        }

        public bool? AllowStation { get; set; }
        public decimal? FeePerThirtyMinutes { get; set; }
        public decimal? FeePerDay { get; set; }
    }
}