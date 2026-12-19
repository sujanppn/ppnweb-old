using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Xml.Serialization;

namespace PPN.API.ViewModel
{

    public class EventMetaWithSurveyGetViewModel
    {

        public Int64? EventMetaId { get; set; }
        [Required]
        public int? OrganizationId { get; set; }
        public int? SeasonId { get; set; }
        public string EventTitle { get; set; }
        public DateTime? StartDate { get; set; }
        public DateTime? EndDate { get; set; }
        public int? EventStatusId { get; set; }
        public string TimeZoneIdentifier { get; set; }
        public int? PageNumber { get; set; }
        public int? PageSize { get; set; }
        public string Field { get; set; }
        public string Dir { get; set; }

    }

    public class SurveyUserListGetViewModel
    {
        public Int64? EventMetaId { get; set; }
        public int? SurveyId { get; set; }
        public int? PageNumber { get; set; }
        public int? PageSize { get; set; }
        public string Field { get; set; }
        public string Dir { get; set; }
        public int? ShowAll { get; set; }
    }

    public class SurveyComplianceReport_GetViewModel
    {
        public int OrganizationId { get; set; }
        public int SurveyId { get; set; }
        public DateTime FromDate { get; set; }
        public DateTime ToDate { get; set; }
    }

    //[XmlType("SurveyAns")]
    public class SurveyAnswersItemViewModel
    {

        public int QuestionId { get; set; }
        public int? AnsOptionId { get; set; }
        public string AnsText { get; set; }
        public List<BodypartIdModel> BodypartIds { get; set; }

    }

    public class BodypartIdModel
    {
        [Required]
        //[Display(Name = "BodypartId")]
        public int? BodypartId { get; set; }
        [Required]
        [Display(Name = "Pain Type")]
        public int? BodyPainTypeId { get; set; }
        [Required]
        public int? Severity { get; set; }
    }


    // [XmlType("SurveyAnswers")]

    public class SurveyAnswersViewModel
    {
        [XmlIgnore]
        public int SurveyUserId { get; set; }
        [XmlIgnore]
        public int SurveyId { get; set; }
        [XmlIgnore]
        public int EventMetaId { get; set; }
        [XmlIgnore]
        public bool? IsSubmitted { get; set; }
        public int? UserId { get; set; }


        // [XmlElement("SurveyAnswers")]
        public List<SurveyAnswersItemViewModel> SurveyAnswers { get; set; }

    }

    public class SurveySkipUpdateInputViewModel
    {
        [Required]
        public bool? SkipFlag { get; set; }
        [Required]
        public Int64? EventMetaId { get; set; }

        public int? UserId { get; set; }
    }

}