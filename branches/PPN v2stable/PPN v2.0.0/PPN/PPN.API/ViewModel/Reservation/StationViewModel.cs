using PPN.Entities.StoredProcedures.Models.Lookup;
using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Web;

namespace PPN.API.ViewModel.Reservation
{
    public enum SearchByFilter
    {
        Location = 1,
        Station = 2
    }

    /// <summary>
    /// Input parameters for Station Creation and Modification.
    /// </summary>
    public class StationViewModel : IValidatableObject
    {
        public Int64 StationId { get; set; }
        [Required(ErrorMessage = "Station name is required.")]
        [Display(Name = "Station")]
        public string StationName { get; set; }
        [Required(ErrorMessage = "Location is required.")]
        public Int64 LocationId { get; set; }
        [Required(ErrorMessage = "Opening hour is required.")]
        [Display(Name = "Opening hour")]
        public string OpeningHour { get; set; }
        [Required(ErrorMessage = "Closing hour is required.")]
        [Display(Name = "Closing hour")]
        public string ClosingHour { get; set; }

        [Display(Name = "Timezone")]
        public string StationTimeZone { get; set; }
        public int? StationTypeId { get; set; }
        [Required(AllowEmptyStrings = false, ErrorMessage = "Fee per thirty minutes is required.")]
        [Display(Name = "Fee per thirty minutes")]
        public decimal FeePerThirtyMinutes { get; set; }
        public string Description { get; set; }
        public string ImageFile { get; set; }
        public bool? IsPublic { get; set; }
        public bool? IsActive { get; set; }
        [Required(ErrorMessage = "Organization is required.")]
        public int OrganizationId { get; set; }
        public bool? StationImageRemove { get; set; }

        public IEnumerable<ValidationResult> Validate(ValidationContext validationContext)
        {
            if (DateTime.Parse(OpeningHour) > DateTime.Parse(ClosingHour))
            {
                yield return new ValidationResult("Invalid time.");
            }
        }
    }
    public class StationParamViewModel
    {
        [Display(Name = "Organization")]
        [Required(ErrorMessage = "Invalid Organization")]
        public int OrganizationId { get; set; }
        [Display(Name = "Location")]
        public int LocationId { get; set; }
        public bool? ShowDeleted { get; set; }
        [Display(Name = "Search")]
        public string SearchText { get; set; }
        public int? Page { get; set; }
        public int? PageSize { get; set; }
        public string Field { get; set; }
        public bool? IsPublic { get; set; }
        public string Dir { get; set; }
        public bool? ShowAll { get; set; }
        public bool? IsActive { get; set; }
    }
    public class StationTypeViewModel
    {
        public int StationTypeId { get; set; }
        [Required(ErrorMessage = "Name is required.")]
        public string StationTypeName { get; set; }
    }
}