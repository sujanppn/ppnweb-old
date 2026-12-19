using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Web;

namespace PPN.API.Areas.Admin.Models
{
    public class SportsPositionViewModel
    {
        [Display(Name="Sports Name")]
        public int SportsId { get; set; }
        //public Dictionary <int, string> Positions { get; set; }
        public int PositionId { get; set; }
        public int PositionName { get; set; }

    }
}