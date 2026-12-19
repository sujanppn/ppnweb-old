using System;
using System.ComponentModel.DataAnnotations;
using ExpressiveAnnotations.Attributes;

namespace PPN.API.ViewModel
{
    public class PlayerDailyActivityLogUpdateViewModel
    {
        [Required]
        [Display(Name = "Organization")]
        public int? OrgId { get; set; }
        [RequiredIf("PBActivityId == null||PBActivityId<=0",ErrorMessage = "Activity Description is required.")]
        [Display(Name = "Activity Description")]
        public string Description { get; set; }
        [Display(Name = "Duration/Measurement/Repetition")]
        public string MeasurementRep { get; set; }
        public int? Id { get; set; }
        public DateTime? Date { get; set; }
        public int? UserId { get; set; }

        public int? PBActivityId { get; set; }
        public decimal? MeasuredValue1 { get; set; }
        public decimal? MeasuredValue2 { get; set; }
        public decimal? MeasuredValue3 { get; set; }




    }

    public class PlayerDailyActivityLogGetViewModel
    {
        public int? OrgId { get; set; }
        public string Description { get; set; }
        public int? PageNumber { get; set; }
        public int? PageSize { get; set; }
        public int? UserId { get; set; }
    }

}