using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Web;

namespace PPN.API.Areas.Admin.Models
{
    public class AppUpdateNotifyModel
    {
        [Required]
        public string Message { get; set; }

        public bool IosDevices { get; set; }

        public string IosAppVersion { get; set; }

        public bool AndroidDevices { get; set; }

        public string AndroidAppVersion { get; set; }
    }
}