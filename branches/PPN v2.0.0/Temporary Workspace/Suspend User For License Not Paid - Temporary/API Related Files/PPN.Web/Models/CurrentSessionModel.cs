using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace PPN.Web.Models
{
    public class CurrentSessionModel
    {
        public string LicenseType { get; set; }
        public string RoleName { get; set; }
        public string Packages { get; set; }
        public bool IsSuspended { get; set; }
    }
}