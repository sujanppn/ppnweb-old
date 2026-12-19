using System.ComponentModel.DataAnnotations;

namespace PPN.API.Models.ProgramBuilder
{

    public class KPMActivityParamModel
    {
        public int? OrganizationId { get; set; }
        public int? SportsId { get; set; }
        public int? UserId { get; set; }
    }
    public class ActivityListParamModel
    {
        public int? OrganizationId { get; set; }
        public string SearchText { get; set; }
        public bool? IsMyDrill { get; set; }
        public int? Page { get; set; }
        public int? PageSize { get; set; }
        public string Field { get; set; }
        public string Direction { get; set; }
    }

    public class SuggestActivityDropMessageModel
    {

        public string Email { get; set; }
        [Required(ErrorMessage = "Subject is Required")]
        [Display(Name = "Subject")]
        public string Subject { get; set; }

        public string Message { get; set; }
        [Required(ErrorMessage = "Activity Name is Required")]
        [Display(Name = "Activity Name")]
        public string ActivityName { get; set; }

        public string ActivityDescription { get; set; }

        public string Measurement { get; set; }

        public string Unit { get; set; }
    }


    public class ActivitySearchInPbParamModel
    {
        public int? OrganizationId { get; set; }
        public string SearchText { get; set; }
        public int? Page { get; set; }
        public int? PageSize { get; set; }
        public int? PBActivityTypeId { get; set; }
        public bool? ShowAll { get; set; }
    }
    public class ProgramTemplateSearchParamModel
    {
        public int? OrganizationId { get; set; }
        public string SearchText { get; set; }
        public int? Page { get; set; }
        public int? PageSize { get; set; }
        public string Field { get; set; }
        public string Direction { get; set; }

    }



}