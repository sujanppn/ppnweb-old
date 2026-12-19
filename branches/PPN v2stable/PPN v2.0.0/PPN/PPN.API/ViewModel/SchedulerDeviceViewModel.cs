using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace PPN.API.ViewModel
{
    public class EventListForDeviceParamVM
    {
        public int? OrgId { get; set; }
        public int? SeasonId { get; set; }
        public DateTime? StartDateTime { get; set; }
        public DateTime? EndDateTime { get; set; }
        public string UserTimeZone { get; set; }
        public int? TeamId { get; set; }
    }
}