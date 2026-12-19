using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations.Schema;
using System.Linq;
using System.Text;
using System.Web;

namespace PPN.API.Models.Coach
{
    public class CoachWiseSpecialityModel
    {
        public int CoachSpecialityId { get; set; }
        public int CoachId { get; set; }
        public int SpecialityId { get; set; }
        public string Speciality { get; set; }
        public int SpecialityOrder { get; set; }
    }

   
}