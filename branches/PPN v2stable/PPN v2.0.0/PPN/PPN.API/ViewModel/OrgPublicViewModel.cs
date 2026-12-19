using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace PPN.API.ViewModel
{
    public class PublicEventListParamViewModel
    {
        public int? OrgId { get; set; }
        public string PPNDomain { get; set; }
        public string FilterByTitle { get; set; }
        public DateTime? FilterByStartDate { get; set; }
        public DateTime? FilterByEndDate { get; set; }
        public string UserTimezone { get; set; }
        public bool? FilterByEvaluation { get; set; }
        public string ProgramType { get; set; }
        public int? LocationId { get; set; }
    }
}