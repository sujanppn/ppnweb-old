using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Web;

namespace PPN.API.ViewModel.Coach
{
    public class EventCoachCalendarViewModel
    {
        public int OrganizationId { get; set; }
        public Int64 LocationId { get; set; }
        public string LocationName { get; set; }
        public string CoachIds { get; set; }
        public string SeasonIds { get; set; }
        public string TimezoneIdentifier { get; set; }
        public DateTime? StartDate { get; set; }
        public DateTime? EndDate { get; set; }
        public bool? EventCoachOnly { get; set; }
    }

    public class EventReminderViewModel
    {
        [Required]
        public Int64 EventMetaId { get; set; }
        [Required]
        [Display(Name = "Send To")]
        public string SendTo { get; set; }
    }

}