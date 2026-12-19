using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace PPN.Web.Models
{
    public class MobileViewRequestModel
    {
        public string OrgName { get; set; }
        public string OrgLogo { get; set; }
        public string SeasonName { get; set; }
        public string UserTimeZoneOffSet { get; set; }
        public string EventStartDate { get; set; }
        public string EventEndDate { get; set; }
        
        public string Token { get; set; }
        public string UserTypeName { get; set; }
        public string CoachRole { get; set; }
        public string OrganizationId { get; set; }
        public string EventMetaId { get; set; }
        public string SportsId { get; set; }
    }
}