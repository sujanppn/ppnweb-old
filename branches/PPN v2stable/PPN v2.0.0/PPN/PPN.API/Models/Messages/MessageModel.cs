using System;
using System.ComponentModel.DataAnnotations;

namespace PPN.API.Models.Messages
{


    public class MessageGetInboxParamModel
    {
        public bool? IsRead { get; set; }
        public bool? IsDeleted { get; set; }
        public int? PageNumber { get; set; }
        public int? PageSize { get; set; }
    }

    public class MessageCommonParamModel
    {
        public int? PageNumber { get; set; }
        public int? PageSize { get; set; }
    }

    public class MessageGetTeamAndIndividualParamModel
    {
        public string SearchText { get; set; }
        [Required]
        [Display(Name = "Organization Id")]
        public int? OrgId { get; set; }
    }

    public class TeamAndIndividualParmModel
    {
      
        public int? SeasonId { get; set; }
        public int? OrgId { get; set; }
        public string AgeGroupIdArray { get; set; }
        public string GraduationYearArray { get; set; }
        public DateTime? BirthDateFrom { get; set; }
        public DateTime? BirthDateTo { get; set; }
        public string Type { get; set; }
        public bool? FromCurrentSeasonOnly { get; set; }
        public string SearchText { get; set; }
        public int? PageNumber { get; set; }
        public int? PageSize { get; set; }
      
    }


    

    
 

}