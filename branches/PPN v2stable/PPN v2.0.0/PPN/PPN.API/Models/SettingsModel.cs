using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Web;

namespace PPN.API.Models
{
    public class SecurityQuestionsModel
    {
        public List<SelectModel> Questions { get; set; }
        public int Question1 { get; set; }
        public int Question2 { get; set; }
        public string Answer1 { get; set; }
        public string Answer2 { get; set; }
        public Guid Token { get; set; }
    }

    public class SecurityAnswersModel
    {
        [Required]
        public int Question1 { get; set; }
        [Required]
        public int Question2 { get; set; }
        [Required]
        public string Answer1 { get; set; }
        [Required]
        public string Answer2 { get; set; }
        [Required]
        public Guid Token { get; set; }
    }
}